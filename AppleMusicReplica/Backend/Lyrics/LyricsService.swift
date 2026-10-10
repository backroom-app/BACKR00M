import Foundation

/// Lyrics resolution, in the order the sources are worth trying.
///
/// Apple's own lyrics are the obvious first choice for a Music replica, but its
/// API has no anonymous path to them: a song resource happily reports
/// `hasTimeSyncedLyrics: true` and `GET /v1/catalog/{sf}/songs/{id}/lyrics`
/// still answers `404 "No related resources found for lyrics"`, while
/// `?extend=lyrics` attaches nothing. That relationship is only served against a
/// subscriber's `media-user-token`. Verified against the live API — so the
/// providers below are what's actually reachable without an account:
///
/// 1. a `.lrc` sidecar next to a local file — exact, offline, no network;
/// 2. **Unison** (`unison.boidu.dev`) — a crowdsourced TTML database, keyed by
///    YouTube video id. Its good entries are `richsync`: word- and
///    syllable-level timing, the same shape Apple Music ships. Because this
///    app's full-length playback comes from the bundled YouTube engine, whose
///    track ids *are* video ids, most playing tracks can be looked up directly;
/// 3. **QQ Music** — a real streaming service's lyric data, no key and no
///    login, with the deepest catalogue of the three. Line-level;
/// 4. **LRCLIB** — the community database, backing up whatever QQ lacks.
///
/// All four converge on the same `Lyrics` model, so the pane doesn't care which
/// one answered — only whether the timing is per line or per word.
///
/// Main-actor isolated so the resolved-lyrics cache stays race-free; parsing on
/// the main thread is negligible next to the network request.
@MainActor
enum LyricsService {
    struct LRCLIBResponse: Decodable, Sendable {
        let trackName: String?
        let artistName: String?
        let albumName: String?
        let duration: Int?
        let instrumental: Bool?
        let plainLyrics: String?
        let syncedLyrics: String?
    }

    struct QQSearchResponse: Decodable {
        struct Payload: Decodable { let song: Song? }
        struct Song: Decodable { let list: [Entry]? }
        struct Entry: Decodable {
            struct Singer: Decodable { let name: String? }
            let songmid: String?
            let songname: String?
            /// Track length in seconds — QQ's search returns it, which makes
            /// choosing between covers and edits exact.
            let interval: Int?
            let singer: [Singer]?
        }
        let data: Payload?
    }

    struct QQLyricResponse: Decodable {
        let lyric: String?
        let trans: String?
    }

    /// Resolved lyrics per track, keyed by `MediaItem.id`. Lyrics never change
    /// for a given track and the pane is opened and closed constantly, so a hit
    /// here saves the whole provider chain. Misses are cached too — otherwise a
    /// track without lyrics would re-query on every open.
    ///
    /// BOUNDED: 60 entries, LRU-ish (an access-order array beside the
    /// dictionary; hits move to the back, the oldest entry is dropped when the
    /// bound is exceeded). A full lyric sheet is a few KB of parsed lines, so
    /// 60 entries ≈ well under a megabyte — but unbounded it would grow one
    /// sheet per track ever played for the life of the process (a long session
    /// with shuffle touches hundreds). 60 comfortably holds the playing track
    /// plus its neighbors (`prefetch` warms at most 3) and a pane-opening
    /// burst; re-resolving an evicted track only costs the provider chain
    /// again, which is exactly what a fresh launch would pay anyway.
    private static var cache: [String: Lyrics?] = [:]
    /// Cache keys, oldest access first — the eviction order for `cache`.
    private static var cacheOrder: [String] = []
    /// Entry bound for `cache` (see its doc comment for the sizing rationale).
    private static let cacheLimit = 60

    /// Lookup that also refreshes `key`'s eviction recency. Returns `nil` only
    /// when the key is ABSENT — presence is tested with `index(forKey:)`
    /// because `cache[key] == nil` is also true for a cached miss, and that
    /// distinction is the whole `[String: T?]` trap this cache lives with.
    private static func cacheGet(_ key: String) -> Lyrics?? {
        guard cache.index(forKey: key) != nil else { return nil }
        cacheOrder.removeAll { $0 == key }
        cacheOrder.append(key)
        return cache[key]
    }

    /// Insert/overwrite that keeps `cache` within `cacheLimit`, evicting the
    /// least-recently-touched entry. `updateValue`, not subscript-assign:
    /// `cache[key] = nil` would REMOVE a cached miss instead of storing it.
    private static func cacheSet(_ key: String, _ value: Lyrics?) {
        if cache.index(forKey: key) == nil { cacheOrder.append(key) }
        cache.updateValue(value, forKey: key)
        while cacheOrder.count > cacheLimit {
            let oldest = cacheOrder.removeFirst()
            if oldest != key { cache.removeValue(forKey: oldest) }
        }
    }

    /// Ticks whenever a lookup lands, so views that show *availability* (the
    /// Now Playing lyrics button, which dims when a track has no lyrics) can
    /// refresh without polling the cache.
    @MainActor
    final class Availability: ObservableObject {
        @Published private(set) var revision = 0
        fileprivate func resolved() { revision &+= 1 }
    }
    static let availability = Availability()

