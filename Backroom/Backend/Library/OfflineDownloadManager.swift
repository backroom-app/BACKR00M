import TrackerKit
import Combine
import Foundation

struct BatchStatusLines: Equatable, Sendable {
    private var order: [UUID] = []
    private var text: [UUID: String] = [:]

    mutating func set(_ line: String?, for batch: UUID) {
        order.removeAll { $0 == batch }
        text[batch] = line
        if line != nil { order.append(batch) }
    }

    var shown: String? { order.last.flatMap { text[$0] } }
}

enum DownloadDestination {
    case library
    case favorites
}

@MainActor
final class OfflineDownloadManager: ObservableObject {
    static let shared = OfflineDownloadManager()

    struct JobProgress: Equatable, Sendable {
        var progress: Double
        var isCompleted: Bool
        var localURL: URL?
        var error: String?
        var failure: DownloadFailure?
    }

    @Published private(set) var jobs: [String: JobProgress] = [:]
    @Published private(set) var activeBatchStatus: String?
    private var batchStatus = BatchStatusLines() {
        didSet { activeBatchStatus = batchStatus.shown }
    }

    private let jobsLock = Locked(())
    private nonisolated static let remapLock = Locked(())

    private nonisolated static let remapKey = "amr.offlineRemap.v1"

    nonisolated static func loadRemap() -> [String: String] {
        remapCache.withLock { remapCache in
            if let remapCache { return remapCache }
            let built = buildRemap()
            remapCache = built
            return built
        }
    }

    private nonisolated static let remapCache = Locked<[String: String]?>(nil)

    private nonisolated static func storeRemap(_ value: [String: String]) {
        FileDefaults.shared.set(value, forKey: remapKey)
        remapCache.set(value)
        videoIDsCache.set(nil)
    }

    private nonisolated static let videoIDsCache = Locked<Set<String>?>(nil)

    nonisolated static func downloadedMusicVideoIDs() -> Set<String> {
        videoIDsCache.withLock { slot in
            if let hit = slot { return hit }
            let rows = retiredRows()
            let built = DownloadedVideos.localIDs(remap: loadRemap(), isVideo: { rows[$0]?.isMusicVideo == true }) {
                DatabaseStore.localID(URL(fileURLWithPath: $0))
            }
            slot = built
            return built
        }
    }

    private nonisolated static func buildRemap() -> [String: String] {
        rebased(FileDefaults.shared.dictionary(forKey: remapKey) as? [String: String] ?? [:], documents: DatabaseStore.folder.path)
    }

    nonisolated static func rebased(_ raw: [String: String], documents docs: String) -> [String: String] {
        guard let app = docs.range(of: "/Application/") else { return raw.mapValues(DatabaseStore.canonicalLocalPath) }
        let current = docs[app.upperBound...].prefix { $0 != "/" }
        return raw.mapValues { path in
            guard !path.contains("/Application/\(current)/"),
                  path.contains("/Containers/Data/Application/"),
                  let r = path.range(of: "/Documents/") else { return DatabaseStore.canonicalLocalPath(path) }
            return DatabaseStore.canonicalLocalPath(docs + "/" + path[r.upperBound...])
        }
    }

    private init() {
        LibraryMirrors.watch(self)
    }

    nonisolated static func recordRemap(remoteID: String, localURL: URL) {
        guard !remoteID.isEmpty else { return }
        remapLock.withLock { _ in
            var map = loadRemap()
            map[remoteID] = DatabaseStore.canonicalLocalPath(localURL.path)
            storeRemap(map)
        }
    }

    private nonisolated static let fallbackKey = "amr.offlineFallbackMatch.v2"

    nonisolated static func recordFallbackMatch(remoteID: String, localURL: URL) {
        guard !remoteID.isEmpty else { return }
        remapLock.withLock { _ in
            var map = FileDefaults.shared.dictionary(forKey: fallbackKey) as? [String: String] ?? [:]
            map[remoteID] = localURL.path
            FileDefaults.shared.set(map, forKey: fallbackKey)
        }
    }

    nonisolated static func fallbackMatchURL(forRemoteID remoteID: String) -> URL? {
        guard !remoteID.isEmpty else { return nil }
        let map = FileDefaults.shared.dictionary(forKey: fallbackKey) as? [String: String] ?? [:]
        guard let path = map[remoteID], !path.isEmpty,
              FileManager.default.fileExists(atPath: path) else { return nil }
        return URL(fileURLWithPath: path)
    }

    nonisolated static func localURL(forRemoteID remoteID: String) -> URL? {
        guard !remoteID.isEmpty else { return nil }
        let map: [String: String]? = loadRemap()
        guard let path = map?[remoteID], !path.isEmpty,
              FileManager.default.fileExists(atPath: path) else { return nil }
        return URL(fileURLWithPath: path)
    }

    nonisolated static func libraryURL(forRemoteID remoteID: String) -> URL? {
        guard let url = localURL(forRemoteID: remoteID),
              !url.path.hasPrefix(DatabaseStore.canonicalLocalPath(DatabaseStore.favoritesFolder.path) + "/") else { return nil }
        return url
    }

    nonisolated static func forgetDownload(remoteID: String) {
        guard !remoteID.isEmpty else { return }
        remapLock.withLock { _ in
            var map = loadRemap()
            guard map.removeValue(forKey: remoteID) != nil else { return }
            storeRemap(map)
        }
        forgetJobs([remoteID])
    }

    nonisolated static func forgetDownload(localPath: String) {
        guard !localPath.isEmpty else { return }
        let forgotten = remapLock.withLock { _ -> Set<String> in
            let map = loadRemap()
            let wanted = DatabaseStore.canonicalLocalPath(localPath)
            let kept = map.filter { $0.value != wanted }
            guard kept.count != map.count else { return [] }
            storeRemap(kept)
            return Set(map.keys).subtracting(kept.keys)
        }
        forgetJobs(forgotten)
    }

