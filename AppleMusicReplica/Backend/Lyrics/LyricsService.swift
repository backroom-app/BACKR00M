import AVFoundation
import Foundation

struct LyricIndexEntry: Sendable {
    let track: MediaItem
    let lines: [String]
}

@MainActor
enum LyricsService {

    private static let sheets = Store<String, Lyrics?>(StorePolicy(
        name: "Lyrics",
        version: 1,
        memoryLimit: 300,
        isFresh: { sheet, age in sheet != nil || age < 30 * 60 },
        shouldSave: { sheet in !(sheet?.lines.isEmpty ?? true) }
    ))

    private static func syncedKey(_ id: String) -> String { "synced|" + id }

    @MainActor
    final class Availability: ObservableObject {
        @Published private(set) var revision = 0
        fileprivate func resolved() { revision &+= 1 }
    }
    static let availability = Availability()

    static func cachedLyrics(for track: MediaItem) -> StoreLookup<Lyrics?> {
        if let pinned = lyricOverride(for: track) { return .fresh(pinned) }
        return sheets.cached(track.id)
    }

    static func lyrics(for track: MediaItem, onUpdate: (@MainActor (Lyrics?) -> Void)? = nil) async -> Lyrics? {
        if let pinned = lyricOverride(for: track) {
            if sheets.cached(track.id).value != .some(pinned) { sheets.put(pinned, for: track.id) }
            return pinned
        }
        return await stored(track.id, label: track.title, onUpdate: onUpdate) {
            let resolved = await resolve(track)
            if let resolved { autoSaveLyrics(resolved, for: track) }
            availability.resolved()
            return resolved
        }
    }

    static func syncedLyrics(for track: MediaItem, first: Lyrics?) async -> Lyrics? {
        guard let first else { return nil }
        if first.isSynced { return first }
        return await stored(syncedKey(track.id), label: track.title + " synced", onUpdate: nil) {
            await candidates(for: track).first(where: { $0.isSynced })
        }
    }

