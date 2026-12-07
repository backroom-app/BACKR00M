import AVFoundation
import Foundation

struct LyricIndexEntry: Sendable {
    let track: MediaItem
    let lines: [String]
}

@MainActor
enum LyricsService {

    private static let sheets = Store<String, Lyrics?>(LyricLookup.policy())

    private static let embeddedLines = Store<String, [String]?>(StorePolicy(
        name: "EmbeddedLyricLines",
        version: 1,
        memoryLimit: 50_000,
        isFresh: { _, _ in true },
        persistence: .memory
    ))

    private static func syncedKey(_ id: String) -> String { "synced|" + id }

    @MainActor
    final class Availability: ObservableObject {
        @Published private(set) var revision = 0
        fileprivate func resolved() { revision &+= 1 }
    }
    static let availability = Availability()

    private static func cachedLyrics(for track: MediaItem) -> StoreLookup<Lyrics?> {
        if let pinned = lyricOverride(for: track) { return .fresh(pinned) }
        return sheets.cached(track.id)
    }

    static func lyrics(for track: MediaItem, onUpdate: (@MainActor (Lyrics?) -> Void)? = nil) async -> Lyrics? {
        await outcome(for: track, onUpdate: onUpdate).sheet
    }

    static func outcome(for track: MediaItem, onUpdate: (@MainActor (Lyrics?) -> Void)? = nil) async -> LyricOutcome {
        if let pinned = lyricOverride(for: track) {
            if sheets.cached(track.id).value != .some(pinned) { sheets.put(pinned, for: track.id) }
            return .found(pinned)
        }
        return await stored(track.id, label: track.title, onUpdate: onUpdate) {
            defer { availability.resolved() }
            let resolved = try await resolve(track)
            if let resolved { autoSaveLyrics(resolved, for: track) }
            return resolved
        }
    }

    static func syncedLyrics(for track: MediaItem, first: Lyrics?) async -> Lyrics? {
        guard let first else { return nil }
        if first.isSynced { return first }
        if track.localFileURL != nil, !ModSettings.shared.fetchOfflineLyrics { return nil }
        return await stored(syncedKey(track.id), label: track.title + " synced", onUpdate: nil) {
            let all = await candidates(for: track)
            return try LyricLookup.synced(all.sheets.automaticSynced, unreachable: all.unreachable)
        }.sheet
    }

    private static func stored(_ key: String,
                               label: String,
                               onUpdate: (@MainActor (Lyrics?) -> Void)?,
                               fetch: @escaping @MainActor () async throws -> Lyrics?) async -> LyricOutcome {
        let start = CFAbsoluteTimeGetCurrent()
        if case .fresh(let hit) = sheets.cached(key) {
            logSource(label, "memory", start)
            Activity.note(.lyrics, "", .text(label), detail: "From memory")
            return hit.map(LyricOutcome.found) ?? .nothing
        }
        var source = sheets.isLoading(key) ? "network" : "disk"
        let outcome = await LyricLookup.outcome(key, in: sheets, label: label, onUpdate: onUpdate) {
            source = "network"
            return try await fetch()
        }
        logSource(label, outcome == .unreachable ? "\(source), could not load," : source, start)
        return outcome
    }

    private static func logSource(_ label: String, _ source: String, _ start: CFAbsoluteTime) {
        TouchLog.log("lyrics \(label) from \(source) \(Int((CFAbsoluteTimeGetCurrent() - start) * 1000))ms")
    }

    static func cachedHasLyrics(for track: MediaItem) -> Bool? {
        guard let hit = cachedLyrics(for: track).value else { return nil }
        return !(hit?.lines.isEmpty ?? true)
    }

    static func prefetch(_ tracks: [MediaItem]) {
        for track in tracks where !sheets.isLoading(track.id) {
            guard case .notReady = sheets.cached(track.id) else { continue }
            Task { _ = await lyrics(for: track) }
        }
    }

    private static func resolve(_ track: MediaItem) async throws -> Lyrics? {
        if case .localFile(let url) = track.source, let sidecar = sidecar(for: url, id: track.id) {
            var hit = sidecar
            hit.source = LyricSidecar.label
            return hit
        }
        if case .localFile = track.source, let embedded = await embeddedLyrics(track) {
            return embedded
        }
        if let saved = loadAutoSavedLyrics(forID: track.id) {
            return saved
        }
        if track.localFileURL != nil,
           !ModSettings.shared.fetchOfflineLyrics { return nil }
        return try await moduleSheets(track, mode: "best").first
    }

