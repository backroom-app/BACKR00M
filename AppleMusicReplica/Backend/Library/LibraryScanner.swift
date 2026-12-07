import AVFoundation
import Compression
import Foundation

enum LibraryScanner {
    enum ImportError: Error {
        case unsupportedFormat(String)
        case copyFailed
        case unreadable(String)
    }

    static let lyricExtensions: Set<String> = ["lrc", "ttml"]
    static let imageExtensions: Set<String> = ["jpg", "jpeg", "png"]
    private static let zipMaxTotalBytes: Int64 = 8_000_000_000
    private static let zipFreeReserve: Int64 = 1_000_000_000

    static func isNumericGenreCode(_ value: String) -> Bool {
        value.allSatisfy { $0.isNumber || $0 == "(" || $0 == ")" }
    }

    static let supportedExtensions: Set<String> = [
        "mp3", "m4a", "aac", "wav", "flac", "aiff", "aif", "caf",
    ]

    private struct TrackParseResult: Sendable {
        let path: String
        let track: MediaItem?
    }

    private static var folder: URL { DatabaseStore.folder }

    static var archiveFolder: URL {
        folder.appendingPathComponent("Archive", isDirectory: true)
    }

    static func archiveFile(at url: URL) throws -> ArchiveResult {
        try FileManager.default.createDirectory(
            at: archiveFolder, withIntermediateDirectories: true)
        let source = url.deletingLastPathComponent()
        let isLastFile = visibleNames(in: source) == [url.lastPathComponent]
        let cachedContents = isLastFile && canOfferRemoval(of: source)
            ? contentNames(of: source, in: DatabaseStore.loadEntries())
            : nil
        let dest = FileManager.default.unusedURL(for: archiveFolder.appendingPathComponent(url.lastPathComponent))
        let entries = DatabaseStore.loadEntries()
        let info = (entries[url.path] ?? entries[DatabaseStore.canonicalLocalPath(url.path)])?.item
        try FileManager.default.moveItem(at: url, to: dest)
        if let info { saveArchivedInfo(info, for: dest) } else { archivedInfos.remove(archivedInfoName(for: dest)) }
        return ArchiveResult(
            archivedURL: dest,
            emptiedFolder: cachedContents.map { EmptiedFolder(url: source, contents: $0) })
    }

    @discardableResult
    static func removeEmptiedFolder(_ emptied: EmptiedFolder) -> Bool {
        guard canOfferRemoval(of: emptied.url), visibleNames(in: emptied.url)?.isEmpty == true else { return false }
        return (try? FileManager.default.removeItem(at: emptied.url)) != nil
    }

    static func canOfferRemoval(of folderURL: URL) -> Bool {
        let path = folderURL.standardizedFileURL.path
        guard path.hasPrefix(folder.standardizedFileURL.path + "/") else { return false }
        let protected = [archiveFolder, DatabaseStore.favoritesFolder].map { $0.standardizedFileURL.path }
        return !protected.contains { path == $0 || path.hasPrefix($0 + "/") }
    }

    static func contentNames(of folderURL: URL, in entries: [String: DatabaseStore.StoredEntry]) -> [String] {
        let folderPath = folderURL.standardizedFileURL.path
        let items = entries.values.map(\.item).filter {
            $0.localFileURL?.deletingLastPathComponent().standardizedFileURL.path == folderPath
        }
        let albums = Set(items.compactMap(\.albumTitle).filter { !$0.isEmpty })
        return albums.isEmpty ? Array(Set(items.map(\.title))).sorted() : albums.sorted()
    }