    private static func stored(_ key: String,
                               label: String,
                               onUpdate: (@MainActor (Lyrics?) -> Void)?,
                               fetch: @escaping @MainActor () async -> Lyrics?) async -> Lyrics? {
        let start = CFAbsoluteTimeGetCurrent()
        if case .fresh(let hit) = sheets.cached(key) {
            logSource(label, "memory", start)
            Activity.note(.lyrics, "", .text(label), detail: "From memory")
            return hit
        }
        var source = sheets.isLoading(key) ? "network" : "disk"
        let sheet = try? await sheets.value(key, subject: label, onUpdate: onUpdate) { _ in
            source = "network"
            return await fetch()
        }
        logSource(label, source, start)
        return sheet ?? nil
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

    private static func resolve(_ track: MediaItem) async -> Lyrics? {
        if case .localFile(let url) = track.source, let sidecar = sidecar(for: url) {
            var hit = sidecar
            hit.source = "File"
            return hit
        }
        if case .localFile = track.source, let embedded = await embeddedLyrics(track) {
            return embedded
        }
        if let saved = loadAutoSavedLyrics(for: track) {
            return saved
        }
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
        await MediaLibrary.shared.ready()
        for track in MediaLibrary.shared.albums.flatMap(\.tracks) {
            if Task.isCancelled { return index }
            guard let sheet = await savedLyrics(for: track) else { continue }
            index.append(LyricIndexEntry(track: track, lines: sheet.lines.map(\.text)))
        }
        return index
    }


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
            autoSaveLyrics(sheet, for: track, forceSidecarOverwrite: true)
            sheets.put(sheet, for: track.id)
        } else {
            overrides.update(default: [:]) { $0[track.id] = nil }
            sheets.invalidate(track.id)
        }
        availability.resolved()
    }


    private static let lyricFiles = SavedFolder<Lyrics>(
        directory: DatabaseStore.folder.appendingPathComponent("Lyrics", isDirectory: true))

    private static func lyricFileName(for id: String) -> String { "\(safeFileStem(for: id)).json" }

    private static func safeFileStem(for id: String) -> String {
        var hash: UInt64 = 1469598103934665603
        for b in id.utf8 {
            hash ^= UInt64(b)
            hash &*= 1099511628211
        }
        return String(format: "lyrics_%016llx", hash)
    }

    static func autoSaveLyrics(_ sheet: Lyrics, for track: MediaItem, forceSidecarOverwrite: Bool = false) {
        guard !sheet.lines.isEmpty else { return }
        lyricFiles.save(sheet, as: lyricFileName(for: track.id))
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
        guard let decoded = lyricFiles.value(lyricFileName(for: id)), !decoded.lines.isEmpty else {
            return nil
        }
        return decoded
    }

    static func carryLyrics(fromItemID sourceID: String, toLocalAudio audioURL: URL) {
        guard let sheet = loadAutoSavedLyrics(forID: sourceID) else { return }
        let localID = DatabaseStore.localID(audioURL)
        lyricFiles.save(sheet, as: lyricFileName(for: localID))
        let lrcURL = audioURL.deletingPathExtension().appendingPathExtension("lrc")
        if !FileManager.default.fileExists(atPath: lrcURL.path) {
            try? exportLRC(sheet).write(to: lrcURL, atomically: true, encoding: .utf8)
        }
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

    static nonisolated func versionGroupKey(title: String, artist: String) -> String {
        func fold(_ s: String) -> String {
            sanitizeTrackQuery(s)
                .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
                .lowercased()
                .filter { $0.isLetter || $0.isNumber }
        }
        return fold(title) + "|" + fold(artist)
    }

    static nonisolated func versionNumber(of title: String) -> Int {
        let pattern = #"v\s*(\d+)"#
        guard let range = title.range(of: pattern, options: [.regularExpression, .caseInsensitive]) else {
            return 0
        }
        let digits = title[range].filter(\.isNumber)
        return Int(digits) ?? 0
    }


    static func hasOfflineLyrics(for track: MediaItem) -> Bool {
        if case .localFile(let url) = track.source,
           FileManager.default.fileExists(
               atPath: url.deletingPathExtension().appendingPathExtension("lrc").path) {
            return true
        }
        return lyricFiles.exists(lyricFileName(for: track.id))
    }

    static func prefetchMissingLibraryLyrics(_ tracks: [MediaItem], limit: Int = 120) {
        let missing = tracks.filter {
            sheets.cached($0.id).value == nil && !hasOfflineLyrics(for: $0)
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


    private static func moduleSheets(_ track: MediaItem, mode: String) async -> [Lyrics] {
        let query: [String: Any] = [
            "title": track.title, "artist": track.artistName,
            "album": track.albumTitle ?? NSNull(), "duration": track.duration ?? NSNull(),
            "isrc": track.isrc ?? NSNull(), "youtubeId": youtubeVideoID(track) ?? NSNull(),
            "mode": mode,
        ]
        return await ModuleRegistry.shared.lyricsSheets(query).compactMap(sheet)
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

    private static let titleVariantWords: Set<String> = [
        "remix", "feat", "featuring", "with", "live", "version", "edit",
        "explicit", "clean", "radio", "demo", "acoustic", "instrumental",
        "bonus", "deluxe", "extended", "pt", "part", "mix", "bootleg",
        "cover", "karaoke", "sped", "slowed", "reverb", "interlude",
    ]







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
            isFresh: { _, _ in true },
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
            var out = Lyrics(lines: lines)
            out.source = lyrics.source
            out.altSources = lyrics.altSources
            return out
        }

        nonisolated private static func matchScore(_ lineText: String,
                                                   fragment: String,
                                                   fragmentTokens: Set<String>) -> Double? {
            if lineText.contains(fragment) || fragment.contains(lineText) { return 1 }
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