    nonisolated static func forgetJobs(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }
        if Thread.isMainThread {
            MainActor.assumeIsolated { shared.dropJobs(ids) }
        } else {
            Work.onMain { shared.dropJobs(ids) }
        }
    }

    private func dropJobs(_ ids: Set<String>) {
        jobsLock.withLock { _ in
            for id in ids { jobs.removeValue(forKey: id) }
        }
    }

    nonisolated static func remoteIDs(forLocalPath path: String) -> [String] {
        guard !path.isEmpty else { return [] }
        let wanted = DatabaseStore.canonicalLocalPath(path)
        return loadRemap().filter { $0.value == wanted }.map(\.key)
    }

    nonisolated static func isDownloadedCopy(localPath: String) -> Bool {
        guard !localPath.isEmpty else { return false }
        return loadRemap().values.contains(DatabaseStore.canonicalLocalPath(localPath))
    }

    private nonisolated static let retiredRowsKey = "amr.retiredStreamRows.v1"

    private nonisolated static let retiredRowsFile = SavedFile<[String: MediaItem]>("Retired Stream Rows.json", format: .json)

    nonisolated static func retiredRows(file: SavedFile<[String: MediaItem]> = retiredRowsFile,
                                        defaults: FileDefaults = .shared) -> [String: MediaItem] {
        if let saved = file.value { return saved }
        guard let old = defaults.dictionary(forKey: retiredRowsKey) as? [String: Data] else {
            #if DEBUG
            SavedMoveLog.log(retiredRowsKey, "Retired Stream Rows.json", ok: false)
            #endif
            return [:]
        }
        let rows = old.compactMapValues { try? JSONDecoder().decode(MediaItem.self, from: $0) }
        #if DEBUG
        SavedMoveLog.log(retiredRowsKey, "Retired Stream Rows.json", ok: true)
        #endif
        file.save(rows)
        defaults.removeObject(forKey: retiredRowsKey)
        return rows
    }

    nonisolated static func stashRetiredStreamRow(_ item: MediaItem) {
        remapLock.withLock { _ in
            var map = retiredRows()
            map[item.id] = item
            retiredRowsFile.save(map)
            videoIDsCache.set(nil)
        }
    }

    private static func favoritesFollow(_ item: MediaItem, to file: URL) {
        var ids = [item.id]
        if case .catalogTrack(_, let trackID, _) = item.source, trackID != item.id { ids.append(trackID) }
        LibraryState.shared.apply(.streamDownloaded(streamIDs: ids, as: FavoriteMove.copy(of: item, at: file)), reported: false)
    }

    private static func retire(_ item: MediaItem, writes: DownloadBatchWrites) {
        stashRetiredStreamRow(item)
        writes.retiredIDs.insert(item.id)
    }

    nonisolated static func takeRetiredStreamRows(matching ids: [String]) -> [MediaItem] {
        guard !ids.isEmpty else { return [] }
        return remapLock.withLock { _ in
            let map = retiredRows()
            var matched: [String: MediaItem] = [:]
            for (key, item) in map {
                var trackID: String?
                if case .catalogTrack(_, let id, _) = item.source { trackID = id }
                if ids.contains(key) || trackID.map({ ids.contains($0) }) == true {
                    matched[key] = item
                }
            }
            guard !matched.isEmpty else { return [] }
            var kept = map
            for key in matched.keys { kept.removeValue(forKey: key) }
            retiredRowsFile.save(kept)
            return Array(matched.values)
        }
    }

    private static var twinMisses: (version: Int, songs: Set<LibraryTwin.Song>) = (-1, [])

    @MainActor
    static func localFallback(for item: MediaItem) async -> URL? {
        await MediaLibrary.shared.ready()
        let albums = MediaLibrary.shared.albums
        let version = MediaLibrary.shared.albumsVersion
        let wanted = twinSong(item)
        if twinMisses.version == version, twinMisses.songs.contains(wanted) { return nil }
        let found = await Work.background(.userInitiated) {
            localMatch(for: item, in: albums)
        }
        if found == nil, MediaLibrary.shared.albumsVersion == version {
            if twinMisses.version != version { twinMisses = (version, []) }
            twinMisses.songs.insert(wanted)
        }
        return found
    }

    nonisolated static func localMatch(for item: MediaItem, in albums: [LocalAlbum]) -> URL? {
        let songs = albums.flatMap(\.tracks).filter { $0.source.isLocalFile }
        let found = LibraryTwin.sameSong(twinSong(item), in: songs.map(twinSong), title: sanitizedDownloadTitle,
                                         version: versionNumber, editionKey: AlbumEditionKey.key)
        return found.first.flatMap { songs[$0].localFileURL }
    }

    nonisolated static func twinSong(_ item: MediaItem) -> LibraryTwin.Song {
        LibraryTwin.Song(title: item.title, artists: [item.artistName, item.albumArtistName].compactMap { $0 },
                         album: item.albumTitle, fileName: item.localFileURL?.lastPathComponent)
    }

    private static nonisolated(unsafe) let bracketVersionMarker = try? NSRegularExpression(pattern: "(?i)\\s*[\\(\\[]\\s*v\\s*\\d+\\s*[\\)\\]]", options: [])
    private static nonisolated(unsafe) let bareVersionMarker = try? NSRegularExpression(pattern: "(?i)(?:^|[\\s_-])+v\\d+(?:$|[\\s_-])+", options: [])
    private static nonisolated(unsafe) let whitespaceRun = try? NSRegularExpression(pattern: "\\s{2,}", options: [])
    private nonisolated static let minDistinctiveTokenLength = 5
    private static nonisolated(unsafe) let parentheticalRun = try? NSRegularExpression(pattern: "\\([^)]*\\)", options: [])
    private static nonisolated(unsafe) let singleTokenBracket = try? NSRegularExpression(pattern: "\\[[^\\s\\]]+\\]", options: [])
    private static nonisolated(unsafe) let versionNumberRegex = try? NSRegularExpression(pattern: "(?i)\\bv\\s*(\\d+)(?:\\s*[-–]\\s*[vV]?\\s*(\\d+))?", options: [])

    nonisolated static func sanitizedDownloadTitle(_ raw: String) -> String {
        var s = raw
        s = bracketVersionMarker?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: "") ?? s
        s = bareVersionMarker?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ") ?? s
        let filtered = s.unicodeScalars.filter { sc in
            if (0x1F300...0x1FAFF).contains(sc.value) { return false }
            if (0x2600...0x27BF).contains(sc.value) { return false }
            if (0x2B00...0x2BFF).contains(sc.value) { return false }
            if (0xFE00...0xFE0F).contains(sc.value) { return false }
            if sc.value == 0x200D || sc.value == 0x20E3 { return false }
            // ASCII is never an emoji on its own: 0-9, # and * are Emoji=Yes only
            // as keycap bases (their FE0F/20E3 tails are dropped above), and
            // stripping them erased every number from downloaded titles.
            if sc.isASCII { return true }
            return !sc.properties.isEmoji
        }
        s = String(String.UnicodeScalarView(filtered))
        s = whitespaceRun?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ") ?? s
        s = s.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-_—–·|"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? raw.trimmingCharacters(in: .whitespacesAndNewlines) : s
    }

    nonisolated static func versionBaseKey(_ title: String) -> String {
        sanitizedDownloadTitle(title).lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    nonisolated static func versionNumber(_ title: String) -> Int {
        let rx = versionNumberRegex
        if let m = rx?.firstMatch(in: title, options: [], range: NSRange(title.startIndex..., in: title)),
           m.numberOfRanges > 1,
           let r = Range(m.range(at: 1), in: title) {
            var best = Int(title[r]) ?? 0
            if m.numberOfRanges > 2, let r2 = Range(m.range(at: 2), in: title) {
                best = max(best, Int(title[r2]) ?? 0)
            }
            return best
        }
        return 0
    }

    static func filterLatestVersions(_ items: [MediaItem]) -> [MediaItem] {
        guard ModSettings.shared.downloadLatestVersion else { return items }
        return latestTrackerVersions(items)
    }

    static func latestTrackerVersions(_ items: [MediaItem]) -> [MediaItem] {
        let takes = items.filter(\.isTrackerStream)
        guard !takes.isEmpty else { return items }
        let winners = Set(winningTakes(takes).map { $0.id })
        return items.filter { !$0.isTrackerStream || winners.contains($0.id) }
    }

    static func winningTakes(_ items: [MediaItem]) -> [MediaItem] {
        let kept = items.filter { !isTrashTake($0.title) }
        guard !kept.isEmpty else { return [] }
        var order: [String] = []
        var members: [String: [Int]] = [:]
        for (idx, it) in kept.enumerated() {
            let key = versionBaseKey(it.title)
            if members[key] == nil { order.append(key) }
            members[key, default: []].append(idx)
        }
        var groupKeys: [[String]] = []
        var groupTokens: [Set<String>] = []
        var groupPrefix: [String] = []
        for key in order {
            let idxs = members[key] ?? []
            var toks = Set<String>()
            for i in idxs { toks.formUnion(titleTokens(kept[i].title)) }
            var prefix = ""
            for i in idxs {
                let p = titleArtistPrefix(kept[i].title)
                if !p.isEmpty { prefix = p; break }
            }
            var placed = false
            if !toks.isEmpty {
                for g in groupKeys.indices {
                    guard prefix.isEmpty || groupPrefix[g].isEmpty || groupPrefix[g] == prefix else { continue }
                    if toks == groupTokens[g] || toks.isSubset(of: groupTokens[g]) || groupTokens[g].isSubset(of: toks) {
                        let small = toks.count <= groupTokens[g].count ? toks : groupTokens[g]
                        if small.count > 1 || (small.count == 1 && (small.first?.count ?? 0) >= minDistinctiveTokenLength) {
                            groupKeys[g].append(key)
                            groupTokens[g].formUnion(toks)
                            if groupPrefix[g].isEmpty { groupPrefix[g] = prefix }
                            placed = true
                            break
                        }
                    }
                }
            }
            if !placed {
                groupKeys.append([key])
                groupTokens.append(toks)
                groupPrefix.append(prefix)
            }
        }
        var out: [(idx: Int, item: MediaItem)] = []
        for keys in groupKeys {
            var takes: [(item: MediaItem, ver: Int, marked: Bool, idx: Int)] = []
            for key in keys {
                for i in members[key] ?? [] {
                    let it = kept[i]
                    takes.append((it, versionNumber(it.title), hasPreferredMarker(it.title), i))
                }
            }
            takes.sort {
                if $0.marked != $1.marked { return $0.marked }
                if $0.ver != $1.ver { return $0.ver > $1.ver }
                return $0.idx < $1.idx
            }
            if let win = takes.first(where: { !isSnippetTake($0.item) }) ?? takes.first {
                out.append((win.idx, win.item))
            }
        }
        return out.sorted { $0.idx < $1.idx }.map { $0.item }
    }

    nonisolated static func isSnippetTake(_ item: MediaItem) -> Bool {
        guard let d = item.duration else { return false }
        return d < 60
    }

    nonisolated static func hasPreferredMarker(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x2B50 || $0.value == 0x2605 || $0.value == 0x1F3C6
                || $0.value == 0x2728 || $0.value == 0x1F3C5 || $0.value == 0x1F947
        }
    }

    nonisolated static func isTrashTake(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x1F5D1 || $0.value == 0x1F916
        }
    }

    nonisolated private static let matcherStopWords: Set<String> = [
        "the", "a", "an", "of", "in", "on", "and",
        "feat", "ft", "x", "og", "v", "vs"
    ]

    nonisolated static func titleTokens(_ title: String) -> Set<String> {
        var key = versionBaseKey(title)
        if let rx = parentheticalRun {
            key = rx.stringByReplacingMatches(in: key, options: [], range: NSRange(key.startIndex..., in: key), withTemplate: " ")
        }
        if let rx = singleTokenBracket {
            key = rx.stringByReplacingMatches(in: key, options: [], range: NSRange(key.startIndex..., in: key), withTemplate: " ")
        }
        var out = Set<String>()
        for rawWord in key.split(separator: " ") {
            let letters = rawWord.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }
            var word = String(String.UnicodeScalarView(letters))
            guard !word.isEmpty, !matcherStopWords.contains(word) else { continue }
            if word.count > 3, word.hasSuffix("s"), !word.hasSuffix("ss") {
                word.removeLast()
            }
            out.insert(word)
        }
        return out
    }

    nonisolated static func titleArtistPrefix(_ title: String) -> String {
        let key = versionBaseKey(title)
        guard let range = key.range(of: " - ") else { return "" }
        return String(key[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
    }

    func state(for id: String) -> JobProgress? {
        return jobsLock.withLock { _ in
            return jobs[id]
        }
    }

    private nonisolated static let reservedFiles = Locked<Set<String>>([])

    nonisolated static func reserveDownloadFile(_ url: URL) -> URL {
        reservedFiles.withLock { reserved in
            let free = FileManager.default.unusedURL(for: url) { reserved.contains($0.standardizedFileURL.path) }
            reserved.insert(free.standardizedFileURL.path)
            return free
        }
    }

    nonisolated static func releaseDownloadFile(_ url: URL) {
        _ = reservedFiles.withLock { $0.remove(url.standardizedFileURL.path) }
    }

    private func setJob(id: String, _ job: JobProgress) {
        jobsLock.withLock { _ in jobs[id] = job }
    }

    private var running: [String: Task<URL?, Never>] = [:]

    @discardableResult
    func download(_ item: MediaItem, to destination: DownloadDestination = .library, resolvedStreamURL: URL? = nil, refreshAfter: Bool = true, writes: DownloadBatchWrites? = nil) async -> URL? {
        guard !DownloadPlan.starting([item.id], running: Set(running.keys)).isEmpty else {
            return await running[item.id]?.value
        }
        let started = Task { await self.transfer(item, to: destination, resolvedStreamURL: resolvedStreamURL, refreshAfter: refreshAfter, writes: writes) }
        running[item.id] = started
        defer { if running[item.id] == started { running[item.id] = nil } }
        return await withTaskCancellationHandler {
            await started.value
        } onCancel: { started.cancel() }
    }

    private func transfer(_ item: MediaItem, to destination: DownloadDestination, resolvedStreamURL: URL?, refreshAfter: Bool, writes: DownloadBatchWrites?) async -> URL? {
        if case .localFile(let existing) = item.source,
           FileManager.default.fileExists(atPath: existing.path) {
            setJob(id: item.id, JobProgress(progress: 1.0, isCompleted: true, localURL: existing))
            return existing
        }

        let anyCopy = Self.localURL(forRemoteID: item.id)
        if let done = destination == .favorites ? anyCopy : Self.libraryURL(forRemoteID: item.id) {
            setJob(id: item.id, JobProgress(progress: 1.0, isCompleted: true, localURL: done))
            if item.source.isStream, let writes { Self.retire(item, writes: writes) }
            if destination == .library, item.source.isStream { Self.favoritesFollow(item, to: done) }
            return done
        }
        let replacedFavoriteCopy = destination == .library ? anyCopy : nil
        if let refusal = DownloadPlan.refusal(item) {
            if writes == nil { Toast.show(refusal) }
            return nil
        }

        if writes == nil { Self.userAskedFor(ids: [item.id]) }
        guard !Self.isRemovedFromLibrary(item.id) else {
            clearJobs([item.id])
            return nil
        }
        if writes == nil, destination == .library, item.source.isStream {
            DatabaseStore.addToLibrary([item])
        }
        setJob(id: item.id, JobProgress(progress: 0.02, isCompleted: false))
        do {
            let preloaded = PreloadStore.fileURL(for: item.id)
            let streamURL: URL
            if let preloaded {
                streamURL = preloaded
            } else if let resolvedStreamURL {
                streamURL = resolvedStreamURL
            } else {
                let found = try await MusicBackend.shared.player.resolveStreamURL(for: item)
                let home = (destination == .favorites ? DatabaseStore.favoritesFolder : DatabaseStore.folder)
                    .appendingPathComponent(Self.artistFolderName(item.displayAlbumArtist), isDirectory: true)
                    .appendingPathComponent(Self.sanitizePathComponent(MediaItem.coalesce(item.albumTitle) ?? "Singles"),
                                            isDirectory: true)
                let same = found.isFileURL ? await SameRecording.known(item.id, DatabaseStore.localID(found)) : nil
                streamURL = DownloadReuse.allowed(source: found, into: home, soundSame: same)
                    ? found
                    : try await MusicBackend.shared.player.resolveStreamURL(for: item, fromWeb: true)
            }

            // googlevideo answers 403 to a plain GET and only serves closed byte
            // ranges (StreamAssetLoader documents it); its audio is AAC in MP4.
            let gated = preloaded == nil && StreamAssetLoader.localURL(for: streamURL) != nil
            let ext = preloaded?.pathExtension
                ?? (gated ? "m4a" : TrackDownloader.fileExtension(for: streamURL))
            let cleanTitle = Self.sanitizedDownloadTitle(item.title.isEmpty ? "Track" : item.title)
            let artistFolder = Self.artistFolderName(item.displayAlbumArtist)
            let albumFolder = Self.sanitizePathComponent(
                MediaItem.coalesce(item.albumTitle) ?? "Singles"
            )
            let fileStem = Self.sanitizePathComponent(cleanTitle)
            let prefix: String
            if let n = item.trackNumber, n > 0 {
                prefix = String(format: "%02d - ", n)
            } else {
                prefix = ""
            }
            let destDir = (destination == .favorites ? DatabaseStore.favoritesFolder : DatabaseStore.folder)
                .appendingPathComponent(artistFolder, isDirectory: true)
                .appendingPathComponent(albumFolder, isDirectory: true)
            let destURL = Self.reserveDownloadFile(destDir.appendingPathComponent("\(prefix)\(fileStem).\(ext)"))
            defer { Self.releaseDownloadFile(destURL) }

            let itemID = item.id
            let onProgress: @Sendable (Double) -> Void = { fraction in
                Work.onMain {
                    OfflineDownloadManager.shared.updateProgress(id: itemID, fraction: fraction)
                }
            }
            let transfer = Task<URL, Error> {
                if let preloaded {
                    try FileManager.default.createDirectory(at: destDir, withIntermediateDirectories: true)
                    try FileManager.default.copyReplacing(from: preloaded, to: destURL)
                    return destURL
                } else if gated {
                    return try await RangedDownload.download(from: streamURL, to: destURL, progress: onProgress)
                } else {
                    return try await TrackDownloader.download(from: streamURL, to: destURL, progress: onProgress)
                }
            }
            transfers[item.id] = transfer
            defer { if transfers[item.id] == transfer { transfers[item.id] = nil } }
            let savedURL = try await withTaskCancellationHandler {
                try await transfer.value
            } onCancel: { transfer.cancel() }

            var noBackup = URLResourceValues()
            noBackup.isExcludedFromBackup = true
            var excludable = savedURL
            try? excludable.setResourceValues(noBackup)

            var localCoverPath: String?
            if let artURL = item.artworkURL {
                if artURL.isFileURL {
                    localCoverPath = artURL.path
                } else if let artData = await ArtworkStore.fetchRemoteArtwork(from: artURL),
                          !artData.isEmpty {
                    let albumKey = ArtworkStore.albumKey(for: item)
                        ?? (item.albumTitle ?? albumFolder)
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .lowercased()
                    if let storedArt = ArtworkStore.storeSlotArtwork(data: artData,
                                                                     key: albumKey,
                                                                     disc: item.discNumber ?? 1) {
                        localCoverPath = storedArt.path
                    }
                }
            }

            if Self.isRemovedFromLibrary(item.id) {
                try? FileManager.default.removeItem(at: savedURL)
                clearJobs([item.id])
                return nil
            }

            let override = DatabaseStore.TagOverride(
                title: cleanTitle,
                artistName: item.artistName,
                albumTitle: item.albumTitle ?? albumFolder,
                albumArtistName: item.coverArtist,
                discNumber: item.discNumber,
                trackNumber: item.trackNumber,
                genre: item.genre,
                year: item.year,
                customArtworkPath: localCoverPath
            )
            let repairedAlbum = MediaItem.coalesce(item.albumTitle, albumFolder)
            let repairedArt: URL? = {
                if let localCoverPath, !localCoverPath.isEmpty {
                    let url = URL(fileURLWithPath: localCoverPath)
                    if FileManager.default.fileExists(atPath: url.path) { return url }
                }
                return item.artworkURL
            }()
            LibraryState.shared.apply(.downloadTagged(file: savedURL, tags: override))
            let repair = DownloadBatchWrites.PendingRepair(savedURL: savedURL,
                                                           cleanTitle: cleanTitle,
                                                           item: item,
                                                           repairedAlbum: repairedAlbum,
                                                           repairedArt: repairedArt)
            writes?.repairs.append(repair)

            SameRecording.fileReplaced(DatabaseStore.localID(savedURL))
            setJob(id: item.id, JobProgress(progress: 1.0, isCompleted: true, localURL: savedURL))
            LyricsService.carryLyrics(fromItemID: item.id, toLocalAudio: savedURL)
            if case .catalogTrack(_, let trackID, _) = item.source {
                LyricsService.carryLyrics(fromItemID: trackID, toLocalAudio: savedURL)
            }
            Self.recordRemap(remoteID: item.id, localURL: savedURL)
            if case .catalogTrack(_, let trackID, _) = item.source {
                Self.recordRemap(remoteID: trackID, localURL: savedURL)
            }
            if let replacedFavoriteCopy, replacedFavoriteCopy != savedURL {
                try? FileManager.default.removeItem(at: replacedFavoriteCopy)
            }
            if destination == .library, item.source.isStream {
                Self.favoritesFollow(item, to: savedURL)
                if let writes {
                    Self.retire(item, writes: writes)
                } else {
                    Self.stashRetiredStreamRow(item)
                }
            }
            if writes == nil, destination == .library {
                Self.flushBatchWrites(repairs: [repair], retiredIDs: item.source.isStream ? [item.id] : [], reapplyingTagEdits: true)
            }
            if refreshAfter {
                await MediaLibrary.shared.refresh(forceScan: true)
            }
            return savedURL
        } catch {
            #if DEBUG
            TouchLog.log("download failed \(item.title) source=\(item.source.isStream ? "stream" : "other") id=\(item.id) error=\(error.localizedDescription) removed=\(Self.isRemovedFromLibrary(item.id))")
            #endif
            if Self.isRemovedFromLibrary(item.id) || error.isCancellation {
                clearJobs([item.id])
            } else {
                setJob(id: item.id, JobProgress(progress: 0, isCompleted: false, error: error.localizedDescription,
                                                failure: Self.failureKind(error)))
            }
            return nil
        }
    }

    @MainActor
    final class DownloadBatchWrites {
        struct PendingRepair: Sendable {
            let savedURL: URL
            let cleanTitle: String
            let item: MediaItem
            let repairedAlbum: String?
            let repairedArt: URL?
        }
        var repairs: [PendingRepair] = []
        var retiredIDs: Set<String> = []
    }

    private static let downloadConcurrency = 4

    struct PendingBatch: Codable, Sendable {
        let id: UUID
        let label: String
        let items: [MediaItem]
        var automatic: Bool? = nil
        var attempts: Int? = nil
        var favorites: Bool? = nil
    }

    private nonisolated static let triesPerBatch = 3

    nonisolated static func remainingBatch(_ saved: PendingBatch, failedIDs: Set<String>, online: Bool = true) -> PendingBatch? {
        let tries = (saved.attempts ?? 0) + (online ? 1 : 0)
        let failed = saved.items.filter { failedIDs.contains($0.id) }
        guard !failed.isEmpty, tries < triesPerBatch else { return nil }
        return PendingBatch(id: saved.id, label: saved.label, items: failed, automatic: saved.automatic, attempts: tries,
                            favorites: saved.favorites)
    }
    private nonisolated static let pendingBatchesKey = "amr.pendingDownloadBatches.v1"

    private nonisolated static let pendingBatchesFile = SavedFile<[PendingBatch]>("Pending Downloads.json", format: .json)

    nonisolated static func pendingBatches(file: SavedFile<[PendingBatch]> = pendingBatchesFile,
                                           defaults: FileDefaults = .shared) -> [PendingBatch] {
        if let saved = file.value { return saved }
        guard let data = defaults.data(forKey: pendingBatchesKey),
              let old = try? JSONDecoder().decode([PendingBatch].self, from: data) else {
            #if DEBUG
            SavedMoveLog.log(pendingBatchesKey, "Pending Downloads.json", ok: false)
            #endif
            return []
        }
        #if DEBUG
        SavedMoveLog.log(pendingBatchesKey, "Pending Downloads.json", ok: true)
        #endif
        file.save(old)
        defaults.removeObject(forKey: pendingBatchesKey)
        return old
    }

    private nonisolated static func storePendingBatches(_ batches: [PendingBatch]) {
        pendingBatchesFile.save(batches)
    }

    private static func savePendingBatch(label: String, items: [MediaItem], automatic: Bool, favorites: Bool = false) -> UUID {
        let batch = PendingBatch(id: UUID(), label: label, items: items, automatic: automatic, favorites: favorites ? true : nil)
        storePendingBatches(pendingBatches() + [batch])
        return batch.id
    }

    private static func finishPendingBatch(_ id: UUID, failedIDs: Set<String>) {
        storePendingBatches(pendingBatches().compactMap { batch in
            batch.id == id ? remainingBatch(batch, failedIDs: failedIDs, online: NetworkPath.isOnline != false) : batch
        })
    }

    private static func removePendingBatch(_ id: UUID) {
        storePendingBatches(pendingBatches().filter { $0.id != id })
    }

    private nonisolated static let removedSongsFile = SavedFile<[String]>("Removed Songs.json", format: .json)
    private nonisolated static let cancelledIDs = Locked<Set<String>?>(nil)

    private nonisolated static func withRemoved<T>(_ body: (inout Set<String>) -> T) -> T {
        cancelledIDs.withLock { cached in
            var removed = cached ?? Set(removedSongsFile.value ?? [])
            let before = removed
            let out = body(&removed)
            cached = removed
            if removed != before { removedSongsFile.save(removed.sorted()) }
            return out
        }
    }

    nonisolated static func isRemovedFromLibrary(_ id: String) -> Bool {
        withRemoved { $0.contains(id) }
    }

    static func userAskedFor(ids: [String]) {
        uncancel(ids: ids)
        AutoLibraryDownloader.allowAgain(ids: ids)
    }

    nonisolated static func cancelDownloads(ids: Set<String>) {
        guard !ids.isEmpty else { return }
        withRemoved { $0.formUnion(ids) }
        storePendingBatches(pendingBatches().compactMap { batch in
            let kept = batch.items.filter { !ids.contains($0.id) }
            return kept.isEmpty ? nil : PendingBatch(id: batch.id, label: batch.label, items: kept, automatic: batch.automatic,
                                                     attempts: batch.attempts, favorites: batch.favorites)
        })
        Work.onMain { shared.clearJobs(ids) }
    }

    private var transfers: [String: Task<URL, Error>] = [:]

    func cancel(ids: Set<String>) {
        guard !ids.isEmpty else { return }
        Self.cancelDownloads(ids: ids)
        for id in ids { transfers.removeValue(forKey: id)?.cancel() }
        clearJobs(ids)
    }

    nonisolated static func uncancel(ids: [String]) {
        withRemoved { $0.subtract(ids) }
    }

    private func clearJobs(_ ids: Set<String>) {
        jobsLock.withLock { _ in
            for id in ids where jobs[id]?.isCompleted != true { jobs.removeValue(forKey: id) }
        }
    }

    nonisolated static func resumable(_ batches: [PendingBatch]) -> [PendingBatch] {
        batches.filter { DownloadPlan.resumeRoute(automatic: $0.automatic, favorites: $0.favorites) != .drop }
    }

    private var resumeWhenOnline: AnyCancellable?

    func resumePendingBatches() async {
        guard NetworkPath.isOnline != false else {
            resumeWhenOnline = NotificationCenter.default.publisher(for: .AMRNetworkPathChanged)
                .filter { _ in NetworkPath.isOnline == true }
                .first()
                .sink { [weak self] _ in Task { await self?.resumePendingBatches() } }
            return
        }
        resumeWhenOnline = nil
        let saved = Self.pendingBatches()
        let run = Self.resumable(saved)
        for batch in saved where !run.contains(where: { $0.id == batch.id }) { Self.removePendingBatch(batch.id) }
        for batch in run {
            switch DownloadPlan.resumeRoute(automatic: batch.automatic, favorites: batch.favorites) {
            case .favoritesSong:
                for item in batch.items {
                    await downloadSong(item, to: .favorites, resuming: batch.id)
                }
            case .batch, .drop:
                await downloadBatch(batch.items, label: batch.label, keepLatestOnly: false, resuming: batch.id)
            }
        }
    }

    static func discardAutomaticBatches() {
        storePendingBatches(pendingBatches().filter { $0.automatic != true })
    }

    func isDownloading(_ id: String) -> Bool {
        guard let job = state(for: id) else { return false }
        return !job.isCompleted && job.error == nil
    }

    @discardableResult
    func downloadSong(_ item: MediaItem,
                      to destination: DownloadDestination = .library,
                      resolvedStreamURL: URL? = nil,
                      resuming resumeID: UUID? = nil) async -> URL? {
        let fresh = !DownloadPlan.starting([item.id], running: Set(running.keys)).isEmpty
        guard fresh, !DownloadPlan.songs([item]).isEmpty else {
            return await download(item, to: destination, resolvedStreamURL: resolvedStreamURL)
        }
        let batchID = resumeID ?? Self.savePendingBatch(label: item.title, items: [item], automatic: false,
                                                        favorites: destination == .favorites)
        batchStatus.set("Downloading \(item.title) (0/1)…", for: batchID)
        let saved = await download(item, to: destination, resolvedStreamURL: resolvedStreamURL)
        batchStatus.set(nil, for: batchID)
        if !Task.isCancelled {
            Self.finishPendingBatch(batchID, failedIDs: saved == nil ? [item.id] : [])
        }
        return saved
    }

    func downloadBatch(_ items: [MediaItem],
                       resolvedURLs: [String: URL] = [:],
                       label: String,
                       refreshAfter: Bool = true,
                       keepLatestOnly: Bool = true,
                       resuming resumeID: UUID? = nil,
                       automatic: Bool = false) async {
        let asked = DownloadPlan.songs(keepLatestOnly ? Self.filterLatestVersions(items) : items)
        let starts = Set(DownloadPlan.starting(asked.map(\.id), running: Set(running.keys)))
        var taken = Set<String>()
        let filtered = asked.filter { starts.contains($0.id) && taken.insert($0.id).inserted }
        if resumeID == nil, !automatic {
            Self.userAskedFor(ids: filtered.map(\.id))
        }
        let items = filtered.filter { !Self.isRemovedFromLibrary($0.id) }
        guard !items.isEmpty else { return }
        let batchID = resumeID ?? Self.savePendingBatch(label: label, items: items, automatic: automatic)
        let index = Self.loadRemap()
        DatabaseStore.addToLibrary(items.filter { item in
            guard item.source.isStream else { return false }
            guard let path = index[item.id] else { return true }
            return !FileManager.default.fileExists(atPath: path)
        })
        for item in items where item.source.isStream && index[item.id] == nil && jobs[item.id]?.isCompleted != true {
            setJob(id: item.id, JobProgress(progress: 0, isCompleted: false))
        }
        let writes = DownloadBatchWrites()
        var completed = 0
        var succeeded = 0
        var failedIDs: Set<String> = []
        var failures: [DownloadFailure] = []
        batchStatus.set("Downloading \(label) (0/\(items.count))…", for: batchID)
        await withTaskGroup(of: (id: String, failure: DownloadFailure?).self) { group in
            var upcoming = items.makeIterator()
            for _ in 0..<Self.downloadConcurrency {
                guard let item = upcoming.next() else { break }
                group.addTask { (id: item.id, failure: await self.downloadOne(item, resolvedURLs: resolvedURLs, writes: writes)) }
            }
            for await result in group {
                if Task.isCancelled { group.cancelAll(); break }
                if let failure = result.failure {
                    failedIDs.insert(result.id)
                    failures.append(failure)
                } else {
                    succeeded += 1
                }
                completed += 1
                batchStatus.set("Downloading \(label) (\(completed)/\(items.count))…", for: batchID)
                if let next = upcoming.next() {
                    group.addTask { (id: next.id, failure: await self.downloadOne(next, resolvedURLs: resolvedURLs, writes: writes)) }
                }
            }
        }
        batchStatus.set(nil, for: batchID)
        if !Task.isCancelled {
            Self.finishPendingBatch(batchID, failedIDs: failedIDs)
            Self.tellMissed(failures, automatic: automatic)
        }
        Self.flushBatchWrites(repairs: writes.repairs, retiredIDs: writes.retiredIDs)
        if refreshAfter {
            await MediaLibrary.shared.refresh(forceScan: true)
        }
        if succeeded > 0 {
            LibraryState.shared.apply(.downloadBatchFinished)
        }
    }

    nonisolated static func makeRepairedItem(savedURL: URL,
                                             cleanTitle: String,
                                             item: MediaItem,
                                             repairedAlbum: String?,
                                             repairedArt: URL?,
                                             existing: MediaItem?) -> (item: MediaItem, modified: TimeInterval)? {
        let needsRepair = existing?.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false
        guard needsRepair else { return nil }
        let mtime = (try? savedURL.resourceValues(forKeys: [.contentModificationDateKey]))
            .flatMap { $0.contentModificationDate?.timeIntervalSinceReferenceDate } ?? 0
        var repaired = item
        repaired.id = existing?.id ?? DatabaseStore.localID(savedURL)
        repaired.title = cleanTitle
        repaired.artistName = item.artistName.isEmpty ? (existing?.artistName ?? "") : item.artistName
        repaired.albumTitle = repairedAlbum
        repaired.albumArtistName = MediaItem.coalesce(item.albumArtistName,
                                                      item.artistName.isEmpty ? nil : item.artistName,
                                                      existing?.albumArtistName)
        repaired.duration = existing?.duration ?? item.duration
        repaired.artworkURL = repairedArt ?? existing?.artworkURL
        repaired.source = .localFile(fileURL: URL(fileURLWithPath: DatabaseStore.canonicalLocalPath(savedURL.path)))
        repaired.discNumber = item.discNumber ?? existing?.discNumber
        repaired.trackNumber = item.trackNumber ?? existing?.trackNumber
        repaired.genre = MediaItem.coalesce(item.genre, existing?.genre)
        repaired.year = item.year ?? existing?.year
        repaired.dateAdded = existing?.dateAdded ?? Date()
        repaired.isExplicit = existing?.isExplicit ?? item.isExplicit
        repaired.isrc = item.isrc ?? existing?.isrc
        return (repaired, mtime)
    }

    static func flushBatchWrites(repairs: [OfflineDownloadManager.DownloadBatchWrites.PendingRepair],
                                 retiredIDs: Set<String>,
                                 reapplyingTagEdits: Bool = false) {
        guard !repairs.isEmpty || !retiredIDs.isEmpty else { return }
        #if DEBUG
        let t0 = CFAbsoluteTimeGetCurrent()
        #endif
        for r in repairs where isRemovedFromLibrary(r.item.id) {
            try? FileManager.default.removeItem(at: r.savedURL)
            forgetDownload(remoteID: r.item.id)
        }
        DatabaseStore.mutate { entries in
            entries = applyingBatchWrites(to: entries, repairs: repairs, retiredIDs: retiredIDs,
                                          overrides: reapplyingTagEdits ? DatabaseStore.loadTagOverrides() : nil,
                                          isCancelled: isRemovedFromLibrary)
        }
        #if DEBUG
        TouchLog.log("database batch flush \(repairs.count) repairs + \(retiredIDs.count) retires in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
        #endif
    }

    nonisolated static func applyingBatchWrites(to entries: [String: DatabaseStore.StoredEntry],
                                                repairs: [DownloadBatchWrites.PendingRepair],
                                                retiredIDs: Set<String>,
                                                overrides: [String: DatabaseStore.TagOverride]? = nil,
                                                isCancelled: (String) -> Bool) -> [String: DatabaseStore.StoredEntry] {
        var entries = entries
        if let overrides {
            for r in repairs {
                let key = DatabaseStore.canonicalLocalPath(r.savedURL.path)
                if let entry = entries[key] {
                    entries[key] = DatabaseStore.reapplying(entry, overrides: overrides)
                }
            }
        }
        if !retiredIDs.isEmpty {
            entries = entries.filter { _, entry in !retiredIDs.contains(entry.item.id) }
        }
        for r in repairs where !isCancelled(r.item.id) {
            let key = DatabaseStore.canonicalLocalPath(r.savedURL.path)
            let existing = entries[key]?.item
            guard let built = Self.makeRepairedItem(savedURL: r.savedURL,
                                               cleanTitle: r.cleanTitle,
                                               item: r.item,
                                               repairedAlbum: r.repairedAlbum,
                                               repairedArt: r.repairedArt,
                                               existing: existing) else { continue }
            entries[key] = DatabaseStore.StoredEntry(modified: built.modified,
                                                    item: built.item,
                                                    version: DatabaseStore.databaseVersion,
                                                    ownTags: DatabaseStore.OwnTags(built.item))
        }
        return entries
    }

    private nonisolated static func failureKind(_ error: any Error) -> DownloadFailure {
        let raised = error as NSError
        let kind = DownloadFailure.of(domain: raised.domain, code: raised.code)
        guard kind == .notFound, let under = raised.userInfo[NSUnderlyingErrorKey] as? NSError else { return kind }
        return DownloadFailure.of(domain: under.domain, code: under.code)
    }

    private static func tellMissed(_ failures: [DownloadFailure], automatic: Bool) {
        let streaming = !ModuleRoles.active(.streaming, in: ModuleRegistry.shared.installed).isEmpty
        let outOfSpace = failures.filter { $0 == .outOfSpace }.count
        guard let text = DownloadPlan.notice(failed: failures.count, outOfSpace: outOfSpace,
                                             hasStreamingSource: streaming, automatic: automatic) else { return }
        guard DownloadPlan.offersModules(outOfSpace: outOfSpace) else {
            Toast.show(text)
            return
        }
        Toast.show(text, action: Toast.Action(title: "Modules") { HostedSheet.present(ModulesView().fittedSheetHeights()) })
    }

    private func downloadOne(_ item: MediaItem, resolvedURLs: [String: URL], writes: DownloadBatchWrites) async -> DownloadFailure? {
        let hint: URL?
        if case .catalogTrack(_, let trackID, _) = item.source {
            hint = resolvedURLs[trackID] ?? resolvedURLs[item.id]
        } else {
            hint = resolvedURLs[item.id]
        }
        guard await download(item, resolvedStreamURL: hint, refreshAfter: false, writes: writes) == nil else { return nil }
        return state(for: item.id)?.failure ?? .notFound
    }

    private func updateProgress(id: String, fraction: Double) {
        jobsLock.withLock { _ in
            guard var current = jobs[id], !current.isCompleted else { return }
            let clamped = max(0.05, min(0.99, fraction))
            guard abs(clamped - current.progress) >= 0.05 else { return }
            current.progress = clamped
            jobs[id] = current
        }
    }

    nonisolated static func artistFolderName(_ raw: String) -> String {
        let name = sanitizePathComponent(raw)
        let taken = DatabaseStore.appFolderNames.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
        return taken ? name + "_" : name
    }

    nonisolated static func sanitizePathComponent(_ raw: String) -> String {
        let invalid = CharacterSet(charactersIn: "/\\:*?\"<>|")
        let cleaned = raw.components(separatedBy: invalid).joined(separator: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.isEmpty || cleaned == "." || cleaned == ".." { return "Untitled" }
        let dots = cleaned.prefix { $0 == "." }.count
        var name = String(repeating: "_", count: dots) + String(cleaned.dropFirst(dots).prefix(max(0, 90 - dots)))
        while name.utf8.count > maxNameBytes { name.removeLast() }
        return name
    }

    private nonisolated static let maxNameBytes = 200
}