    private static func visibleNames(in folderURL: URL) -> [String]? {
        (try? FileManager.default.contentsOfDirectory(
            at: folderURL, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]))?
            .map(\.lastPathComponent)
    }

    static func albumHasLocalFiles(_ tracks: [MediaItem]) -> Bool {
        tracks.contains { $0.localFileURL.map { FileManager.default.fileExists(atPath: $0.path) } ?? false }
    }

    static func archiveAlbum(tracks: [MediaItem]) -> AlbumArchive {
        var moved: [MediaItem] = []
        var emptiedFolders: [EmptiedFolder] = []
        for track in tracks {
            guard let url = track.localFileURL,
                  FileManager.default.fileExists(atPath: url.path),
                  let result = try? archiveFile(at: url) else { continue }
            moved.append(track)
            if let emptied = result.emptiedFolder { emptiedFolders.append(emptied) }
        }
        return AlbumArchive(moved: moved, emptiedFolders: emptiedFolders)
    }

    struct ArchiveResult {
        let archivedURL: URL
        let emptiedFolder: EmptiedFolder?
    }

    struct AlbumArchive {
        let moved: [MediaItem]
        let emptiedFolders: [EmptiedFolder]
    }

    struct EmptiedFolder: Equatable {
        let url: URL
        let contents: [String]

        var name: String { url.lastPathComponent }

        var contentsSummary: String {
            let shown = contents.prefix(5).joined(separator: ", ")
            let more = contents.count - 5
            return more > 0 ? "\(shown) and \(more) more" : shown
        }

        var message: String {
            guard !contents.isEmpty else { return "Would you like to delete the now empty folder?" }
            return "Before you deleted these, this folder contained: \(contentsSummary). Would you like to delete the now empty folder?"
        }
    }

    static func scanIncremental(
        onPlanned: @MainActor @Sendable () async -> Void = {},
        onProgress: @MainActor @Sendable ([MediaItem]) async -> Void = { _ in }
    ) async -> [MediaItem] {
        ensureVisibleFolder()

        let oldEntries = DatabaseStore.loadEntries()
        let urls = audioFiles(in: folder)

        var modifiedTimes: [String: TimeInterval] = [:]
        for url in urls { modifiedTimes[url.path] = modificationDate(of: url) }
        let plan = planScan(urls: urls, modifiedTimes: modifiedTimes, oldEntries: oldEntries)
        let rewritten = SoundMatchLimits.rewritten(plan.toParse.map(\.path), now: modifiedTimes) {
            oldEntries[$0]?.modified
        }
        if !rewritten.isEmpty {
            await SameRecording.filesReplaced(rewritten.map { DatabaseStore.localID(URL(fileURLWithPath: $0)) })
        }

        var changed = false
        var byPath: [String: DatabaseStore.StoredEntry] = oldEntries
        var commitUpserts: [String: DatabaseStore.StoredEntry] = [:]

        for path in plan.removedPaths {
            byPath.removeValue(forKey: path)
            changed = true
        }

        let toParse = plan.toParse
        Activity.scanPlanned(total: toParse.count)
        if !toParse.isEmpty || !plan.removedPaths.isEmpty { await onPlanned() }
        let parsed: [String: MediaItem] = await withTaskGroup(
            of: TrackParseResult.self,
            returning: [String: MediaItem].self
        ) { group in
            var results: [String: MediaItem] = [:]
            var iterator = toParse.makeIterator()
            let workers = min(max(1, toParse.count), 6)
            for _ in 0..<workers {
                guard let next = iterator.next() else { break }
                let url = next, path = url.path
                group.addTask {
                    let track = try? await fileTrack(for: url,
                                                     fallbackTitle: url.deletingPathExtension().lastPathComponent)
                    return TrackParseResult(path: path, track: track)
                }
            }
            var ready: [MediaItem] = []
            let rowsPerProgressCallback = 8
            while let result = await group.next() {
                Activity.scanned(result.path)
                if let track = result.track {
                    results[result.path] = track
                    ready.append(track)
                    if ready.count >= rowsPerProgressCallback {
                        await onProgress(ready)
                        ready.removeAll(keepingCapacity: true)
                    }
                }
                if let next = iterator.next() {
                    let url = next, path = url.path
                    group.addTask {
                        let track = try? await fileTrack(for: url,
                                                         fallbackTitle: url.deletingPathExtension().lastPathComponent)
                        return TrackParseResult(path: path, track: track)
                    }
                }
            }
            if !ready.isEmpty { await onProgress(ready) }
            return results
        }
        let overrides = DatabaseStore.loadTagOverrides()
        let byFilename = TagOverrideMatch.keysByFilename(overrides.keys)
        for (path, track) in parsed {
            let fallbackTitle = URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
            let merged = mergingReparse(DatabaseStore.applyingOverride(to: track, overrides: overrides, byFilename: byFilename),
                                        over: byPath[path]?.item, fallbackTitle: fallbackTitle)
            let trackWithOverride = merged.item
            let oldOwn = byPath[path].map { $0.ownTags?.applied(to: $0.item) ?? $0.item }
            let ownTags = DatabaseStore.OwnTags(merged.fromOldRow
                ? mergingReparse(track, over: oldOwn, fallbackTitle: fallbackTitle).item
                : track)
            let entry = DatabaseStore.StoredEntry(modified: modifiedTimes[path] ?? 0,
                                                    item: trackWithOverride,
                                                    version: DatabaseStore.databaseVersion,
                                                    ownTags: ownTags)
            byPath[path] = entry
            commitUpserts[path] = entry
            changed = true
        }

        let artBefore = byPath.mapValues { $0.item.artworkURL }
        if ArtworkStore.reconcileArtwork(&byPath) { changed = true }
        for (path, entry) in byPath where artBefore[path] != entry.item.artworkURL {
            commitUpserts[path] = entry
        }

        if changed || oldEntries.isEmpty {
            await DatabaseStore.commitScanResults(removed: plan.removedPaths, upserted: commitUpserts)
            ArtworkStore.removeUnreferencedArtwork()
        }
        return byPath.values.map(\.item)
    }

    static func mergingReparse(_ fresh: MediaItem, over old: MediaItem?,
                               fallbackTitle: String) -> (item: MediaItem, fromOldRow: Bool) {
        guard let old else { return (fresh, false) }
        var out = fresh
        out.isExplicit = old.isExplicit
        out.isrc = fresh.isrc ?? old.isrc
        out.dateAdded = old.dateAdded ?? fresh.dateAdded
        guard fresh.albumTitle?.isEmpty != false || MediaItem.nonBlank(fresh.title) == nil,
              MediaItem.nonBlank(old.title) != nil else { return (out, false) }
        let titleFromTag = MediaItem.nonBlank(fresh.title).flatMap {
            $0 == fallbackTitle || $0 == TrackNumberPrefix.stripped(fallbackTitle) ? nil : $0
        }
        out.title = titleFromTag ?? old.title
        out.artistName = MediaItem.nonBlank(fresh.artistName) ?? old.artistName
        out.albumTitle = MediaItem.nonBlank(fresh.albumTitle) ?? old.albumTitle
        out.albumArtistName = MediaItem.nonBlank(fresh.albumArtistName) ?? old.albumArtistName
        out.artworkURL = fresh.artworkURL ?? old.artworkURL
        out.discNumber = fresh.discNumber ?? old.discNumber
        out.trackNumber = fresh.trackNumber ?? old.trackNumber
        out.genre = fresh.genre ?? old.genre
        out.year = fresh.year ?? old.year
        return (out, true)
    }

    static func identityKey(_ item: MediaItem) -> String { ScanProgressList.identityKey(item) }

    static func mergingProgress(_ shown: [MediaItem], with batch: [MediaItem]) -> [MediaItem] {
        var list = ScanProgressList(shown)
        list.merge(batch)
        return list.tracks
    }

    struct ScanPlan: Equatable, Sendable {
        let toParse: [URL]
        let removedPaths: [String]
    }

    static func planScan(urls: [URL],
                         modifiedTimes: [String: TimeInterval],
                         oldEntries: [String: DatabaseStore.StoredEntry]) -> ScanPlan {
        let audioPaths = Set(urls.map(\.path))
        let removedPaths = oldEntries
            .filter { key, entry in entry.isFileBacked && key.hasPrefix("/") && !audioPaths.contains(key) }
            .keys
            .sorted()
        let toParse = urls.filter { url in
            let path = url.path
            guard let entry = oldEntries[path] else { return true }
            let modified = modifiedTimes[path] ?? 0
            if entry.version == DatabaseStore.databaseVersion,
               entry.modified == modified {
                return false
            }
            return true
        }
        return ScanPlan(toParse: toParse, removedPaths: removedPaths)
    }

    /// Files hides the app's Documents folder entirely while it is empty, so
    /// seeding this marker at launch is what makes "Music" show up under
    /// On My iPhone. The Artwork subfolder is also created here (not lazily
    /// on first cover extraction) so the album-art cache is always visible.
    static func ensureVisibleFolder() {
        let fm = FileManager.default
        ArtworkStore.ensureFolderExists()
        let marker = folder.appendingPathComponent("Add music here.txt")
        guard !fm.fileExists(atPath: marker.path) else { return }
        let text = """
        Add music to Music

        Drag audio files (mp3, m4a, aac, wav, flac, aiff) into this folder.
        They appear in the app's Library tab automatically.

        Data files you can inspect/repair:
        - Library Database.json   (album/song metadata cache)
        - Scrobble Queue.json     (Last.fm scrobbles waiting to send)
        - Artwork/                (album cover art extracted from your files)
        """
        try? text.write(to: marker, atomically: true, encoding: .utf8)
    }

    @discardableResult
    static func importFile(from sourceURL: URL) async throws -> MediaItem {
        let ext = sourceURL.pathExtension.lowercased()
        guard supportedExtensions.contains(ext) else {
            throw ImportError.unsupportedFormat(sourceURL.lastPathComponent)
        }

        let needsScope = sourceURL.startAccessingSecurityScopedResource()
        defer { if needsScope { sourceURL.stopAccessingSecurityScopedResource() } }

        let existing = folder.appendingPathComponent(sourceURL.lastPathComponent)
        var destination = existing
        if sourceURL.standardizedFileURL != existing.standardizedFileURL {
            if let free = FileManager.default.importDestination(for: sourceURL, in: folder) {
                do {
                    try FileManager.default.copyItem(at: sourceURL, to: free)
                } catch {
                    throw ImportError.copyFailed
                }
                destination = free
            }
        }
        return try await track(for: destination,
                               fallbackTitle: sourceURL.deletingPathExtension().lastPathComponent)
    }

    static let reservedFolderNames: Set<String> = ["Archive", "Favorites"]

    static func isReserved(_ path: String, under root: String) -> Bool {
        guard let parts = DatabaseStore.pathComponents(of: path, under: root), parts.count > 1,
              let top = parts.first else { return false }
        return reservedFolderNames.contains(top)
    }

    private static func audioFiles(in folder: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: folder,
            includingPropertiesForKeys: [.contentModificationDateKey, .isSymbolicLinkKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }
        let root = folder.path
        let resolvedRoot = folder.resolvingSymlinksInPath().path
        var urls: [URL] = []
        for case let url as URL in enumerator
        where supportedExtensions.contains(url.pathExtension.lowercased()) {
            if isReserved(url.path, under: root) { continue }
            if (try? url.resourceValues(forKeys: [.isSymbolicLinkKey]))?.isSymbolicLink != false,
               isReserved(url.resolvingSymlinksInPath().path, under: resolvedRoot) { continue }
            urls.append(url)
        }
        return urls
    }

    private static func modificationDate(of url: URL) -> TimeInterval {
        let values = try? url.resourceValues(forKeys: [.contentModificationDateKey])
        return values?.contentModificationDate?.timeIntervalSinceReferenceDate ?? 0
    }

    private static let genreIdentifiers: Set<String> = Set([
        AVMetadataIdentifier.iTunesMetadataUserGenre, .iTunesMetadataPredefinedGenre, .id3MetadataContentType,
    ].map { $0.rawValue.lowercased() })

    static func isGenreIdentifier(_ identifier: String) -> Bool {
        genreIdentifiers.contains(identifier) || identifier.contains("genre")
            || identifier.contains("gnre") || identifier.contains("tcon")
    }

    static func track(for url: URL, fallbackTitle: String) async throws -> MediaItem {
        let parsed = try await fileTrack(for: url, fallbackTitle: fallbackTitle)
        return DatabaseStore.applyingOverride(to: parsed)
    }

    static func fileTrack(for url: URL, fallbackTitle: String) async throws -> MediaItem {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds
        let fileDates = try? url.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey])
        let dateAdded = fileDates?.creationDate ?? fileDates?.contentModificationDate

        var title: String?
        var artist: String?
        var album: String?
        var artworkData: Data?
        var genre: String?
        var year: Int?
        let common = try await asset.load(.commonMetadata)
        for item in common {
            guard let key = item.commonKey else { continue }
            switch key {
            case .commonKeyTitle: title = try? await item.load(.stringValue)
            case .commonKeyArtist: artist = try? await item.load(.stringValue)
            case .commonKeyAlbumName: album = try? await item.load(.stringValue)
            case .commonKeyArtwork: artworkData = try? await item.load(.dataValue)
            case .commonKeyCreationDate:
                year = releaseYear(fromString: try? await item.load(.stringValue))
            default: break
            }
        }

        var albumArtist: String?
        var trackNumber: Int?
        var discNumber: Int?
        let itunes = try? await asset.loadMetadata(for: .iTunesMetadata)
        let id3 = try? await asset.loadMetadata(for: .id3Metadata)
        for item in (itunes ?? []) + (id3 ?? []) {
            guard let identifier = item.identifier?.rawValue.lowercased() else { continue }
            if albumArtist == nil,
               identifier == AVMetadataIdentifier.iTunesMetadataAlbumArtist.rawValue.lowercased()
                || identifier.contains("albumartist")
                || identifier.contains("tpe2") {
                albumArtist = try? await item.load(.stringValue)
            }
            if trackNumber == nil,
               identifier.contains("trck") || identifier.contains("trkn")
                || identifier.contains("tracknumber") {
                trackNumber = await number(from: item)
            }
            if discNumber == nil,
               identifier.contains("tpos") || identifier.contains("disk")
                || identifier.contains("disc") {
                discNumber = await number(from: item)
            }
            if genre == nil, isGenreIdentifier(identifier) {
                let value = MediaItem.nonBlank(try? await item.load(.stringValue))
                if let value, !isNumericGenreCode(value) {
                    genre = value
                }
            }
            if year == nil,
               identifier.contains("year") || identifier.contains("tyer")
                || identifier.contains("tdrc") || identifier.contains("tdrl")
                || identifier.contains("date") || identifier.contains("day") {
                year = await releaseYear(from: item)
            }
        }
        if url.pathExtension.lowercased() == "flac", let tags = FLACTags.read(url) {
            title = MediaItem.nonBlank(title) ?? tags["TITLE"]
            artist = MediaItem.nonBlank(artist) ?? tags["ARTIST"]
            album = MediaItem.nonBlank(album) ?? tags["ALBUM"]
            albumArtist = MediaItem.nonBlank(albumArtist) ?? tags["ALBUMARTIST", "ALBUM ARTIST", "ALBUM_ARTIST"]
            trackNumber = trackNumber ?? leadingNumber(tags["TRACKNUMBER"])
            discNumber = discNumber ?? leadingNumber(tags["DISCNUMBER"])
            genre = genre ?? tags["GENRE"].flatMap { isNumericGenreCode($0) ? nil : $0 }
            year = year ?? releaseYear(fromString: tags["DATE", "YEAR", "ORIGINALDATE"])
            artworkData = artworkData ?? tags.picture
        }
        if let y = year {
            let thisYear = Calendar(identifier: .gregorian).component(.year, from: Date())
            if y < 1900 || y > thisYear { year = nil }
        }

        discNumber = MediaItem.discNumber(discNumber)

        var parsedItem = MediaItem(
            id: DatabaseStore.localID(url),
            title: MediaItem.nonBlank(title).map { trackNumber == nil ? TrackNumberPrefix.stripped($0) : $0 }
                ?? TrackNumberPrefix.stripped(fallbackTitle),
            artistName: MediaItem.nonBlank(artist) ?? "",
            albumTitle: MediaItem.nonBlank(album),
            albumArtistName: MediaItem.nonBlank(albumArtist),
            duration: SongLength.usable(duration),
            artworkURL: nil,
            source: .localFile(fileURL: url),
            discNumber: discNumber,
            trackNumber: trackNumber,
            genre: genre,
            year: year,
            dateAdded: dateAdded
        ).withCappedTags()
        if let artworkData = ImageStore.savableCover(artworkData) {
            if let key = ArtworkStore.albumKey(for: parsedItem) {
                parsedItem.artworkURL = ArtworkStore.storeSlotArtwork(
                    data: artworkData, key: key, disc: discNumber ?? 1)
            } else {
                parsedItem.artworkURL = ArtworkStore.storeFileArtwork(data: artworkData, for: url.path)
            }
        }
        return parsedItem
    }

    struct ArchivedAudioFile: Identifiable, Equatable, Sendable {
        var id: String { url.path }
        let url: URL
        let filename: String
        let byteSize: Int64
        let modifiedDate: Date
    }

    static func listArchivedFiles() -> [ArchivedAudioFile] {
        let fm = FileManager.default
        guard let urls = try? fm.contentsOfDirectory(
            at: archiveFolder,
            includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return [] }
        return urls
            .filter { supportedExtensions.contains($0.pathExtension.lowercased()) }
            .map { url in
                let vals = try? url.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
                return ArchivedAudioFile(
                    url: url,
                    filename: url.lastPathComponent,
                    byteSize: Int64(vals?.fileSize ?? 0),
                    modifiedDate: vals?.contentModificationDate ?? .distantPast
                )
            }
            .sorted { $0.modifiedDate > $1.modifiedDate }
    }

    @discardableResult
    static func restoreArchivedFile(_ url: URL) throws -> URL {
        let fm = FileManager.default
        let dest = fm.unusedURL(for: folder.appendingPathComponent(url.lastPathComponent))
        try fm.moveItem(at: url, to: dest)
        archivedInfos.remove(archivedInfoName(for: url))
        return dest
    }

    static func deleteArchivedFile(_ url: URL) throws {
        try FileManager.default.removeItem(at: url)
        archivedInfos.remove(archivedInfoName(for: url))
    }

    private static let archivedInfos = SavedFolder<MediaItem>(
        directory: archiveFolder.appendingPathComponent(".info", isDirectory: true))

    private static func archivedInfoName(for archived: URL) -> String {
        archived.lastPathComponent + ".json"
    }

    private static func saveArchivedInfo(_ item: MediaItem, for archived: URL) {
        archivedInfos.save(item, as: archivedInfoName(for: archived))
    }

    static func archivedInfo(for archived: URL) -> MediaItem? {
        archivedInfos.value(archivedInfoName(for: archived))
    }

    static func loadArchivedInfo(for archived: URL) async -> MediaItem? {
        await archivedInfos.load(archivedInfoName(for: archived))
    }

    static func emptyArchive() throws {
        let fm = FileManager.default
        var firstError: Error?
        for item in listArchivedFiles() {
            do {
                try fm.removeItem(at: item.url)
                archivedInfos.remove(archivedInfoName(for: item.url))
            } catch {
                firstError = firstError ?? error
            }
        }
        if let firstError { throw firstError }
        archivedInfos.removeAll()
    }

    static func importAnyItem(from sourceURL: URL) async throws -> Int {
        let needsScope = sourceURL.startAccessingSecurityScopedResource()
        defer { if needsScope { sourceURL.stopAccessingSecurityScopedResource() } }

        let fm = FileManager.default
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: sourceURL.path, isDirectory: &isDir) else {
            throw ImportError.unreadable(sourceURL.lastPathComponent)
        }

        if isDir.boolValue {
            let folderName = importFolderName(sourceURL.lastPathComponent)
            let targetRoot = folder.appendingPathComponent(folderName, isDirectory: true)
            guard isLinkFree(targetRoot, under: folder) else { throw ImportError.unreadable(folderName) }
            try? fm.createDirectory(at: targetRoot, withIntermediateDirectories: true)
            let kinds: [URLResourceKey] = [.isRegularFileKey, .isSymbolicLinkKey]
            guard let enumerator = fm.enumerator(at: sourceURL, includingPropertiesForKeys: kinds, options: [.skipsHiddenFiles]) else {
                return 0
            }
            var count = 0
            let allURLs = enumerator.allObjects.compactMap { $0 as? URL }
            for fileURL in allURLs {
                let kind = try? fileURL.resourceValues(forKeys: Set(kinds))
                guard kind?.isRegularFile == true, kind?.isSymbolicLink != true else { continue }
                let ext = fileURL.pathExtension.lowercased()
                if ext == "zip" {
                    count += (try? extractZIPArchive(at: fileURL, into: targetRoot)) ?? 0
                } else if supportedExtensions.contains(ext) || lyricExtensions.contains(ext) {
                    let rel = DatabaseStore.pathComponents(of: fileURL.path, under: sourceURL.path)?
                        .joined(separator: "/") ?? fileURL.lastPathComponent
                    let wanted = targetRoot.appendingPathComponent(rel)
                    guard isLinkFree(wanted.deletingLastPathComponent(), under: targetRoot) else { continue }
                    try? fm.createDirectory(at: wanted.deletingLastPathComponent(), withIntermediateDirectories: true)
                    guard let dest = fm.importDestination(for: fileURL, in: wanted.deletingLastPathComponent()) else {
                        if supportedExtensions.contains(ext) { count += 1 }
                        continue
                    }
                    if (try? fm.copyItem(at: fileURL, to: dest)) != nil, supportedExtensions.contains(ext) {
                        count += 1
                    }
                }
            }
            return count
        }

        let ext = sourceURL.pathExtension.lowercased()
        if ext == "zip" {
            let subfolderName = importFolderName(sourceURL.deletingPathExtension().lastPathComponent)
            let destFolder = folder.appendingPathComponent(subfolderName, isDirectory: true)
            guard isLinkFree(destFolder, under: folder) else { throw ImportError.unreadable(sourceURL.lastPathComponent) }
            return try extractZIPArchive(at: sourceURL, into: destFolder)
        } else if supportedExtensions.contains(ext) {
            _ = try await importFile(from: sourceURL)
            return 1
        } else {
            throw ImportError.unsupportedFormat(sourceURL.lastPathComponent)
        }
    }

    static func importFolderName(_ raw: String) -> String {
        let name = OfflineDownloadManager.artistFolderName(raw)
        let isDataFile = ["json", "txt"].contains((name as NSString).pathExtension.lowercased())
            || AppDataRegistry.tracked.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
        return isDataFile ? name + "_" : name
    }

    static func extractZIPArchive(at zipURL: URL, into destinationFolder: URL) throws -> Int {
        let data = try Data(contentsOf: zipURL, options: .mappedIfSafe)
        let entries: [ZIPDirectory.Entry]
        do {
            entries = try ZIPDirectory.entries(in: data) { path in
                let ext = (path as NSString).pathExtension.lowercased()
                return supportedExtensions.contains(ext) || lyricExtensions.contains(ext) || imageExtensions.contains(ext)
            }
        } catch {
            throw ImportError.unreadable(zipURL.lastPathComponent)
        }
        let unpacked = entries.reduce(Int64(0)) { $0 + Int64($1.size) }
        let room = min(zipMaxTotalBytes, DiskSpace.free().map { $0 - zipFreeReserve } ?? zipMaxTotalBytes)
        guard unpacked <= room else { throw ImportError.unreadable(zipURL.lastPathComponent) }
        let fm = FileManager.default
        try fm.createDirectory(at: destinationFolder, withIntermediateDirectories: true)

        var extractedAudioCount = 0
        for entry in entries {
            let isAudio = supportedExtensions.contains((entry.path as NSString).pathExtension.lowercased())
            let outURL = destinationFolder.appendingPathComponent(entry.path)
            guard isLinkFree(outURL.deletingLastPathComponent(), under: destinationFolder) else { continue }
            try? fm.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)

            if entry.method == ZIPDirectory.storedMethod {
                guard writeImported(data.subdata(in: entry.data), to: outURL) else { throw ImportError.copyFailed }
                if isAudio { extractedAudioCount += 1 }
            } else if entry.method == ZIPDirectory.deflateMethod {
                var outBuffer = [UInt8](repeating: 0, count: entry.size)
                let decodedSize = data[entry.data].withUnsafeBytes { src -> Int in
                    guard let base = src.bindMemory(to: UInt8.self).baseAddress else { return 0 }
                    return compression_decode_buffer(
                        &outBuffer,
                        entry.size,
                        base,
                        entry.data.count,
                        nil,
                        COMPRESSION_ZLIB
                    )
                }
                guard decodedSize == entry.size else { continue }
                guard writeImported(Data(outBuffer), to: outURL) else { throw ImportError.copyFailed }
                if isAudio { extractedAudioCount += 1 }
            }
        }
        return extractedAudioCount
    }

    private static func isLinkFree(_ directory: URL, under root: URL) -> Bool {
        guard DatabaseStore.canonicalLocalPath(directory.path) != DatabaseStore.canonicalLocalPath(root.path) else { return true }
        guard let parts = DatabaseStore.pathComponents(of: directory.path, under: root.path) else { return false }
        var walked = root
        for part in parts {
            walked.appendPathComponent(part)
            guard let attributes = try? FileManager.default.attributesOfItem(atPath: walked.path) else { return true }
            if attributes[.type] as? FileAttributeType == .typeSymbolicLink { return false }
        }
        return true
    }

    private static func writeImported(_ data: Data, to wanted: URL) -> Bool {
        let fm = FileManager.default
        if fm.fileExists(atPath: wanted.path), (try? Data(contentsOf: wanted, options: .alwaysMapped)) == data { return true }
        do {
            try data.write(to: fm.unusedURL(for: wanted), options: .atomic)
            return true
        } catch {
            SavedFiles.report("import write failed \(wanted.lastPathComponent)",
                              "\(wanted.lastPathComponent) could not be saved: \(error.localizedDescription)")
            return false
        }
    }

    private static func releaseYear(from item: AVMetadataItem) async -> Int? {
        if let date = try? await item.load(.dateValue) {
            return Calendar(identifier: .gregorian).component(.year, from: date)
        }
        guard let string = try? await item.load(.stringValue) else { return nil }
        return releaseYear(fromString: string)
    }

    private static func leadingNumber(_ text: String?) -> Int? {
        text?.split(whereSeparator: { $0 == "/" || $0 == " " }).first.flatMap { Int($0) }
    }

    private static func releaseYear(fromString string: String?) -> Int? {
        guard let string else { return nil }
        let prefix = string.prefix(4)
        guard prefix.count == 4, prefix.allSatisfy(\.isNumber) else { return nil }
        return Int(prefix)
    }

    private static func number(from item: AVMetadataItem) async -> Int? {
        if let numberValue = try? await item.load(.numberValue) {
            return numberValue.intValue
        }
        if let string = try? await item.load(.stringValue) {
            if let value = leadingNumber(string) {
                return value
            }
        }
        // iTunes m4a packs trkn/disk as NSData (no string/number value):
        // 00 00 <track BE> <total BE> … — e.g. <0000000a 00140000> = 10/20.
        // (Apple docs + StackOverflow 10292913: dataValue is all you get.)
        if let data = try? await item.load(.dataValue), data.count >= 4 {
            let bytes = [UInt8](data)
            let value = Int(bytes[2]) << 8 | Int(bytes[3])
            if value > 0 {
                return value
            }
        }
        return nil
    }
}

