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
struct LyricIndexEntry: Sendable {
    let track: MediaItem
    let lines: [String]
}

@MainActor
enum LyricsService {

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
        // Offline songs only go online when the Settings switch allows it.
        if track.localFileURL != nil,
           !(FileDefaults.shared.object(forKey: "AMRModFetchOfflineLyrics") as? Bool ?? true) { return nil }
        return await moduleSheets(track, mode: "best").first
    }

    static func savedLyrics(for track: MediaItem) async -> Lyrics? {
        if let pinned = lyricOverride(for: track) { return pinned }
        if case .localFile(let url) = track.source, let sidecar = sidecar(for: url) { return sidecar }
        if case .localFile = track.source, let embedded = await embeddedLyrics(track) { return embedded }
        return loadAutoSavedLyrics(for: track)
    }

    static func libraryLyricsIndex() async -> [LyricIndexEntry] {
        var index: [LyricIndexEntry] = []
        for track in MediaLibrary.shared.albums.flatMap(\.tracks) {
            if Task.isCancelled { return index }
            guard let sheet = await savedLyrics(for: track) else { continue }
            index.append(LyricIndexEntry(track: track, lines: sheet.lines.map(\.text)))
        }
        return index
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
        out += await moduleSheets(track, mode: "all")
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
        guard let data = FileDefaults.shared.data(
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
            FileDefaults.shared.set(data, forKey: key)
            autoSaveLyrics(sheet, for: track, forceSidecarOverwrite: true)
            cacheSet(track.id, sheet)
        } else {
            FileDefaults.shared.removeObject(forKey: key)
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
    /// changes the id ("tracker.…" → "local.<path>"), so without this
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
        let results = await moduleSheets(synthetic, mode: "manual")
        return groupCandidates(results)
    }

    private nonisolated static let offsetPrefix = "AMRLyricOffset."

    /// Per-track lyric timing offset in seconds (positive = lyrics appear earlier, negative = later).
    static nonisolated func timingOffset(for trackID: String) -> TimeInterval {
        FileDefaults.shared.double(forKey: offsetPrefix + trackID)
    }

    static func setTimingOffset(_ offset: TimeInterval, for trackID: String) {
        let rounded = (offset * 20).rounded() / 20
        if abs(rounded) < 0.01 {
            FileDefaults.shared.removeObject(forKey: offsetPrefix + trackID)
        } else {
            FileDefaults.shared.set(rounded, forKey: offsetPrefix + trackID)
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

    // MARK: - Title sanitizing (emoji + [v#])

    /// Strips Tracker-style version tags: `[v7]`, `(v5)`, `{V12}`, or a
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

    // MARK: - Lyrics modules

    /// The app fetches no lyrics on its own: every network sheet comes from an installed
    /// lyrics module (`getLyrics`), returned raw and parsed here.
    private static func moduleSheets(_ track: MediaItem, mode: String) async -> [Lyrics] {
        let query: [String: Any] = [
            "title": track.title, "artist": track.artistName,
            "album": track.albumTitle ?? NSNull(), "duration": track.duration ?? NSNull(),
            "isrc": track.isrc ?? NSNull(), "youtubeId": youtubeVideoID(track) ?? NSNull(),
            "mode": mode,
        ]
        return await ModuleRegistry.shared.lyricsSheets(query).compactMap(sheet)
    }

    /// One module sheet `{source, format: lrc|ttml|plain, body, translation?}` → Lyrics.
    static nonisolated func sheet(_ raw: [String: Any]) -> Lyrics? {
        guard let body = raw["body"] as? String, !body.isEmpty else { return nil }
        var parsed: Lyrics?
        switch raw["format"] as? String {
        case "ttml": parsed = TTMLParser.parse(body)
        case "plain":
            parsed = Lyrics(lines: body.split(separator: "\n", omittingEmptySubsequences: false)
                .map { LyricLine(time: nil, text: String($0)) })
        default: parsed = parseLRC(body)
        }
        guard var lyrics = parsed, !lyrics.lines.isEmpty else { return nil }
        // A translation (QQ's `trans`) is LRC aligned 1:1 with the lines when the counts match.
        if let trans = raw["translation"] as? String, !trans.isEmpty {
            let transLines = parseLRC(trans).lines.map(\.text)
            if transLines.count == lyrics.lines.count {
                lyrics = Lyrics(lines: zip(lyrics.lines, transLines).map { line, text in
                    var copy = line
                    let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    copy.translation = clean.isEmpty ? nil : clean
                    return copy
                })
            }
        }
        lyrics.source = raw["source"] as? String ?? ""
        return lyrics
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

    // MARK: - Shared helpers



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

        /// Annotations come from a lyrics module's `getMeanings`; none installed, none shown.
        private static func resolveReferents(for track: MediaItem) async -> [Referent] {
            await ModuleRegistry.shared.meanings(["title": track.title, "artist": track.artistName])
                .compactMap { raw in
                    guard let fragment = (raw["fragment"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
                          let meaning = (raw["meaning"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
                          !fragment.isEmpty, !meaning.isEmpty else { return nil }
                    return Referent(fragment: fragment, meaning: meaning)
                }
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
    }
}
