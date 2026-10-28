import AVFoundation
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
/// 3. **Bini** (`lyrics-api.binimum.org`, keyless) — TTML lyrics by title +
///    artist query, flagged `word`/`line`/`none` per entry. A word-timed hit
///    outranks everything below; anything lesser is only a last-resort
///    fallback after the line-level chain. (SpicyLyrics was evaluated and
///    skipped: its API needs a Spotify track id plus a keyed account —
///    neither of which this app has.)
/// 4. **QQ Music** — a real streaming service's lyric data, no key and no
///    login, with the deepest catalogue. Line-level;
/// 5. **KuGou** — another streaming service's lyric data, same keyless
///    HTTPS flow (search → id/accesskey → LRC download). Catches what QQ
///    lacks, especially C-pop. Line-level;
/// 6. **LRCLIB** — the community database, backing up whatever QQ and
///    KuGou lack.
///
/// Bini additionally tries the track's ISRC first (`lrc.red`) — the exact
/// recording's own TTML with no search — resolving the code via iTunes when
/// the track doesn't carry one.
///
/// All six converge on the same `Lyrics` model, so the pane doesn't care which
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
    private static var cache = LRUCache<String, Lyrics?>(limit: 60)

    /// Lookup that also refreshes `key`'s eviction recency. Returns `nil` only
    /// when the key is ABSENT — presence is tested with `contains(_:)`
    /// because `cache[key] == nil` is also true for a cached miss, and that
    /// distinction is the whole `[String: T?]` trap this cache lives with.
    private static func cacheGet(_ key: String) -> Lyrics?? {
        guard cache.contains(key) else { return nil }
        return cache.value(for: key)
    }

    /// Insert/overwrite that keeps `cache` within its bound, evicting the
    /// least-recently-touched entry. Never subscript-assign: `cache[key] =
    /// nil` would REMOVE a cached miss instead of storing it.
    private static func cacheSet(_ key: String, _ value: Lyrics?) {
        cache.set(value, for: key)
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
    /// 1. BOUNDED TIMEOUTS. The chain is serial (Unison → Bini → QQ → KuGou → LRCLIB), and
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
        if let resolved {
            autoSaveLyrics(resolved, for: track)
        }
        cacheSet(track.id, resolved)
        availability.resolved()
        return resolved
    }

    /// Whether this track has lyrics, answered from cache only — `nil` means we
    /// haven't looked yet. The UI must never block on the network for this, so
    /// callers warm the cache with `prefetch(_:)` instead of awaiting here.
    static func cachedHasLyrics(for track: MediaItem) -> Bool? {
        // Peek, not touch: a passive availability check must not refresh
        // recency (it runs on every track change for the lyrics button).
        guard let hit = cache.peek(track.id) else { return nil }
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
        for track in tracks where !cache.contains(track.id) {
            Task { _ = await lyrics(for: track) }
        }
    }

    private static func resolve(_ track: MediaItem) async -> Lyrics? {
        if case .localFile(let url) = track.source, let sidecar = sidecar(for: url) {
            var hit = sidecar
            hit.source = "File"
            return hit
        }
        // Embedded tags ride inside the audio file itself — offline, exact,
        // and free. Before any network provider.
        if case .localFile = track.source, let embedded = await embeddedLyrics(track) {
            return embedded
        }
        if let saved = loadAutoSavedLyrics(for: track) {
            return saved
        }
        if var unison = await unisonLyrics(track) {
            unison.source = "Unison"
            return unison
        }
        // Bini ISRC fast path first: the exact recording's own TTML, one
        // request, no search involved. Then the regular Bini search, which
        // is word-sync-first: a word-timed hit outranks the whole
        // line-level chain below, but a line/plain-only hit is parked as a
        // last resort rather than beating QQ's deeper catalogue.
        if var exact = await biniByISRC(track) {
            exact.source = "Bini"
            return exact
        }
        var biniFallback: Lyrics?
        if var bini = await biniLyrics(track) {
            bini.source = "Bini"
            if bini.isWordSynced { return bini }
            biniFallback = bini
        }
        if var qq = await qqLyrics(track) {
            qq.source = "QQ Music"
            return qq
        }
        if var kg = await kugouLyrics(track) {
            kg.source = "KuGou"
            return kg
        }
        if var lib = await lrclib(track) {
            lib.source = "LRCLIB"
            return lib
        }
        if var ovh = await lyricsOvh(track) {
            ovh.source = "lyrics.ovh"
            return ovh
        }
        return biniFallback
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
        if case .localFile = track.source, let embedded = await embeddedLyrics(track) {
            out.append(embedded)
        }
        if var unison = await unisonLyrics(track) {
            unison.source = "Unison"
            out.append(unison)
        }
        if var exact = await biniByISRC(track) {
            exact.source = "Bini"
            out.append(exact)
        }
        if var bini = await biniLyrics(track) {
            bini.source = "Bini"
            out.append(bini)
        }
        if var qq = await qqLyrics(track) {
            qq.source = "QQ Music"
            out.append(qq)
        }
        if var kg = await kugouLyrics(track) {
            kg.source = "KuGou"
            out.append(kg)
        }
        if var lib = await lrclib(track) {
            lib.source = "LRCLIB"
            out.append(lib)
        }
        if var ovh = await lyricsOvh(track) {
            ovh.source = "lyrics.ovh"
            out.append(ovh)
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
            autoSaveLyrics(sheet, for: track, forceSidecarOverwrite: true)
            cacheSet(track.id, sheet)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
            cache.removeValue(forKey: track.id)
        }
        availability.resolved()
    }

    // MARK: - Auto-Saved Offline Lyrics + Sidecar Export + Per-Track Timing Offset

    private static var lyricsFolder: URL {
        let url = DatabaseStore.folder.appendingPathComponent("Lyrics", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private static func safeFileStem(for id: String) -> String {
        var hash: UInt64 = 1469598103934665603
        for b in id.utf8 {
            hash ^= UInt64(b)
            hash &*= 1099511628211
        }
        return String(format: "lyrics_%016llx", hash)
    }

    /// Automatically persist resolved lyrics to `Documents/Lyrics/` as JSON
    /// (preserving word-sync spans, translations, and meanings) AND write a
    /// sidecar `.lrc` next to local audio files so lyrics work 100% offline.
    static func autoSaveLyrics(_ sheet: Lyrics, for track: MediaItem, forceSidecarOverwrite: Bool = false) {
        guard !sheet.lines.isEmpty else { return }
        let fileURL = lyricsFolder.appendingPathComponent("\(safeFileStem(for: track.id)).json")
        if let data = try? JSONEncoder().encode(sheet) {
            try? data.write(to: fileURL, options: .atomic)
        }
        if case .localFile(let audioURL) = track.source {
            let lrcURL = audioURL.deletingPathExtension().appendingPathExtension("lrc")
            if forceSidecarOverwrite || !FileManager.default.fileExists(atPath: lrcURL.path) {
                let lrcText = exportLRC(sheet)
                try? lrcText.write(to: lrcURL, atomically: true, encoding: .utf8)
            }
        }
    }

    private static func loadAutoSavedLyrics(for track: MediaItem) -> Lyrics? {
        loadAutoSavedLyrics(forID: track.id)
    }

    private static func loadAutoSavedLyrics(forID id: String) -> Lyrics? {
        let fileURL = lyricsFolder.appendingPathComponent("\(safeFileStem(for: id)).json")
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(Lyrics.self, from: data),
              !decoded.lines.isEmpty else {
            return nil
        }
        return decoded
    }

    /// Carry already-resolved lyrics from a stream item onto its downloaded
    /// local copy: the autosaved JSON is keyed by track id, and a download
    /// changes the id ("artistgrid.…" → "local.<path>"), so without this
    /// the local file's lyrics would need a fresh network lookup — i.e. no
    /// lyrics offline. Copies the JSON under the local id AND writes the
    /// sidecar `.lrc` next to the audio file (the offline resolve path reads
    /// the sidecar first). Called by the downloader right after each save.
    static func carryLyrics(fromItemID sourceID: String, toLocalAudio audioURL: URL) {
        guard let sheet = loadAutoSavedLyrics(forID: sourceID) else { return }
        let localID = "local.\(audioURL.path)"
        let fileURL = lyricsFolder.appendingPathComponent("\(safeFileStem(for: localID)).json")
        if let data = try? JSONEncoder().encode(sheet) {
            try? data.write(to: fileURL, options: .atomic)
        }
        let lrcURL = audioURL.deletingPathExtension().appendingPathExtension("lrc")
        if !FileManager.default.fileExists(atPath: lrcURL.path) {
            try? exportLRC(sheet).write(to: lrcURL, atomically: true, encoding: .utf8)
        }
    }

    /// Exports a `Lyrics` model into standard LRC text (`[mm:ss.xx]line`).
    static nonisolated func exportLRC(_ lyrics: Lyrics) -> String {
        var out: [String] = []
        for line in lyrics.lines {
            if let t = line.time, t >= 0 {
                let mins = Int(t) / 60
                let secs = t - Double(mins * 60)
                out.append(String(format: "[%02d:%05.2f]%@", mins, secs, line.text))
            } else {
                out.append(line.text)
            }
        }
        return out.joined(separator: "\n")
    }

    /// Parse raw user-supplied text (TTML, synced LRC, or plain text) into `Lyrics`.
    static nonisolated func parseUserAttachedText(_ raw: String, sourceLabel: String = "Attached") -> Lyrics? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if trimmed.contains("<tt") || trimmed.contains("<p ") {
            if var ttml = TTMLParser.parse(trimmed) {
                ttml.source = sourceLabel
                return ttml
            }
        }
        var lrc = parseLRC(trimmed)
        if !lrc.lines.isEmpty {
            lrc.source = sourceLabel
            return lrc
        }
        let plainLines = trimmed
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { LyricLine(time: nil, text: String($0)) }
        guard !plainLines.isEmpty else { return nil }
        return Lyrics(lines: plainLines, source: sourceLabel)
    }

    /// Manual search across LRCLIB, QQ Music & KuGou for custom title/artist queries in AttachLyricsSheet.
    /// Queries are sanitized (emoji + [v#] stripped) so leak titles match
    /// their clean provider spellings automatically.
    static func manualSearch(title: String, artist: String, duration: TimeInterval?) async -> [Lyrics] {
        let cleanTitle = sanitizeTrackQuery(title)
        let cleanArtist = sanitizeTrackQuery(artist)
        let synthetic = MediaItem(
            id: "manual.\(cleanTitle).\(cleanArtist)",
            title: cleanTitle.isEmpty ? title : cleanTitle,
            artistName: cleanArtist.isEmpty ? artist : cleanArtist,
            albumTitle: nil,
            albumArtistName: nil,
            duration: duration,
            artworkURL: nil,
            source: .localFile(fileURL: URL(fileURLWithPath: "/dev/null"))
        )
        var results: [Lyrics] = []
        if var qq = await qqLyrics(synthetic) {
            qq.source = "QQ Music"
            results.append(qq)
        }
        if var kg = await kugouLyrics(synthetic) {
            kg.source = "KuGou"
            results.append(kg)
        }
        if var lib = await lrclib(synthetic) {
            lib.source = "LRCLIB"
            results.append(lib)
        }
        return groupCandidates(results)
    }

    private nonisolated static let offsetPrefix = "AMRLyricOffset."

    /// Per-track lyric timing offset in seconds (positive = lyrics appear earlier, negative = later).
    static nonisolated func timingOffset(for trackID: String) -> TimeInterval {
        UserDefaults.standard.double(forKey: offsetPrefix + trackID)
    }

    static func setTimingOffset(_ offset: TimeInterval, for trackID: String) {
        let rounded = (offset * 20).rounded() / 20
        if abs(rounded) < 0.01 {
            UserDefaults.standard.removeObject(forKey: offsetPrefix + trackID)
        } else {
            UserDefaults.standard.set(rounded, forKey: offsetPrefix + trackID)
        }
        availability.resolved()
    }

    /// A `.ttml` or `.lrc` next to the audio file: exact, offline, and already
    /// in the right timing — nothing beats it when it exists.
    private static func sidecar(for audio: URL) -> Lyrics? {
        let ttmlURL = audio.deletingPathExtension().appendingPathExtension("ttml")
        if let ttmlText = try? String(contentsOf: ttmlURL, encoding: .utf8),
           let parsedTTML = TTMLParser.parse(ttmlText),
           !parsedTTML.lines.isEmpty {
            return parsedTTML
        }
        let url = audio.deletingPathExtension().appendingPathExtension("lrc")
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
        let parsed = parseLRC(text)
        return parsed.lines.isEmpty ? nil : parsed
    }

    // MARK: - Embedded file tags (USLT / ©lyr / Vorbis LYRICS)

    /// Lyrics baked into the audio file's own tags — ID3 `USLT`, iTunes
    /// `©lyr`, Vorbis `LYRICS`/`UNSYNCEDLYRICS`. Offline and exact, second
    /// only to an explicit sidecar. Matched by identifier substring so every
    /// container lands here regardless of its key scheme.
    private static func embeddedLyrics(_ track: MediaItem) async -> Lyrics? {
        guard case .localFile(let url) = track.source else { return nil }
        let asset = AVURLAsset(url: url)
        // No `.vorbisComment`: AVMetadataFormat has no such member (and
        // AVFoundation can't read FLAC tags anyway) — it never compiled.
        let formats: [AVMetadataFormat] = [.id3Metadata, .iTunesMetadata,
                                            .quickTimeMetadata]
        for format in formats {
            guard let items = try? await asset.loadMetadata(for: format) else { continue }
            for item in items {
                let id = item.identifier?.rawValue.lowercased() ?? ""
                guard id.contains("lyric") || id.contains("uslt") || id == "lyrics" else { continue }
                guard let text = try? await item.load(.stringValue),
                      !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
                if text.contains("[") {
                    let parsed = parseLRC(text)
                    if !parsed.lines.isEmpty {
                        var hit = parsed
                        hit.source = "Embedded"
                        return hit
                    }
                }
                let plain = text.split(separator: "\n", omittingEmptySubsequences: false)
                    .map { LyricLine(time: nil, text: String($0)) }
                if !plain.isEmpty {
                    return Lyrics(lines: plain, source: "Embedded")
                }
            }
        }
        return nil
    }

    // MARK: - lyrics.ovh (keyless plain-lyrics fallback)

    struct LyricsOvhResponse: Decodable { let lyrics: String? }

    /// lyrics.ovh: free, keyless, plain (unsynced) lyrics. Last resort — no
    /// timing, but a wall of correct words beats "No lyrics for this song."
    /// Queries go out sanitized (no emoji, no [v#]) so leak titles still hit.
    private static func lyricsOvh(_ track: MediaItem) async -> Lyrics? {
        let artist = sanitizeTrackQuery(track.artistName)
        let title = sanitizeTrackQuery(track.title)
        guard !artist.isEmpty, !title.isEmpty else { return nil }
        guard let artistQ = artist.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let titleQ = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://api.lyrics.ovh/v1/\(artistQ)/\(titleQ)") else { return nil }
        guard let (data, _) = try? await http.data(from: url),
              let res = try? JSONDecoder().decode(LyricsOvhResponse.self, from: data),
              let text = res.lyrics?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else { return nil }
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
            .map { LyricLine(time: nil, text: String($0)) }
        guard !lines.isEmpty else { return nil }
        return Lyrics(lines: lines, source: "lyrics.ovh")
    }

    // MARK: - Title sanitizing (emoji + [v#])

    /// Strips ArtistGrid-style version tags: `[v7]`, `(v5)`, `{V12}`, or a
    /// trailing `v7`. Case-insensitive.
    static nonisolated func stripVersionTag(_ raw: String) -> String {
        var out = raw
        out = out.replacingOccurrences(of: #"[\(\[{]\s*v\s*\d+\s*[\)\]}]"#,
                                       with: "", options: [.regularExpression, .caseInsensitive])
        out = out.replacingOccurrences(of: #"\s+v\s*\d+\s*$"#,
                                       with: "", options: [.regularExpression, .caseInsensitive])
        return out.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Strips emoji (presentation emoji, pictographs, variation selectors
    /// and zero-width joiners left behind between them).
    static nonisolated func stripEmoji(_ raw: String) -> String {
        let filtered = raw.unicodeScalars.filter { scalar in
            if scalar.value == 0xFE0F || scalar.value == 0x200D { return false }
            let props = scalar.properties
            if props.isEmojiPresentation { return false }
            if props.isEmoji && scalar.value >= 0x2600 { return false }
            return true
        }
        return String(String.UnicodeScalarView(filtered))
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Query-grade title: no emoji, no version tag, collapsed whitespace.
    /// Used for provider queries and manual search so leak titles still hit.
    static nonisolated func sanitizeTrackQuery(_ raw: String) -> String {
        let clean = stripEmoji(stripVersionTag(raw))
        return clean.replacingOccurrences(of: #"\s+"#, with: " ",
                                          options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Base identity key for latest-version grouping: sanitized, folded to
    /// bare alphanumerics. `[v5]` and `[v7]` of one song share a key.
    static nonisolated func versionGroupKey(title: String, artist: String) -> String {
        func fold(_ s: String) -> String {
            sanitizeTrackQuery(s)
                .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
                .lowercased()
                .filter { $0.isLetter || $0.isNumber }
        }
        return fold(title) + "|" + fold(artist)
    }

    /// Highest `[v#]` found in a title, or 0 when untagged.
    static nonisolated func versionNumber(of title: String) -> Int {
        let pattern = #"v\s*(\d+)"#
        guard let range = title.range(of: pattern, options: [.regularExpression, .caseInsensitive]) else {
            return 0
        }
        let digits = title[range].filter(\.isNumber)
        return Int(digits) ?? 0
    }

    // MARK: - Offline prefetch for the whole library

    /// True when an offline copy (sidecar-adjacent JSON) already exists, so
    /// the background prefetch can skip the file without parsing anything.
    static func hasOfflineLyrics(for track: MediaItem) -> Bool {
        if case .localFile(let url) = track.source,
           FileManager.default.fileExists(
               atPath: url.deletingPathExtension().appendingPathExtension("lrc").path) {
            return true
        }
        return FileManager.default.fileExists(
            atPath: lyricsFolder.appendingPathComponent("\(safeFileStem(for: track.id)).json").path)
    }

    /// Best-effort background pass: resolve + auto-save lyrics for library
    /// tracks that have no offline copy yet (bounded per launch, 4-wide, so
    /// a big library doesn't storm the providers). Makes every library
    /// track's lyrics available offline — pane opens instant, airplane-safe.
    static func prefetchMissingLibraryLyrics(_ tracks: [MediaItem], limit: Int = 120) {
        let missing = tracks.filter {
            !cache.contains($0.id) && !hasOfflineLyrics(for: $0)
        }
        guard !missing.isEmpty else { return }
        Task {
            var budget = min(limit, missing.count)
            await withTaskGroup(of: Void.self) { group in
                var iterator = missing.makeIterator()
                for _ in 0..<min(4, budget) {
                    guard let next = iterator.next() else { break }
                    group.addTask { _ = await lyrics(for: next) }
                }
                while await group.next() != nil {
                    budget -= 1
                    guard budget > 0, let next = iterator.next() else { break }
                    group.addTask { _ = await lyrics(for: next) }
                }
            }
        }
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

    // MARK: - Bini ISRC fast path + resolver

    /// ISRCs resolved via the iTunes Search API for tracks that don't carry
    /// one (local files, YouTube-engine rows, Deezer album tracks). Keyed by
    /// `MediaItem.id`; a cached miss (`nil`) means "no ISRC on iTunes either"
    /// so we don't re-search every open. Bounded — entries are tiny.
    private static var isrcCache: [String: String?] = [:]

    /// The track's ISRC: captured from Deezer payloads when present (Deezer
    /// search/album entries carry it; iTunes payloads do not, verified
    /// against the live API), otherwise resolved once through the (free,
    /// keyless) Deezer search by title + artist, preferring an artist +
    /// duration match so a live cut or cover doesn't donate its code.
    static func resolveISRC(for track: MediaItem) async -> String? {
        if let isrc = track.isrc, !isrc.isEmpty { return isrc }
        if let hit = isrcCache[track.id] { return hit }
        let found = await searchISRC(title: track.title, artist: track.artistName, duration: track.duration)
        isrcCache[track.id] = found
        if isrcCache.count > 500 { isrcCache.removeAll() }
        return found
    }

    private struct DeezerISRCResponse: Decodable {
        struct Track: Decodable {
            struct Artist: Decodable { let name: String? }
            let isrc: String?
            let duration: Double?
            let artist: Artist?
        }
        let data: [Track]?
    }

    private static func searchISRC(title: String, artist: String, duration: TimeInterval?) async -> String? {
        let query = ([title] + (artist.isEmpty || artist == MediaItem.unknownArtist ? [] : [artist])).joined(separator: " ")
        guard !query.isEmpty,
              var components = URLComponents(string: "https://api.deezer.com/search/track") else { return nil }
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: "5"),
        ]
        guard let url = components.url,
              let (data, response) = try? await http.data(from: url),
              (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? false,
              let decoded = try? JSONDecoder().decode(DeezerISRCResponse.self, from: data),
              let tracks = decoded.data, !tracks.isEmpty else { return nil }
        let wantArtist = artist.lowercased()
        let want = duration ?? 0
        // Same artist + duration within 4s (same take), else the top hit
        // with a code — anything beats another fuzzy search downstream.
        if let close = tracks.first(where: { t in
            guard let isrc = t.isrc, !isrc.isEmpty else { return false }
            guard (t.artist?.name?.lowercased() ?? "").contains(wantArtist) || wantArtist.isEmpty else { return false }
            guard let d = t.duration, want > 0 else { return true }
            return abs(d - want) <= 4
        }),
           let isrc = close.isrc, !isrc.isEmpty {
            return isrc
        }
        return tracks.compactMap(\.isrc).first(where: { !$0.isEmpty })
    }

    /// Exact-recording TTML filed under the ISRC (`lrc.red/s/{ISRC}.ttml` —
    /// Apple Music's own word-timed files, no key, one request). nil when
    /// there is no ISRC or nothing is filed under it; the caller falls back
    /// to the title search.
    static func biniByISRC(_ track: MediaItem) async -> Lyrics? {
        guard let isrc = await resolveISRC(for: track),
              let url = URL(string: "https://lrc.red/s/\(isrc).ttml"),
              let (data, response) = try? await http.data(from: url),
              (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? false,
              let ttml = String(data: data, encoding: .utf8),
              !ttml.isEmpty,
              let parsed = TTMLParser.parse(ttml),
              !parsed.lines.isEmpty else {
            return nil
        }
        return parsed
    }

    // MARK: - Bini (word-synced TTML, keyless)

    /// `lyrics-api.binimum.org/getLyrics?q=title+artist` (no key) answers a
    /// `results` array carrying `track_name` / `artist_name` / `duration` /
    /// `timing_type` (`word` / `line` / `none`) plus a `lyricsUrl` pointing at
    /// a TTML file — the same shape `TTMLParser` already eats, word spans
    /// included. Word-timed entries sort first, then closest duration, and
    /// the first three entries are tried (a stale `lyricsUrl` 404s rather
    /// than failing the lookup).
    struct BiniSearchResponse: Decodable {
        struct Entry: Decodable {
            let track_name: String?
            let artist_name: String?
            let duration: Double?
            let timing_type: String?
            let lyricsUrl: String?
        }
        let results: [Entry]?
    }

    private static func biniLyrics(_ track: MediaItem) async -> Lyrics? {
        let title = sanitizeTrackQuery(track.title)
        let artist = sanitizeTrackQuery(track.artistName)
        guard !title.isEmpty else { return nil }
        guard var components = URLComponents(string: "https://lyrics-api.binimum.org/getLyrics") else {
            return nil
        }
        let query = ([title] + (artist.isEmpty ? [] : [artist])).joined(separator: " ")
        components.queryItems = [URLQueryItem(name: "q", value: query)]
        guard let url = components.url,
              let (data, response) = try? await http.data(from: url),
              (response as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? false,
              let decoded = try? JSONDecoder().decode(BiniSearchResponse.self, from: data),
              let results = decoded.results, !results.isEmpty else {
            return nil
        }
        let wantDuration = track.duration ?? 0
        // Named parameters throughout: the shorthand-$0 version of this
        // comparator blew the inference engine (nested $0 inside map).
        let ranked = results.sorted { a, b in
            let wordA = a.timing_type?.lowercased() == "word" ? 0 : 1
            let wordB = b.timing_type?.lowercased() == "word" ? 0 : 1
            if wordA != wordB { return wordA < wordB }
            let gapA = a.duration.map { d in abs(d - wantDuration) } ?? .greatestFiniteMagnitude
            let gapB = b.duration.map { d in abs(d - wantDuration) } ?? .greatestFiniteMagnitude
            return gapA < gapB
        }
        for entry in ranked.prefix(3) {
            guard let ttmlString = entry.lyricsUrl,
                  let ttmlURL = URL(string: ttmlString),
                  let (ttmlData, ttmlResponse) = try? await http.data(from: ttmlURL),
                  (ttmlResponse as? HTTPURLResponse).map({ (200..<300).contains($0.statusCode) }) ?? false,
                  let ttml = String(data: ttmlData, encoding: .utf8),
                  !ttml.isEmpty,
                  let parsed = TTMLParser.parse(ttml),
                  !parsed.lines.isEmpty else {
                continue
            }
            return parsed
        }
        return nil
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

    // MARK: - KuGou

    /// KuGou's lyric web endpoints are open and keyless over HTTPS: search
    /// returns candidates with an `id` + `accesskey`, and the download
    /// endpoint answers `fmt=lrc` with base64 LRC (`fmt=krc` is KuGou's
    /// encrypted karaoke format — never requested). No Referer games like
    /// QQ; the shared session's real User-Agent suffices.
    struct KuGouSearchResponse: Decodable {
        struct Candidate: Decodable {
            let id: String?
            let accesskey: String?
            let song: String?
            let singer: String?
            /// Track length in MILLISECONDS (QQ uses seconds) — same
            /// duration-exact ranking, divided by 1000.
            let duration: Int?
        }
        let candidates: [Candidate]?
    }

    struct KuGouLyricResponse: Decodable {
        let content: String?
    }

    private static func kugouLyrics(_ track: MediaItem) async -> Lyrics? {
        guard let (id, accesskey) = await kugouMatch(track) else { return nil }
        guard var components = URLComponents(string: "https://lyrics.kugou.com/download") else {
            return nil
        }
        components.queryItems = [
            URLQueryItem(name: "ver", value: "1"),
            URLQueryItem(name: "client", value: "pc"),
            URLQueryItem(name: "id", value: id),
            URLQueryItem(name: "accesskey", value: accesskey),
            URLQueryItem(name: "fmt", value: "lrc"),
            URLQueryItem(name: "charset", value: "utf8"),
        ]
        guard let url = components.url,
              let (data, _) = try? await http.data(from: url),
              let decoded = decode(KuGouLyricResponse.self, from: data),
              let raw = decoded.content, !raw.isEmpty else {
            return nil
        }
        // `fmt=lrc` answers base64. Sniff before decoding (same "[" rule
        // as QQ) in case the endpoint ever returns plain text.
        let text = raw.contains("[") ? raw : decodeBase64(raw) ?? raw
        let parsed = parseLRC(text)
        guard !parsed.lines.isEmpty else { return nil }
        return parsed
    }

    /// Find KuGou's lyric (id, accesskey) for a track. Same discipline as
    /// QQ: title must actually match (titleMatches gate against covers) and
    /// one of the credited artists must perform it, then rank by title
    /// exactness and duration closeness. KuGou's singer is a plain string
    /// (not structured like QQ's), so matching is normalized-contains.
    private static func kugouMatch(_ track: MediaItem) async -> (String, String)? {
        let candidates = titleCandidates(track.title)
        let title = candidates.first ?? track.title
        let artists = artistCandidates(track.artistName)
        for artist in artists {
            guard var components = URLComponents(string: "https://lyrics.kugou.com/search") else {
                return nil
            }
            var queryItems = [
                URLQueryItem(name: "ver", value: "1"),
                URLQueryItem(name: "man", value: "yes"),
                URLQueryItem(name: "client", value: "pc"),
                URLQueryItem(name: "keyword", value: "\(title) \(artist)".trimmingCharacters(in: .whitespaces)),
                URLQueryItem(name: "hash", value: ""),
            ]
            if let duration = track.duration {
                queryItems.append(URLQueryItem(name: "duration", value: String(Int((duration * 1000).rounded()))))
            }
            components.queryItems = queryItems
            guard let url = components.url,
                  let (data, _) = try? await http.data(from: url),
                  let response = decode(KuGouSearchResponse.self, from: data),
                  let entries = response.candidates, !entries.isEmpty else {
                continue
            }
            let want = normalized(candidates.first ?? track.title)
            let best = entries
                .filter { $0.id != nil && $0.accesskey != nil
                          && titleMatches($0.song, wanted: candidates)
                          && kugouArtistMatches($0.singer, wanted: artists) }
                .max {
                    kugouRank($0, want: want, duration: track.duration)
                        < kugouRank($1, want: want, duration: track.duration)
                }
            if let id = best?.id, let accesskey = best?.accesskey { return (id, accesskey) }
        }
        return nil
    }

    private static func kugouArtistMatches(_ singer: String?, wanted artists: [String]) -> Bool {
        guard let singer else { return false }
        let name = normalized(singer)
        guard !name.isEmpty else { return false }
        return artists.contains { artist in
            let want = normalized(artist)
            guard !want.isEmpty else { return false }
            return name == want || (want.count >= 5 && name.contains(want))
        }
    }

    private static func kugouRank(_ entry: KuGouSearchResponse.Candidate,
                                  want: String,
                                  duration: TimeInterval?) -> Double {
        var score = 0.0
        if let name = entry.song.map(normalized) {
            if name == want {
                score += 60
            } else if name.hasPrefix(want) || want.hasPrefix(name) {
                score += 30
            }
        }
        if let duration, let millis = entry.duration {
            score -= abs(Double(millis) / 1000 - duration)
        } else {
            score -= 5
        }
        return score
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
    static nonisolated func parseLRC(_ text: String) -> Lyrics {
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
        /// and same `[String: T?]` trap — as the lyrics cache above: a cached
        /// miss must stick, so presence goes through `contains(_:)`, never a
        /// nil-comparison.
        ///
        /// BOUNDED: 60 entries, the shared LRU. Each entry is a handful of
        /// short strings, so the footprint is trivial — the bound exists so
        /// a day-long session cannot grow the map one entry per track played
        /// forever, and 60 keeps every track reachable in a normal pane-open
        /// sweep.
        private static var cache = LRUCache<String, [Referent]?>(limit: 60)

        /// `lyrics` with `LyricLine.meaning` filled in, or `nil` when Genius had
        /// nothing (or any step failed — silent, per house style). Never blocks
        /// the first paint: the pane calls this only after lyrics are on screen.
        static func annotated(_ lyrics: Lyrics, for track: MediaItem) async -> Lyrics? {
            let referents = await self.referents(for: track)
            guard !referents.isEmpty else { return nil }
            return apply(referents, to: lyrics)
        }

        /// Genius referents for a track, from cache when possible. Empty on any
        /// failure. Presence (and recency) goes through `contains(_:)`, never
        /// `cache[key]`, so a cached miss still reads as a hit.
        private static func referents(for track: MediaItem) async -> [Referent] {
            if cache.contains(track.id) {
                // `value(for:)` is doubly-optional here (cached misses are
                // nil): collapse once, then default to empty.
                let hit: [Referent]? = cache.value(for: track.id) ?? nil
                return hit ?? []
            }
            let resolved = await resolveReferents(for: track)
            cache.set(resolved.isEmpty ? nil : resolved, for: track.id)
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
            // Same sheet with annotations stamped on, not a new resolve:
            // keep the winner's credit (dropping source flipped the pane
            // header back to "Lyrics" the moment meanings landed).
            var out = Lyrics(lines: lines)
            out.source = lyrics.source
            out.altSources = lyrics.altSources
            return out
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