extension FileManager {
    func unusedURL(for url: URL, alsoTaken: (URL) -> Bool = { _ in false }) -> URL {
        let folder = url.deletingLastPathComponent()
        let stem = url.deletingPathExtension().lastPathComponent
        let ext = url.pathExtension
        var candidate = url
        var n = 2
        while fileExists(atPath: candidate.path) || alsoTaken(candidate) {
            candidate = folder.appendingPathComponent(ext.isEmpty ? "\(stem) \(n)" : "\(stem) \(n).\(ext)")
            n += 1
        }
        return candidate
    }

    func importDestination(for source: URL, named name: String? = nil, in folder: URL) -> URL? {
        let wanted = folder.appendingPathComponent(name ?? source.lastPathComponent)
        guard fileExists(atPath: wanted.path) else { return wanted }
        if contentsEqual(atPath: source.path, andPath: wanted.path) { return nil }
        return unusedURL(for: wanted)
    }

    func copyReplacing(from source: URL, to destination: URL) throws {
        guard fileExists(atPath: destination.path) else {
            try copyItem(at: source, to: destination)
            return
        }
        let staging = destination.deletingLastPathComponent()
            .appendingPathComponent(".copy-\(UUID().uuidString)-\(destination.lastPathComponent)")
        do {
            try copyItem(at: source, to: staging)
            _ = try replaceItemAt(destination, withItemAt: staging)
        } catch {
            try? removeItem(at: staging)
            throw error
        }
    }
}

extension DatabaseStore.StoredEntry {
    var isFileBacked: Bool { item.localFileURL != nil }
}