    static func libraryLyricsIndex() async -> [LyricIndexEntry] {
        await MediaLibrary.shared.ready()
        let tracks = MediaLibrary.shared.albums.flatMap(\.tracks)
        let pinned = tracks.map { lyricOverride(for: $0).map(LyricFileRead.texts) }
        let files = lyricFiles
        let reads = await Work.background(.userInitiated) {
            zip(tracks, pinned).map { track, pin in
                LyricFileRead.read(track, pinned: pin, saved: files.value(Self.lyricFileName(for: track.id)))
            }
        }
        var embedded: [Int: [String]] = [:]
        var waiting: [(slot: Int, key: String, audio: URL)] = []
        for (slot, read) in reads.enumerated() where read.lines == nil {
            guard let key = read.embeddedKey, let audio = read.audio else { continue }
            if let hit = embeddedLines.cached(key).value {
                embedded[slot] = hit
            } else {
                waiting.append((slot, key, audio))
            }
        }
        await withTaskGroup(of: (slot: Int, key: String, tags: TagLyrics).self) { group in
            var queue = waiting[...]
            var running = 0
            while running > 0 || !queue.isEmpty {
                while running < 4, !Task.isCancelled, let job = queue.popFirst() {
                    group.addTask { (job.slot, job.key, await Self.embeddedLyrics(at: job.audio)) }
                    running += 1
                }
                guard running > 0, let done = await group.next() else { break }
                running -= 1
                let lines = done.tags.sheet.map(LyricFileRead.texts)
                if done.tags.canKeep(cancelled: Task.isCancelled) { embeddedLines.put(lines, for: done.key) }
                embedded[done.slot] = lines
            }
        }
        return zip(tracks, reads).enumerated().compactMap { slot, pair in
            pair.1.lines(embedded: embedded[slot]).map { LyricIndexEntry(track: pair.0, lines: $0) }
        }
    }

    static func candidates(for track: MediaItem) async -> (sheets: [Lyrics], unreachable: Bool) {
        var out: [Lyrics] = []
        if case .localFile(let url) = track.source, let sidecar = sidecar(for: url, id: track.id) {
            var hit = sidecar
            hit.source = LyricSidecar.label
            out.append(hit)
        }
        if case .localFile = track.source, let embedded = await embeddedLyrics(track) {
            out.append(embedded)
        }
        var unreachable = false
        do {
            out += try await moduleSheets(track, mode: "all")
        } catch {
            unreachable = true
        }
        return (groupCandidates(out), unreachable)
    }