    /// Shared session for every provider call. Two non-negotiables:
    ///
    /// 1. BOUNDED TIMEOUTS. The chain is serial (Unison → QQ → LRCLIB), and
    ///    `URLSession.shared` waits up to 60 SECONDS per request — one stalled
    ///    hobby endpoint hung the whole resolve, the pane sat on "Looking for
    ///    lyrics…", and the (negative!) result never even landed in the cache.
    ///    This is the "rarely seeing lyrics" regression: intermittent provider
    ///    stalls read as tracks with no lyrics. 8s per request / 15s total per
    ///    resolve keeps a dead provider from starving the live ones behind it.
    /// 2. A REAL USER-AGENT. LRCLIB asks clients to identify themselves and
    ///    rate-limits anonymous default-UA traffic; the CFNetwork default UA is
    ///    exactly that.
    private static let http: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 8
        config.timeoutIntervalForResource = 15
        config.httpAdditionalHeaders = ["User-Agent": "AppleMusicReplica/1.0 (lyrics)"]
        return URLSession(configuration: config)
    }()

    static func lyrics(for track: MediaItem) async -> Lyrics? {
        // Starred override first: the owner already chose this sheet.
        if let pinned = lyricOverride(for: track) {
            cacheSet(track.id, pinned)
            return pinned
        }
        if let hit = cacheGet(track.id) { return hit }
        let resolved = await resolve(track)
        cacheSet(track.id, resolved)
        availability.resolved()
        return resolved
    }

    /// Whether this track has lyrics, answered from cache only — `nil` means we
    /// haven't looked yet. The UI must never block on the network for this, so
    /// callers warm the cache with `prefetch(_:)` instead of awaiting here.
    static func cachedHasLyrics(for track: MediaItem) -> Bool? {
        guard let hit = cache[track.id] else { return nil }
        return !(hit?.lines.isEmpty ?? true)
    }

    /// Warm the cache for tracks the user is about to reach, so the lyrics
    /// button already knows its state when the pane is opened (or when the
    /// track changes under it). Already-resolved tracks are skipped, making this
    /// safe to call on every track change. The skip tests PRESENCE, not value:
    /// `cache[key] == nil` is also true for a cached miss, and leaving it that
    /// way would re-run the whole provider chain (3 network lookups) for every
    /// lyrics-less track on every track change — pure waste, since the stored
    /// miss is the answer.
    static func prefetch(_ tracks: [MediaItem]) {
        for track in tracks where cache.index(forKey: track.id) == nil {
            Task { _ = await lyrics(for: track) }
        }
    }

    private static func resolve(_ track: MediaItem) async -> Lyrics? {
        if case .localFile(let url) = track.source, let sidecar = sidecar(for: url) {
            var hit = sidecar
            hit.source = "File"
            return hit
        }
        if var unison = await unisonLyrics(track) {
            unison.source = "Unison"
            return unison
        }
        if var qq = await qqLyrics(track) {
            qq.source = "QQ Music"
            return qq
        }
        if var lib = await lrclib(track) {
            lib.source = "LRCLIB"
            return lib
        }
        return nil
    }

    // MARK: - Candidate versions (refresh), similarity grouping, overrides

    /// Every provider's answer for one track, each stamped with its source
    /// and grouped so near-identical sheets merge (the leader keeps the
    /// others in `altSources`). Powers the refresh button: each tap shows
    /// the next genuinely DIFFERENT version instead of re-serving the same
    /// text from another provider.
    static func candidates(for track: MediaItem) async -> [Lyrics] {
        var out: [Lyrics] = []
        if case .localFile(let url) = track.source, let sidecar = sidecar(for: url) {
            var hit = sidecar
            hit.source = "File"
            out.append(hit)
        }
        if var unison = await unisonLyrics(track) {
            unison.source = "Unison"
            out.append(unison)
        }
        if var qq = await qqLyrics(track) {
            qq.source = "QQ Music"
            out.append(qq)
        }
        if var lib = await lrclib(track) {
            lib.source = "LRCLIB"
            out.append(lib)
        }
        return groupCandidates(out)
    }

    /// Merge candidates whose line text is near-identical (Jaccard ≥ 0.9
    /// over normalized non-empty lines). Order preserved: the first
    /// (best-provider) sheet leads, siblings land in `altSources`.
    /// Pure + deterministic — covered by LyricsParsingTests.
    static nonisolated func groupCandidates(_ sheets: [Lyrics]) -> [Lyrics] {
        var groups: [Lyrics] = []
        for var sheet in sheets {
            if let i = groups.firstIndex(where: { lyricSimilarity($0, sheet) >= 0.9 }) {
                if !sheet.source.isEmpty, !groups[i].source.isEmpty,
                   groups[i].source != sheet.source,
                   !groups[i].altSources.contains(sheet.source) {
                    groups[i].altSources.append(sheet.source)
                }
                for alt in sheet.altSources where !groups[i].altSources.contains(alt)
                    && alt != groups[i].source {
                    groups[i].altSources.append(alt)
                }
            } else {
                groups.append(sheet)
            }
        }
        return groups
    }

    /// 0...1 text similarity between two sheets, timing ignored. Normalized
    /// line multisets (case/diacritics/punctuation/space-insensitive);
    /// empty sheets never match.
    static nonisolated func lyricSimilarity(_ a: Lyrics, _ b: Lyrics) -> Double {
        func bag(_ lyrics: Lyrics) -> [String] {
            lyrics.lines.map { lyricLineKey($0.text) }.filter { !$0.isEmpty }
        }
        let x = bag(a), y = bag(b)
        guard !x.isEmpty, !y.isEmpty else { return 0 }
        var rest = y
        var hit = 0
        for line in x {
            if let i = rest.firstIndex(of: line) {
                hit += 1
                rest.remove(at: i)
            }
        }
        return Double(hit) / Double(max(x.count, y.count))
    }

    private static nonisolated func lyricLineKey(_ text: String) -> String {
        normalized(text)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined()
    }

    /// Adopt a refreshed candidate for this session: it serves from the
    /// track cache like a normal resolve (stale chain results stop
    /// overwriting it on pane reopen). Star persists it across launches.
    static func adoptCandidate(_ candidate: Lyrics, for track: MediaItem) {
        cacheSet(track.id, candidate)
        availability.resolved()
    }

    private static let overridePrefix = "AMRLyricOverride."

    /// The starred sheet for this track, if the owner pinned one.
    static func lyricOverride(for track: MediaItem) -> Lyrics? {
        guard let data = UserDefaults.standard.data(
            forKey: overridePrefix + track.id),
            let sheet = try? JSONDecoder().decode(Lyrics.self, from: data)
        else { return nil }
        return sheet
    }

    /// Pin this exact sheet for the track (survives relaunches). `nil`
    /// clears the pin — the provider chain decides again.
    static func setLyricOverride(_ sheet: Lyrics?, for track: MediaItem) {
        let key = overridePrefix + track.id
        if let sheet, let data = try? JSONEncoder().encode(sheet) {
            UserDefaults.standard.set(data, forKey: key)
            cacheSet(track.id, sheet)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
            cache.removeValue(forKey: track.id)
            cacheOrder.removeAll { $0 == track.id }
        }
        availability.resolved()
    }

    /// A `.lrc` next to the audio file: exact, offline, and already in the right
    /// timing — nothing beats it when it exists.
    private static func sidecar(for audio: URL) -> Lyrics? {
        let url = audio.deletingPathExtension().appendingPathExtension("lrc")
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
        let parsed = parseLRC(text)
        return parsed.lines.isEmpty ? nil : parsed
    }

    // MARK: - Unison

    struct UnisonResponse: Decodable {
        struct Payload: Decodable {
            let lyrics: String?
            let format: String?
            let syncType: String?
        }
        let success: Bool?
        let data: Payload?
    }

    /// Unison indexes by YouTube video id, so a track playing through a
    /// YouTube-shaped module can be looked up exactly rather than guessed at —
    /// and that is where its word-level files actually live. Its song/artist
    /// query is deliberately not used: measured against six well-known tracks it
    /// missed all six, so it would only add a wasted round trip in front of QQ.
    private static func unisonLyrics(_ track: MediaItem) async -> Lyrics? {
        guard let videoID = youtubeVideoID(track) else { return nil }
        return await unisonFetch([URLQueryItem(name: "v", value: videoID)])
    }

    private static func unisonFetch(_ query: [URLQueryItem]) async -> Lyrics? {
        guard var components = URLComponents(string: "https://unison.boidu.dev/lyrics") else {
            return nil
        }
        components.queryItems = query
        guard let url = components.url,
              let (data, response) = try? await http.data(from: url),
              (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? false,
              let decoded = try? JSONDecoder().decode(UnisonResponse.self, from: data),
              decoded.success == true,
              let payload = decoded.data,
              let body = payload.lyrics, !body.isEmpty else {
            return nil
        }
        // `format` says what it is; the body is checked too because the field
        // is not always set.
        if payload.format?.lowercased() == "ttml" || body.contains("<tt") {
            return TTMLParser.parse(body)
        }
        let parsed = parseLRC(body)
        return parsed.lines.isEmpty ? nil : parsed
    }

    /// Module tracks keep the provider's own id, and for a YouTube engine that id
    /// *is* the 11-character video id — exactly the key Unison indexes by. The
    /// module is checked too: an unrelated module could hand back an 11-character
    /// id that means something else entirely.
    private static func youtubeVideoID(_ track: MediaItem) -> String? {
        guard case .moduleTrack(let moduleID, let trackID) = track.source,
              ModuleRegistry.isYouTubeShaped(moduleID) else { return nil }
        let id = trackID.trimmingCharacters(in: .whitespaces)
        guard id.count == 11,
              id.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }) else {
            return nil
        }
        return id
    }

    // MARK: - QQ Music

    /// QQ Music's web endpoints are open. The only non-obvious requirement is
    /// the `Referer`: without `https://y.qq.com/` the lyric endpoint answers
    /// `retcode: -1310` instead of lyrics. The user agent is irrelevant.
    private static func qqLyrics(_ track: MediaItem) async -> Lyrics? {
        guard let songmid = await qqMatch(track) else { return nil }
        guard var components = URLComponents(string: "https://c.y.qq.com/lyric/fcgi-bin/fcg_query_lyric_new.fcg") else {
            return nil
        }
        components.queryItems = [
            URLQueryItem(name: "songmid", value: songmid),
            URLQueryItem(name: "format", value: "json"),
            // Plain text instead of base64. Honoured in practice, but the
            // payload is sniffed below in case it isn't.
            URLQueryItem(name: "nobase64", value: "1"),
            URLQueryItem(name: "g_tk", value: "5381"),
        ]
        guard let url = components.url,
              let (data, _) = try? await http.data(for: qqRequest(url)),
              let decoded = decode(QQLyricResponse.self, from: data),
              let raw = decoded.lyric, !raw.isEmpty else {
            return nil
        }
        // LRC always contains a "[", so that distinguishes plain text from an
        // unexpectedly base64-encoded payload.
        let text = raw.contains("[") ? raw : decodeBase64(raw) ?? raw
        var parsed = parseLRC(text)
        guard !parsed.lines.isEmpty else { return nil }
        // QQ's `trans` is the auto-translation, aligned 1:1 with the lyric
        // lines when the counts match — stamp it per line for the pane.
        if let transRaw = decoded.trans, !transRaw.isEmpty {
            let transText = transRaw.contains("[") ? transRaw : decodeBase64(transRaw) ?? transRaw
            let transLines = parseLRC(transText).lines.map(\.text)
            if transLines.count == parsed.lines.count {
                parsed = Lyrics(
                    lines: zip(parsed.lines, transLines).map { line, trans in
                        var copy = line
                        let clean = trans.trimmingCharacters(in: .whitespacesAndNewlines)
                        copy.translation = clean.isEmpty ? nil : clean
                        return copy
                    },
                    source: parsed.source,
                    altSources: parsed.altSources
                )
            }
        }
        return parsed
    }

    /// Find QQ's song id for a track. QQ's search is loose, so candidates are
    /// ranked by title similarity first and then by how close their length is to
    /// ours — catalog rows carry the real duration, which makes this precise
    /// enough to reliably beat the covers and radio edits.
    private static func qqMatch(_ track: MediaItem) async -> String? {
        let candidates = titleCandidates(track.title)
        let title = candidates.first ?? track.title
        let artists = artistCandidates(track.artistName)
        // FIX(lyrics-multiartist): the credited artist string ("Young Nudy,
        // Pi'ierre Bourne, Playboi Carti") matches NOTHING in any provider —
        // each candidate is tried on its own (see artistCandidates).
        for artist in artists {
            guard var components = URLComponents(string: "https://c.y.qq.com/soso/fcgi-bin/client_search_cp") else {
                return nil
            }
            components.queryItems = [
                URLQueryItem(name: "w", value: "\(title) \(artist)".trimmingCharacters(in: .whitespaces)),
                URLQueryItem(name: "format", value: "json"),
                URLQueryItem(name: "n", value: "8"),
                URLQueryItem(name: "p", value: "1"),
            ]
            guard let url = components.url,
                  let (data, _) = try? await http.data(for: qqRequest(url)),
                  let response = decode(QQSearchResponse.self, from: data),
                  let entries = response.data?.song?.list, !entries.isEmpty else {
                continue
            }
            let want = normalized(candidates.first ?? track.title)
            // FIX(lyrics-wrong-song): the search is title+artist, but QQ's
            // text search also surfaces same-titled COVERS by random
            // uploaders — for Pissy Pamper, "(Explicit)" by Lil Sucre
            // out-ranked the real 237s record on duration. Rank only among
            // entries that actually ARE this song: title matches AND one of
            // the credited artists performs it. None → try the next artist
            // candidate.
            let best = entries
                .filter { titleMatches($0.songname, wanted: candidates)
                          && artistMatches($0.singer, wanted: artists) }
                .max {
                    qqRank($0, want: want, duration: track.duration)
                        < qqRank($1, want: want, duration: track.duration)
                }
            if let songmid = best?.songmid { return songmid }
        }
        return nil
    }

    private static func qqRank(_ entry: QQSearchResponse.Entry,
                               want: String,
                               duration: TimeInterval?) -> Double {
        var score = 0.0
        if let name = entry.songname.map(normalized) {
            if name == want {
                score += 60
            } else if name.hasPrefix(want) || want.hasPrefix(name) {
                score += 30
            }
        }
        if let duration, let interval = entry.interval {
            score -= abs(Double(interval) - duration)
        } else {
            score -= 5
        }
        return score
    }

    private static func qqRequest(_ url: URL) -> URLRequest {
        var request = URLRequest(url: url)
        request.setValue("https://y.qq.com/", forHTTPHeaderField: "Referer")
        return request
    }

    // MARK: - LRCLIB

    /// `/api/get` is an *exact* endpoint: artist, title and duration (to the
    /// second) must all line up or it 404s, which reads as "this song has no
    /// lyrics" for anything whose stored length differs slightly. So a miss is
    /// retried against the fuzzy `/api/search`, whose best candidate is picked
    /// by length and by whether it is actually synced.
    private static func lrclib(_ track: MediaItem) async -> Lyrics? {
        let titles = titleCandidates(track.title)
        // FIX(lyrics-multiartist): LRCLIB's exact endpoint 404s the FULL
        // credit string ("Young Nudy, Pi'ierre Bourne, Playboi Carti" → 0
        // results for Pissy Pamper, verified live) while individual names
        // hit — so every credited artist is tried on its own.
        for artist in artistCandidates(track.artistName) {
            for title in titles where !title.isEmpty {
                if let exact = await lrclibGet(track, title: title, artist: artist) { return exact }
            }
        }
        for artist in artistCandidates(track.artistName) {
            for title in titles where !title.isEmpty {
                if let fuzzy = await lrclibSearch(track, title: title, artist: artist) { return fuzzy }
            }
        }
        return nil
    }

    private static func lrclibGet(_ track: MediaItem, title: String, artist: String) async -> Lyrics? {
        guard var components = URLComponents(string: "https://lrclib.net/api/get") else {
            return nil
        }
        var query: [URLQueryItem] = [
            URLQueryItem(name: "artist_name", value: artist),
            URLQueryItem(name: "track_name", value: title),
        ]
        if let album = track.albumTitle { query.append(.init(name: "album_name", value: album)) }
        if let duration = track.duration {
            query.append(.init(name: "duration", value: String(Int(duration.rounded()))))
        }
        components.queryItems = query
        guard let url = components.url,
              let (data, response) = try? await http.data(from: url),
              (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? false,
              let decoded = try? JSONDecoder().decode(LRCLIBResponse.self, from: data) else {
            return nil
        }
        if let found = lrclibLyrics(from: decoded) { return found }
        // FIX(lyrics-misses): /api/get is EXACT — album_name is part of the
        // key when it's sent, and YouTube-shaped tracks carry junk albums
        // ("Official Audio", "Topic"), so a perfect title/artist/duration
        // match 404'd and read as "no lyrics". A clean-name album probe on
        // the SAME track id reopens those records.
        if track.albumTitle != nil {
            let retry = query.filter { $0.name != "album_name" }
            guard var retryComponents = URLComponents(string: "https://lrclib.net/api/get") else {
                return nil
            }
            retryComponents.queryItems = retry
            guard let retryURL = retryComponents.url,
                  let (retryData, retryResponse) = try? await http.data(from: retryURL),
                  (retryResponse as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? false,
                  let retryDecoded = try? JSONDecoder().decode(LRCLIBResponse.self, from: retryData) else {
                return nil
            }
            return lrclibLyrics(from: retryDecoded)
        }
        return nil
    }

    private static func lrclibSearch(_ track: MediaItem, title: String, artist: String) async -> Lyrics? {
        guard var components = URLComponents(string: "https://lrclib.net/api/search") else {
            return nil
        }
        components.queryItems = [
            URLQueryItem(name: "track_name", value: title),
            URLQueryItem(name: "artist_name", value: artist),
        ]
        guard let url = components.url,
              let (data, response) = try? await http.data(from: url),
              (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? false,
              let results = try? JSONDecoder().decode([LRCLIBResponse].self, from: data),
              !results.isEmpty else {
            return nil
        }
        // LRCLIB holds several masters of the same song (album cut, radio edit,
        // remaster), and picking the wrong one drifts out of sync immediately.
        // FIX(lyrics-wrong-song): ranking alone is not enough — the fuzzy
        // search happily returns OTHER songs by the same artist (LRCLIB's
        // query is a loose match), and the old loop took the first one with
        // lyrics. A result may only be used when its track name is actually
        // this track's name.
        let titles = titleCandidates(track.title)
        for result in results.sorted(by: {
            lrclibRank($0, track.duration) > lrclibRank($1, track.duration)
        }) {
            guard titleMatches(result.trackName, wanted: titles) else { continue }
            if let found = lrclibLyrics(from: result) { return found }
        }
        return nil
    }

    /// Synced lyrics beat plain, then the closest length to the one we're about
    /// to play. An entry with no duration is nudged down — it can't be checked.
    private static func lrclibRank(_ result: LRCLIBResponse, _ target: TimeInterval?) -> Double {
        var score: Double = result.syncedLyrics?.isEmpty == false ? 100 : 0
        if let target, let duration = result.duration {
            score -= abs(Double(duration) - target)
        } else {
            score -= 5
        }
        return score
    }

    private static func lrclibLyrics(from response: LRCLIBResponse) -> Lyrics? {
        if let synced = response.syncedLyrics, !synced.isEmpty {
            let parsed = parseLRC(synced)
            if !parsed.lines.isEmpty { return parsed }
        }
        if let plain = response.plainLyrics, !plain.isEmpty {
            return Lyrics(lines: plain
                .split(separator: "\n", omittingEmptySubsequences: false)
                .map { LyricLine(time: nil, text: String($0)) })
        }
        return nil
    }

    // MARK: - Shared helpers

    /// Decode, tolerating a JSONP wrapper (`MusicJsonCallback({...})`), which
    /// QQ's CDN falls back to for some responses.
    private static func decode<T: Decodable>(_ type: T.Type, from data: Data) -> T? {
        let decoder = JSONDecoder()
        if let direct = try? decoder.decode(type, from: data) { return direct }
        guard let text = String(data: data, encoding: .utf8),
              let open = text.firstIndex(of: "("),
              let close = text.lastIndex(of: ")"),
              open < close else {
            return nil
        }
        let inner = Data(text[text.index(after: open)..<close].utf8)
        return try? decoder.decode(type, from: inner)
    }

    private static func decodeBase64(_ text: String) -> String? {
        Data(base64Encoded: text, options: .ignoreUnknownCharacters)
            .flatMap { String(data: $0, encoding: .utf8) }
    }

    private static nonisolated func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
    }

    /// Suffixes a prefix-matched title credit may carry and still be the
    /// same song: parenthetical credits and release-variant words. This is
    /// what separates "Stop Breathing (Explicit)" (same song) from
    /// "B.O.Y. / B.O.A.T." (a DIFFERENT medley credit that merely starts
    /// with "B.O.Y.") — verified against the user's failing tracks.
    private static let titleVariantWords: Set<String> = [
        "remix", "feat", "featuring", "with", "live", "version", "edit",
        "explicit", "clean", "radio", "demo", "acoustic", "instrumental",
        "bonus", "deluxe", "extended", "pt", "part", "mix", "bootleg",
        "cover", "karaoke", "sped", "slowed", "reverb", "interlude",
    ]

    /// FIX(lyrics-wrong-song): conservative "is this actually the same song"
    /// gate for fuzzy search results. Equality and prefix matches run on the
    /// normalized names, and a prefix match only counts when the LONGER
    /// string's remainder is punctuation, a parenthetical credit, or a
    /// release-variant word — so "B.O.Y" matches its "B.O.Y." credit and
    /// "Illest" matches "Illest - Remix", while "Stop Breathing" can never
    /// stand in for "Breathing" and "B.O.Y. / B.O.A.T." can never pass as
    /// "B.O.Y".
    private static func titleMatches(_ candidate: String?, wanted titles: [String]) -> Bool {
        guard let candidate else { return false }
        let name = normalized(candidate)
        guard !name.isEmpty else { return false }
        // Accept the remainder of a prefix match only if it is a variant
        // suffix (see titleVariantWords), punctuation-only, or parenthesized.
        func prefixOK(_ remainder: Substring) -> Bool {
            let trimmed = remainder.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { return true }
            if !trimmed.contains(where: { $0.isLetter || $0.isNumber }) { return true }
            if trimmed.hasPrefix("(") { return true }
            // First alphanumeric run, skipping leading punctuation so the
            // "- Remix" form extracts "remix" (not an empty word).
            let word = trimmed.drop { !$0.isLetter && !$0.isNumber }
                .prefix { $0.isLetter || $0.isNumber }
                .lowercased()
            return titleVariantWords.contains(word)
        }
        return titles.contains { title in
            let want = normalized(title)
            guard !want.isEmpty else { return false }
            if name == want { return true }
            if name.hasPrefix(want) && prefixOK(name.dropFirst(want.count)) { return true }
            if want.hasPrefix(name) && prefixOK(want.dropFirst(name.count)) { return true }
            return false
        }
    }

    /// Module hits arrive YouTube-shaped, so "Song (Official Video)" is also
    /// tried as plain "Song".
    private static func titleCandidates(_ title: String) -> [String] {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let cut = trimmed.firstIndex(where: { $0 == "(" || $0 == "[" }) else {
            return [trimmed]
        }
        let head = trimmed[..<cut].trimmingCharacters(in: .whitespaces)
        return head.isEmpty ? [trimmed] : [trimmed, head]
    }

    /// "Artist - Topic" is YouTube's auto-channel suffix, not part of the name.
    private static func cleanedArtist(_ artist: String) -> String {
        let trimmed = artist.trimmingCharacters(in: .whitespacesAndNewlines)
        let suffix = " - topic"
        if trimmed.lowercased().hasSuffix(suffix) {
            return String(trimmed.dropLast(suffix.count)).trimmingCharacters(in: .whitespaces)
        }
        return trimmed
    }

    /// FIX(lyrics-multiartist): credited artist strings arrive in every
    /// separator flavor — ", ", " / ", ". " ("Playboi Carti. Young Nudy"),
    /// " & ". The full string matches NOTHING in any provider (each indexes
    /// its own credit variant), so every credited name is tried on its own:
    /// the full string first (exact-est), then the split names.
    private static func artistCandidates(_ artist: String) -> [String] {
        let base = cleanedArtist(artist)
        var names = base
            .split(whereSeparator: { $0 == "," || $0 == "/" || $0 == "&" || $0 == ";" || $0 == "." })
            .map { String($0).trimmingCharacters(in: .whitespaces) }
            .filter { $0.count >= 2 }
        // "A x B" — the feat-style separator that survives the map above.
        names = names.flatMap { $0.split(separator: " x ", maxSplits: 1, omittingEmptySubsequences: false).map(String.init) }
        var result = [base]
        result.append(contentsOf: names.filter { $0 != base })
        return result
    }

    /// Does a QQ search result's artist credit belong to this track? The
    /// result's singers are structured ("Playboi Carti" + "Young Nudy"), so
    /// a normalized match against our candidates separates the REAL record
    /// from same-titled covers ("Pissy Pamper (Explicit)" by Lil Sucre).
    /// Contains (not prefix) so a grouped singer credit like
    /// "Young Nudy & Pi'ierre Bourne" still matches its members.
    private static func artistMatches(_ singers: [QQSearchResponse.Entry.Singer]?,
                                      wanted artists: [String]) -> Bool {
        guard let singers, !singers.isEmpty else { return false }
        let names = singers.compactMap { $0.name.map(normalized) }.filter { !$0.isEmpty }
        guard !names.isEmpty else { return false }
        return artists.contains { artist in
            let want = normalized(artist)
            guard !want.isEmpty else { return false }
            return names.contains { $0 == want || (want.count >= 5 && $0.contains(want)) }
        }
    }

    // MARK: - LRC

    /// LRC: `[mm:ss.xx]` (and `[mm:ss]`) timestamped lines. Handles multiple
    /// timestamps per line, skips metadata tags like `[ti:]`/`[ar:]`, and
    /// keeps untagged lines as unsynced lyrics.
    static func parseLRC(_ text: String) -> Lyrics {
        var lines: [LyricLine] = []
        let timeTag = /\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]/
        for raw in text.split(separator: "\n", omittingEmptySubsequences: false) {
            var remaining = Substring(raw)
            var times: [TimeInterval] = []
            while let match = remaining.firstMatch(of: timeTag) {
                let minutes = Double(match.1) ?? 0
                let seconds = Double(match.2) ?? 0
                let fraction = Double(match.3 ?? "") ?? 0
                // Fraction scaling by the DECIMAL convention (standard LRC
                // reading): `.34` = 34/100 s, `.123` = 123/1000 s, `.5` =
                // 5/10 s — the digit count IS the denominator's power. The
                // old two-way rule (2-digit→100, everything else→1000) read
                // `[00:02.5]` as 2.005 s and drifted tenths lines by ~0.5 s.
                let fractionSeconds = fraction / pow(10, Double(match.3?.count ?? 0))
                times.append(minutes * 60 + seconds + fractionSeconds)
                remaining = remaining[match.range.upperBound...]
            }
            let content = remaining.trimmingCharacters(in: .whitespaces)
            guard !content.isEmpty, !content.hasPrefix("[") else { continue }
            if times.isEmpty {
                lines.append(LyricLine(time: nil, text: content))
            } else {
                for time in times {
                    lines.append(LyricLine(time: time, text: content))
                }
            }
        }
        return Lyrics(lines: lines)
    }

    // MARK: - Genius meanings

    /// Line annotations ("meanings") from Genius — the dotted-underlined lyrics
    /// that open an explanation bubble instead of seeking.
    ///
    /// Apple ships lyric annotations too, but like its lyrics they are
    /// subscriber territory: `amp-api` answers 401 without a media-user token.
    /// Genius's own website, however, serves both halves of the feature openly
    /// (both endpoints verified live — no auth, no token, just a browser-like
    /// User-Agent and `Accept: application/json`):
    ///
    ///  1. `genius.com/api/search/multi?q=…` — the site's own typeahead JSON.
    ///     Its `top_hit`/`song` sections carry `result.id`, the Genius song id.
    ///  2. `genius.com/api/referents?song_id=…&text_format=plain` — every
    ///     annotated span: `fragment` (the lyric Genius quoted) and
    ///     `annotations[].body.plain` (the meaning text).
    ///
    /// The real work is the glue. Our lyrics come from QQ/LRCLIB/Unison, so
    /// line text is *never* byte-equal to a Genius fragment — different
    /// transcribers, curly vs. straight quotes, fragments that span several of
    /// our lines or sit inside one of them. `apply(_:to:)` therefore matches by
    /// normalized containment or token overlap, tolerantly. And the whole
    /// feature fails soft: wrong song, moved endpoint, no annotations — the
    /// answer is no underlines, never an error on screen, exactly like every
    /// other tokenless scrape in this app (see `AppleSearchSuggestions`).
    ///
    /// Nested here (rather than a new file) so the per-track cache pattern and
    /// the shared request/decode helpers stay in one place; this file is part
    /// of the target already.
    @MainActor
    enum GeniusMeanings {
        /// One resolved annotation: the lyric text Genius quoted and its
        /// plain-text meaning. Sendable so it crosses task boundaries freely.
        struct Referent: Sendable, Equatable {
            let fragment: String
            let meaning: String
        }

        /// Same dress-up `AppleSearchSuggestions` uses (the string lives there
        /// privately; duplicated rather than widening that file's surface for
        /// one constant). Genius serves its API off the same edge as the site
        /// and refuses default-URLSession requests.
        private static let browserUserAgent =
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 "
            + "(KHTML, like Gecko) Version/17.0 Safari/605.1.15"

        /// Resolved referents per track, keyed by `MediaItem.id`. Misses are
        /// cached too, so a track Genius has nothing for costs one search + one
        /// referents call per launch instead of one per pane open. Same shape —
        /// and same `[String: T?]` trap — as the lyrics cache above: write with
        /// `updateValue`, because `cache[key] = nil` *removes* the entry and a
        /// cached miss would never stick.
        ///
        /// BOUNDED: 60 entries, same LRU-ish policy as the lyrics cache (an
        /// access-order array; hits move to the back, the oldest is evicted
        /// past the bound). Each entry is a handful of short strings, so the
        /// footprint is trivial — the bound exists so a day-long session cannot
        /// grow the map one entry per track played forever, and 60 keeps every
        /// track reachable in a normal pane-open sweep.
        private static var cache: [String: [Referent]?] = [:]
        /// Cache keys, oldest access first — the eviction order for `cache`.
        private static var cacheOrder: [String] = []
        /// Entry bound for `cache` (see its doc comment for the rationale).
        private static let cacheLimit = 60

        /// `lyrics` with `LyricLine.meaning` filled in, or `nil` when Genius had
        /// nothing (or any step failed — silent, per house style). Never blocks
        /// the first paint: the pane calls this only after lyrics are on screen.
        static func annotated(_ lyrics: Lyrics, for track: MediaItem) async -> Lyrics? {
            let referents = await self.referents(for: track)
            guard !referents.isEmpty else { return nil }
            return apply(referents, to: lyrics)
        }

        /// Genius referents for a track, from cache when possible. Empty on any
        /// failure. Presence (and recency) goes through the index, never
        /// `cache[key]`, so a cached miss still reads as a hit.
        private static func referents(for track: MediaItem) async -> [Referent] {
            if let index = cache.index(forKey: track.id) {
                // Recency bump for the eviction order.
                cacheOrder.removeAll { $0 == track.id }
                cacheOrder.append(track.id)
                return cache[index].value ?? []
            }
            let resolved = await resolveReferents(for: track)
            if cache.index(forKey: track.id) == nil { cacheOrder.append(track.id) }
            cache.updateValue(resolved.isEmpty ? nil : resolved, forKey: track.id)
            while cacheOrder.count > cacheLimit {
                let oldest = cacheOrder.removeFirst()
                if oldest != track.id { cache.removeValue(forKey: oldest) }
            }
            return resolved
        }

        private static func resolveReferents(for track: MediaItem) async -> [Referent] {
            guard let songID = await geniusSongID(for: track) else { return [] }
            guard var components = URLComponents(string: "https://genius.com/api/referents") else {
                return []
            }
            components.queryItems = [
                URLQueryItem(name: "song_id", value: String(songID)),
                // Plain bodies instead of the default HTML — the bubble wants
                // text, and stripping markup client-side is a trap.
                URLQueryItem(name: "text_format", value: "plain"),
            ]
            guard let url = components.url,
                  let data = await fetch(url),
                  let payload = LyricsService.decode(ReferentsPayload.self, from: data),
                  let raw = payload.response?.referents else {
                return []
            }
            return raw.compactMap { referent in
                guard let fragment = referent.fragment?.trimmingCharacters(in: .whitespacesAndNewlines),
                      !fragment.isEmpty,
                      let body = bestAnnotation(in: referent.annotations)?
                          .trimmingCharacters(in: .whitespacesAndNewlines),
                      !body.isEmpty else {
                    return nil
                }
                return Referent(fragment: fragment, meaning: body)
            }
        }

        /// Genius's song id for a track, via the typeahead the site itself
        /// calls. `titleCandidates`/`cleanedArtist` are reused so the query is
        /// built the same way the lyric providers build theirs — "(feat. …)"
        /// and "(Official Video)" suffixes out, YouTube's "- Topic" channel
        /// suffix out.
        private static func geniusSongID(for track: MediaItem) async -> Int? {
            let title = LyricsService.titleCandidates(track.title).first ?? track.title
            let artist = LyricsService.cleanedArtist(track.artistName)
            let query = "\(title) \(artist)".trimmingCharacters(in: .whitespaces)
            guard !query.isEmpty,
                  var components = URLComponents(string: "https://genius.com/api/search/multi") else {
                return nil
            }
            components.queryItems = [URLQueryItem(name: "q", value: query)]
            guard let url = components.url,
                  let data = await fetch(url),
                  let payload = LyricsService.decode(SearchPayload.self, from: data) else {
                return nil
            }
            // Sections arrive in the site's own order — `top_hit`, then `song`,
            // then lyric/artist/video pages — so the first song-typed hit is
            // the artist's own entry. Later sections mix translations
            // ("Genius … Перевод") and unrelated media whose referents would
            // match nothing; stopping at the first song hit avoids them.
            return payload.response?.sections?
                .flatMap { $0.hits ?? [] }
                .first { $0.type == "song" }?
                .result?.id
        }

        /// The annotation to show for a referent. Genius sorts them (accepted /
        /// verified first), so the first survivor usually wins — when several
        /// carry community weight, the most-pyonged one is the one readers
        /// elevated. `max(by:)` keeps the *first* maximal element on ties, which
        /// preserves Genius's own order. Deleted or empty bodies are skipped.
        private static func bestAnnotation(in annotations: [ReferentsPayload.RawAnnotation]?) -> String? {
            let candidates = (annotations ?? []).filter {
                $0.deleted != true && !($0.plainBody ?? "").isEmpty
            }
            return candidates.max { weight($0) < weight($1) }?.plainBody
        }

        /// Pyongs count for more than votes: a pyong is a deliberate share, a
        /// vote is a tap. Both default to 0 when the payload omits them (the
        /// referents endpoint often sends `pyongs_count` as null and carries
        /// only `votes_total`).
        private static func weight(_ annotation: ReferentsPayload.RawAnnotation) -> Int {
            (annotation.pyongsCount ?? 0) * 100 + (annotation.votesTotal ?? 0)
        }

        /// GET with the browser dress-up both endpoints require, a 10s timeout
        /// and a status check. Body or nil — every failure silent.
        private static func fetch(_ url: URL) async -> Data? {
            var request = URLRequest(url: url)
            request.setValue(browserUserAgent, forHTTPHeaderField: "User-Agent")
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.timeoutInterval = 10
            guard let (data, response) = try? await URLSession.shared.data(for: request),
                  let http = response as? HTTPURLResponse,
                  (200...299).contains(http.statusCode) else {
                return nil
            }
            return data
        }

        // MARK: Matching fragments to lines (pure, so it is testable off the actor)

        /// How many consecutive lines a fragment may span when joined. Genius
        /// quotes whole couplets ("Everybody got the same swag now / Watch …"),
        /// and beyond four joined lines a fragment stops mapping usefully onto
        /// our line breaks. nonisolated: the matcher below is pure.
        private nonisolated static let maxWindow = 4

        /// Minimum token overlap (Jaccard) for a match that isn't a containment.
        private nonisolated static let overlapThreshold = 0.7

        /// Mark `lyrics`' lines with meanings for every fragment that matches.
        /// Pure and deterministic — no network, no clock, no device locale — so
        /// it is safe to unit-test and to call from anywhere. The mark lands on
        /// the line where a fragment *begins* (its first line for a multi-line
        /// window), like Genius's own highlight anchor; a repeated fragment
        /// (chorus) underlines every occurrence because each window matches
        /// independently. A higher-scoring fragment may take a line from an
        /// earlier one; equal scores keep the earlier claim (Genius order).
        nonisolated static func apply(_ referents: [Referent], to lyrics: Lyrics) -> Lyrics {
            var lines = lyrics.lines
            guard !referents.isEmpty, !lines.isEmpty else { return lyrics }
            let normalizedLines = lines.map { line -> String in
                let strict = normalized(line.text)
                // A line that is ENTIRELY a stage direction — "(Countin' them
                // bands …)", how LRCLIB marks background vocals — strict-
                // normalizes to nothing and could never match. Fall back to
                // its bare words so a Genius fragment quoted with the
                // parenthetical still finds it.
                return strict.isEmpty
                    ? normalized(line.text, keepingStageDirections: true)
                    : strict
            }
            // Best claim per line index. Scores: 1 for containment, the raw
            // Jaccard value otherwise.
            var claims: [Int: (score: Double, meaning: String)] = [:]
            func claim(_ index: Int, score: Double, _ meaning: String) {
                if let existing = claims[index], existing.score >= score { return }
                claims[index] = (score, meaning)
            }
            for referent in referents {
                let fragment = normalized(referent.fragment)
                // A fragment that is all stage directions ("(Ooh, yeah)") has
                // nothing left to match on.
                guard fragment.count > 1 else { continue }
                let fragmentTokens = Set(tokens(fragment))
                // Pass 1 — single lines: the tightest, most trustworthy
                // anchors, tried first.
                for start in 0..<lines.count {
                    let line = normalizedLines[start]
                    guard !line.isEmpty,
                          let score = matchScore(line,
                                                 fragment: fragment,
                                                 fragmentTokens: fragmentTokens) else {
                        continue
                    }
                    claim(start, score: score, referent.meaning)
                }
                // Pass 2 — multi-line joins, for fragments that SPAN our line
                // breaks. A window only qualifies when no single line inside it
                // matches on its own: a fragment sitting inside the window's
                // second line must not mark the window's first, and that case
                // is already pass 1's.
                for windowSize in 2...maxWindow {
                    guard windowSize <= lines.count else { break }
                    for start in 0...(lines.count - windowSize) {
                        let window = start..<start + windowSize
                        let joined = window.map { normalizedLines[$0] }
                            .filter { !$0.isEmpty }
                            .joined(separator: " ")
                        guard !joined.isEmpty,
                              matchScore(joined,
                                         fragment: fragment,
                                         fragmentTokens: fragmentTokens) != nil,
                              // The spanning check: no line of the window may
                              // match the fragment alone.
                              !window.contains(where: { line in
                                  matchScore(normalizedLines[line],
                                             fragment: fragment,
                                             fragmentTokens: fragmentTokens) != nil
                              }) else {
                            continue
                        }
                        claim(start, score: 1, referent.meaning)
                    }
                }
            }
            for (index, claim) in claims where lines.indices.contains(index) {
                lines[index].meaning = claim.meaning
            }
            return Lyrics(lines: lines)
        }

        /// `nil` = no match. Containment wins outright (a fragment quoted
        /// inside our line, our line inside a longer fragment, or a joined
        /// window inside a multi-line fragment); otherwise token overlap
        /// decides.
        nonisolated private static func matchScore(_ lineText: String,
                                                   fragment: String,
                                                   fragmentTokens: Set<String>) -> Double? {
            if lineText.contains(fragment) || fragment.contains(lineText) { return 1 }
            // Overlap is only meaningful for multi-token fragments: a single
            // word either appears (containment) or it doesn't — without this
            // guard every stray "yeah" fragment would fuzzy-match every
            // ad-lib line at Jaccard 1.0 against another one-word line.
            guard fragmentTokens.count > 1 else { return nil }
            let lineTokens = Set(tokens(lineText))
            guard !lineTokens.isEmpty else { return nil }
            let union = lineTokens.union(fragmentTokens).count
            let overlap = Double(lineTokens.intersection(fragmentTokens).count) / Double(union)
            return overlap >= overlapThreshold ? overlap : nil
        }

        /// Fold text for comparison: drop stage directions ("[Chorus]",
        /// "(Ooh, yeah)"), case, diacritics and punctuation (Genius writes ' '
        /// curly quotes, our sources write straight ones), then squeeze all
        /// whitespace to single spaces. Locale-free on purpose — two calls must
        /// agree with each other, not with the device region (unlike
        /// `LyricsService.normalized`, which is a lookup-key helper).
        nonisolated private static func normalized(_ text: String,
                                                   keepingStageDirections: Bool = false) -> String {
            var folded = text
            // Two passes so one level of nesting ("(see [this])") collapses too.
            if !keepingStageDirections {
                for _ in 0..<2 {
                    folded = folded.replacingOccurrences(
                        of: #"\[[^\[\]]*\]"#, with: " ", options: .regularExpression)
                    folded = folded.replacingOccurrences(
                        of: #"\([^()]*\)"#, with: " ", options: .regularExpression)
                }
            }
            folded = folded.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            // Anything that isn't a letter, digit or whitespace becomes a
            // space — that strips punctuation (including curly quotes) AND
            // keeps tokens from fusing across it. Letter checks are
            // Unicode-aware, so non-Latin lyrics survive intact.
            folded = String(folded.map { $0.isLetter || $0.isNumber || $0.isWhitespace ? $0 : " " })
            // Split AT whitespace (the predicate marks separators): inverting
            // it keeps the space runs as "words" and deletes every word —
            // which once made all normalized text empty runs of spaces that
            // "contained" each other and matched everything.
            return folded.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        }

        private nonisolated static func tokens(_ normalizedText: String) -> [String] {
            normalizedText.split(separator: " ").map(String.init)
        }

        // MARK: Genius payload shapes

        private struct SearchPayload: Decodable {
            let response: Response?
            struct Response: Decodable { let sections: [Section]? }
            struct Section: Decodable { let type: String?; let hits: [Hit]? }
            struct Hit: Decodable { let type: String?; let result: Result? }
            struct Result: Decodable { let id: Int? }
        }

        private struct ReferentsPayload: Decodable {
            let response: Response?
            struct Response: Decodable { let referents: [RawReferent]? }
            struct RawReferent: Decodable {
                let fragment: String?
                let annotations: [RawAnnotation]?
            }
            struct RawAnnotation: Decodable {
                let deleted: Bool?
                let plainBody: String?
                let votesTotal: Int?
                let pyongsCount: Int?

                /// Genius writes `votes_total` / `pyongs_count`; the singular
                /// `pyong_count` shows up in older payloads — accept either.
                /// Hand-rolled init because the two spellings can't both be
                /// CodingKeys for one property.
                enum Keys: String, CodingKey {
                    case deleted, body
                    case votesTotal = "votes_total"
                    case pyongsCount = "pyongs_count"
                    case pyongCount = "pyong_count"
                }

                init(from decoder: Decoder) throws {
                    let container = try decoder.container(keyedBy: Keys.self)
                    deleted = try container.decodeIfPresent(Bool.self, forKey: .deleted)
                    let body = try container.decodeIfPresent(Body.self, forKey: .body)
                    plainBody = body?.plain
                    votesTotal = try container.decodeIfPresent(Int.self, forKey: .votesTotal)
                    if let pyongs = try container.decodeIfPresent(Int.self, forKey: .pyongsCount) {
                        pyongsCount = pyongs
                    } else {
                        pyongsCount = try container.decodeIfPresent(Int.self, forKey: .pyongCount)
                    }
                }

                struct Body: Decodable { let plain: String? }
            }
        }
    }
}