    static nonisolated func groupCandidates(_ sheets: [Lyrics]) -> [Lyrics] {
        var groups: [Lyrics] = []
        for var sheet in sheets {
            if let i = groups.firstIndex(where: { isSameSheet($0, sheet) }) {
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

    static nonisolated func isSameSheet(_ a: Lyrics, _ b: Lyrics) -> Bool {
        lyricSimilarity(a, b) >= 0.9
    }

    static nonisolated func lyricSimilarity(_ a: Lyrics, _ b: Lyrics) -> Double {
        func bag(_ lyrics: Lyrics) -> [String] {
            lyrics.lines.map { lyricLineKey($0.text) }.filter { !$0.isEmpty }
        }
        let x = bag(a), y = bag(b)
        guard !x.isEmpty, !y.isEmpty else { return 0 }
        var rest: [String: Int] = [:]
        for line in y { rest[line, default: 0] += 1 }
        var hit = 0
        for line in x {
            if let left = rest[line], left > 0 {
                hit += 1
                rest[line] = left - 1
            }
        }
        return Double(hit) / Double(max(x.count, y.count))
    }

    private static nonisolated func lyricLineKey(_ text: String) -> String {
        normalized(text)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .joined()
    }

    static func adoptCandidate(_ candidate: Lyrics, for track: MediaItem) {
        sheets.put(candidate, for: track.id)
        availability.resolved()
    }

    private static let overridePrefix = "AMRLyricOverride."
    private static let overrides = SavedFile<[String: Lyrics]>("Lyric Overrides.json", format: .json)

    static func lyricOverride(for track: MediaItem, file: SavedFile<[String: Lyrics]> = overrides,
                              defaults: FileDefaults = .shared) -> Lyrics? {
        if let sheet = file.value?[track.id] { return sheet }
        let key = overridePrefix + track.id
        guard let data = defaults.data(forKey: key),
              let sheet = try? JSONDecoder().decode(Lyrics.self, from: data)
        else {
            #if DEBUG
            SavedMoveLog.log(overridePrefix + "*", "Lyric Overrides.json", ok: false)
            #endif
            return nil
        }
        #if DEBUG
        SavedMoveLog.log(overridePrefix + "*", "Lyric Overrides.json", ok: true)
        #endif
        file.update(default: [:]) { $0[track.id] = sheet }
        defaults.removeObject(forKey: key)
        return sheet
    }

    static func setLyricOverride(_ sheet: Lyrics?, for track: MediaItem) {
        let key = overridePrefix + track.id
        FileDefaults.shared.removeObject(forKey: key)
        if let sheet {
            overrides.update(default: [:]) { $0[track.id] = sheet }
            sheets.put(sheet, for: track.id)
        } else {
            overrides.update(default: [:]) { $0[track.id] = nil }
            sheets.invalidate(track.id)
        }
        availability.resolved()
    }

    private static let lyricFiles = SavedFolder<Lyrics>(
        directory: DatabaseStore.folder.appendingPathComponent("Lyrics", isDirectory: true))

    private nonisolated static func lyricFileName(for id: String) -> String { "\(safeFileStem(for: id)).json" }

    private nonisolated static func safeFileStem(for id: String) -> String {
        var hash: UInt64 = 1469598103934665603
        for b in id.utf8 {
            hash ^= UInt64(b)
            hash &*= 1099511628211
        }
        return String(format: "lyrics_%016llx", hash)
    }

    private static func autoSaveLyrics(_ sheet: Lyrics, for track: MediaItem) {
        guard !sheet.lines.isEmpty, LyricSidecar.keepsAppCopy(source: sheet.source) else { return }
        lyricFiles.save(sheet, as: lyricFileName(for: track.id))
    }

    private static func loadAutoSavedLyrics(forID id: String) -> Lyrics? {
        guard let decoded = lyricFiles.value(lyricFileName(for: id)), !decoded.lines.isEmpty else {
            return nil
        }
        return decoded
    }

    static func carryLyrics(fromItemID sourceID: String, toLocalAudio audioURL: URL) {
        let pinned = overrides.value?[sourceID].flatMap { LyricSidecar.keepsAppCopy(source: $0.source) && !$0.lines.isEmpty ? $0 : nil }
        guard let sheet = pinned ?? loadAutoSavedLyrics(forID: sourceID) else { return }
        lyricFiles.save(sheet, as: lyricFileName(for: DatabaseStore.localID(audioURL)))
    }

    private static let oldCopiesKey = "AMRLyricOldCopiesSetAside"

    static func setAsideOldAppCopies() async {
        guard !FileDefaults.shared.bool(forKey: oldCopiesKey) else { return }
        let files = lyricFiles
        guard FileManager.default.fileExists(atPath: files.url("").path) else {
            FileDefaults.shared.set(true, forKey: oldCopiesKey)
            return
        }
        await MediaLibrary.shared.ready()
        let songs = MediaLibrary.shared.albums.flatMap(\.tracks).compactMap { track -> (id: String, audio: URL, saved: String)? in
            guard case .localFile(let url) = track.source else { return nil }
            return (track.id, url, lyricFileName(for: track.id))
        }
        let music = DatabaseStore.folder
        let backup = files.url("Old app copies")
        let cleared = await Work.background(.utility) {
            let stuck = songs.filter {
                LyricSidecar.hasAppCopy(beside: $0.audio) || files.value($0.saved)?.source == LyricSidecar.label
            }
            return (songs: stuck, count: LyricSidecar.setAsideAll(in: music, into: backup))
        }
        for song in cleared.songs {
            files.remove(song.saved)
            sheets.invalidate(song.id)
        }
        TouchLog.log("lyrics old copies: \(cleared.count) files set aside, \(cleared.songs.count) songs look lyrics up again")
        FileDefaults.shared.set(true, forKey: oldCopiesKey)
        availability.resolved()
    }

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

    static func manualSearch(title: String, artist: String, duration: TimeInterval?) async throws -> [Lyrics] {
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
        let results = try await moduleSheets(synthetic, mode: "manual")
        return groupCandidates(results)
    }

    private nonisolated static let offsetPrefix = "AMRLyricOffset."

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

    private static func sidecar(for audio: URL, id: String) -> Lyrics? {
        LyricFileRead.sidecar(beside: audio, saved: loadAutoSavedLyrics(forID: id))
    }

    private static func embeddedLyrics(_ track: MediaItem) async -> Lyrics? {
        guard case .localFile(let url) = track.source else { return nil }
        return await embeddedLyrics(at: url).sheet
    }

    private nonisolated static func embeddedLyrics(at url: URL) async -> TagLyrics {
        let asset = AVURLAsset(url: url)
        // No `.vorbisComment`: AVMetadataFormat has no such member (and
        // AVFoundation can't read FLAC tags anyway) — it never compiled.
        let formats: [AVMetadataFormat] = [.id3Metadata, .iTunesMetadata,
                                            .quickTimeMetadata]
        var complete = true
        for format in formats {
            let items: [AVMetadataItem]
            do { items = try await asset.loadMetadata(for: format) } catch { complete = false; continue }
            for item in items {
                let id = item.identifier?.rawValue.lowercased() ?? ""
                guard id.contains("lyric") || id.contains("uslt") || id == "lyrics" else { continue }
                let value: String?
                do { value = try await item.load(.stringValue) } catch { complete = false; continue }
                guard let text = value,
                      !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
                if text.contains("[") {
                    let parsed = parseLRC(text)
                    if !parsed.lines.isEmpty {
                        var hit = parsed
                        hit.source = "Embedded"
                        return .found(hit)
                    }
                }
                let plain = text.split(separator: "\n", omittingEmptySubsequences: false)
                    .map { LyricLine(time: nil, text: String($0)) }
                if !plain.isEmpty {
                    return .found(Lyrics(lines: plain, source: "Embedded"))
                }
            }
        }
        return complete ? .nothing : .unread
    }

    static nonisolated func stripVersionTag(_ raw: String) -> String {
        var out = raw
        out = out.replacingOccurrences(of: #"[\(\[{]\s*v\s*\d+\s*[\)\]}]"#,
                                       with: "", options: [.regularExpression, .caseInsensitive])
        out = out.replacingOccurrences(of: #"\s+v\s*\d+\s*$"#,
                                       with: "", options: [.regularExpression, .caseInsensitive])
        return out.trimmingCharacters(in: .whitespacesAndNewlines)
    }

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

    static nonisolated func sanitizeTrackQuery(_ raw: String) -> String {
        let clean = stripEmoji(stripVersionTag(raw))
        return clean.replacingOccurrences(of: #"\s+"#, with: " ",
                                          options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func moduleSheets(_ track: MediaItem, mode: String) async throws -> [Lyrics] {
        let query: [String: Any] = [
            "title": track.title, "artist": track.artistName,
            "album": track.albumTitle ?? NSNull(), "duration": track.duration ?? NSNull(),
            "isrc": track.isrc ?? NSNull(), "youtubeId": youtubeVideoID(track) ?? NSNull(),
            "mode": mode,
        ]
        return try await ModuleRegistry.shared.lyricsSheets(query).compactMap(sheet)
    }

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
        lyrics.offered = raw["offered"] as? Bool
        return lyrics
    }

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

    private static nonisolated func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
    }

    static nonisolated func parseLRC(_ text: String) -> Lyrics {
        var lines: [LyricLine] = []
        let timeTag = #/\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]/#
        for raw in text.split(separator: "\n", omittingEmptySubsequences: false) {
            var remaining = Substring(raw).drop(while: \.isWhitespace)
            var times: [TimeInterval] = []
            while let match = remaining.prefixMatch(of: timeTag) {
                let minutes = Double(match.1) ?? 0
                let seconds = Double(match.2) ?? 0
                let fraction = Double(match.3 ?? "") ?? 0
                let fractionSeconds = fraction / pow(10, Double(match.3?.count ?? 0))
                times.append(minutes * 60 + seconds + fractionSeconds)
                remaining = remaining[match.range.upperBound...].drop(while: \.isWhitespace)
            }
            let content = remaining.replacing(timeTag, with: "").trimmingCharacters(in: .whitespaces)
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

    @MainActor
    enum GeniusMeanings {
        struct Referent: Codable, Sendable, Equatable {
            let fragment: String
            let meaning: String
        }

        private static let store = Store<String, [Referent]>(StorePolicy(
            name: "GeniusMeanings",
            version: 1,
            memoryLimit: 60,
            isFresh: { referents, age in !referents.isEmpty || age < 30 * 60 },
            shouldSave: { !$0.isEmpty }
        ))

        static func annotated(_ lyrics: Lyrics, for track: MediaItem) async -> Lyrics? {
            let referents = await self.referents(for: track)
            guard !referents.isEmpty else { return nil }
            return apply(referents, to: lyrics)
        }

        private static func referents(for track: MediaItem) async -> [Referent] {
            let start = CFAbsoluteTimeGetCurrent()
            if case .fresh(let hit) = store.cached(track.id) {
                logSource(track, "memory", start)
                return hit
            }
            var source = store.isLoading(track.id) ? "network" : "disk"
            let resolved = (try? await store.value(track.id) { _ in
                source = "network"
                return await resolveReferents(for: track)
            }) ?? []
            logSource(track, source, start)
            return resolved
        }

        private static func logSource(_ track: MediaItem, _ source: String, _ start: CFAbsoluteTime) {
            TouchLog.log("meanings \(track.id) from \(source) \(Int((CFAbsoluteTimeGetCurrent() - start) * 1000))ms")
        }

        private static func resolveReferents(for track: MediaItem) async -> [Referent] {
            await ModuleRegistry.shared.meanings(["title": track.title, "artist": track.artistName])
                .compactMap { raw in
                    guard let fragment = (raw["fragment"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
                          let meaning = (raw["meaning"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
                          !fragment.isEmpty, !meaning.isEmpty else { return nil }
                    return Referent(fragment: fragment, meaning: meaning)
                }
        }

        private nonisolated static let maxWindow = 4

        private nonisolated static let overlapThreshold = 0.7

        nonisolated static func apply(_ referents: [Referent], to lyrics: Lyrics) -> Lyrics {
            var lines = lyrics.lines
            guard !referents.isEmpty, !lines.isEmpty else { return lyrics }
            let normalizedLines = lines.map { line -> String in
                let strict = normalized(line.text)
                return strict.isEmpty
                    ? normalized(line.text, keepingStageDirections: true)
                    : strict
            }
            var claims: [Int: (score: Double, meaning: String)] = [:]
            func claim(_ index: Int, score: Double, _ meaning: String) {
                if let existing = claims[index], existing.score >= score { return }
                claims[index] = (score, meaning)
            }
            for referent in referents {
                let fragment = normalized(referent.fragment)
                guard fragment.count > 1 else { continue }
                let fragmentTokens = Set(tokens(fragment))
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
            var out = lyrics
            out.lines = lines
            return out
        }

        nonisolated private static func matchScore(_ lineText: String,
                                                   fragment: String,
                                                   fragmentTokens: Set<String>) -> Double? {
            let paddedLine = " " + lineText + " "
            let paddedFragment = " " + fragment + " "
            if paddedLine.contains(paddedFragment) { return 1 }
            if paddedFragment.contains(paddedLine), lineText.contains(" ") { return 1 }
            guard fragmentTokens.count > 1 else { return nil }
            let lineTokens = Set(tokens(lineText))
            guard !lineTokens.isEmpty else { return nil }
            let union = lineTokens.union(fragmentTokens).count
            let overlap = Double(lineTokens.intersection(fragmentTokens).count) / Double(union)
            return overlap >= overlapThreshold ? overlap : nil
        }

        nonisolated private static func normalized(_ text: String,
                                                   keepingStageDirections: Bool = false) -> String {
            var folded = text
            if !keepingStageDirections {
                for _ in 0..<2 {
                    folded = folded.replacingOccurrences(
                        of: #"\[[^\[\]]*\]"#, with: " ", options: .regularExpression)
                    folded = folded.replacingOccurrences(
                        of: #"\([^()]*\)"#, with: " ", options: .regularExpression)
                }
            }
            folded = folded.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            folded = String(folded.map { $0.isLetter || $0.isNumber || $0.isWhitespace ? $0 : " " })
            return folded.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        }

        private nonisolated static func tokens(_ normalizedText: String) -> [String] {
            normalizedText.split(separator: " ").map(String.init)
        }
    }
}
