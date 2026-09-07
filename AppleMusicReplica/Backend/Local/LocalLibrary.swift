import AVFoundation
import Foundation

/// Local file library. Files live in the app's Documents folder (what Files
/// shows as On My iPhone → Music). Metadata is read from each file's own tags
/// via AVFoundation — never guessed from filenames.
///
/// METADATA DATABASE: every launch reads `Library Database.json` first so the
/// UI shows the last known library instantly, then a background pass only
/// re-parses files that are NEW or whose modification timestamp CHANGED since
/// the database — untouched files reuse their cached metadata without a
/// single AVFoundation read. The database is plain JSON in Documents so the
/// user can inspect and repair it.
enum LocalLibrary {
    enum ImportError: Error {
        case unsupportedFormat(String)
        case copyFailed
        case unreadable(String)
    }

    static let supportedExtensions: Set<String> = [
        "mp3", "m4a", "aac", "wav", "flac", "aiff", "aif", "caf",
    ]

    /// What Files shows as the app's folder (On My iPhone → Music).
    static var folder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    /// The user-visible metadata database (also holds the search index input).
    static var databaseURL: URL {
        folder.appendingPathComponent("Library Database.json")
    }

    /// Extracted cover art, stored under Documents/Artwork so artwork URLs
    /// inside the database stay valid across launches.
    static var artworkFolder: URL {
        folder.appendingPathComponent("Artwork", isDirectory: true)
    }

    /// One persisted row: the parsed metadata plus the file's modification
    /// time, so unchanged files skip re-parsing.
    struct StoredEntry: Codable {
        let modified: TimeInterval
        let item: MediaItem
        /// Parser version that produced this row. Bump `databaseVersion`
        /// whenever tag reading changes so rows written by an older parser
        /// (or `nil` from before the field existed) are re-parsed even
        /// though their files' modification times haven't moved — otherwise
        /// a tag-parsing fix would never reach an existing library.
        let version: Int?
    }

    /// Bump when the tag parser or grouping logic changes (see StoredEntry.version).
    static let databaseVersion = 2

    // MARK: - Instant cached read (no parsing)

    /// Synchronously returns every track currently in the database — used at
    /// launch so the library shows up before the background scan finishes.
    static func cachedTracks() -> [MediaItem] {
        guard let data = try? Data(contentsOf: databaseURL),
              let entries = try? JSONDecoder().decode([StoredEntry].self, from: data) else {
            return []
        }
        return entries.map(\.item)
    }

    // MARK: - Incremental scan

    /// Recursively rescans the folder, but only parses audio files that are
    /// new or whose modification time changed since the database wrote them.
    /// Rewrites the database when anything changed. Called in the background
    /// after the cached library is already on screen.
    static func scanIncremental() async -> [MediaItem] {
        ensureVisibleFolder()

        // Synchronous enumerator pass (DirectoryEnumerator is unusable inside
        // async functions under Swift 6), then reuse/parse off the main
        // thread.
        let urls = audioFiles(in: folder)
        let oldEntries = loadEntries()

        var changed = false
        var byPath: [String: StoredEntry] = oldEntries
        var audioPaths = Set(urls.map(\.path))

        // 1) Drop database rows whose file no longer exists.
        for path in oldEntries.keys where !audioPaths.contains(path) {
            byPath.removeValue(forKey: path)
            changed = true
        }

        // 2) Parse only new or modified files.
        for url in urls {
            let path = url.path
            let modified = modificationDate(of: url)
            if let entry = oldEntries[path],
               entry.version == Self.databaseVersion,
               entry.modified == modified {
                continue // untouched + current parser → reuse cached metadata
            }
            guard let track = try? await track(for: url,
                                               fallbackTitle: url.deletingPathExtension().lastPathComponent) else {
                continue
            }
            byPath[path] = StoredEntry(modified: modified, item: track, version: Self.databaseVersion)
            changed = true
        }

        if changed || oldEntries.isEmpty {
            persist(entries: byPath)
        }
        return byPath.values.map(\.item)
    }

    private static func loadEntries() -> [String: StoredEntry] {
        guard let data = try? Data(contentsOf: databaseURL),
              let entries = try? JSONDecoder().decode([StoredEntry].self, from: data) else {
            return [:]
        }
        // Key by raw file path (matches the enumerator), not the prefixed id.
        return Dictionary(uniqueKeysWithValues: entries.compactMap { entry in
            if case .localFile(let url) = entry.item.source {
                return (url.path, entry)
            }
            return nil
        })
    }

    private static func persist(entries: [String: StoredEntry]) {
        let sorted = entries.values.sorted { $0.item.id < $1.item.id }
        let data = try? JSONEncoder().encode(sorted)
        try? data?.write(to: databaseURL, options: .atomic)
    }

    private static func modificationDate(of url: URL) -> TimeInterval {
        let values = try? url.resourceValues(forKeys: [.contentModificationDateKey])
        return values?.contentModificationDate?.timeIntervalSinceReferenceDate ?? 0
    }

    // MARK: - Database maintenance (Settings)

    private static func filePath(of item: MediaItem) -> String? {
        if case .localFile(let url) = item.source { return url.path }
        return nil
    }

    /// Cached entries whose audio file no longer exists on disk.
    static func missingTracks() -> [MediaItem] {
        cachedTracks().filter { item in
            guard let path = filePath(of: item) else { return true }
            return !FileManager.default.fileExists(atPath: path)
        }
    }

    /// Remove specific cached entries (by MediaItem id) from the database.
    static func deleteFromDatabase(itemIDs: Set<String>) {
        guard !itemIDs.isEmpty else { return }
        var entries = loadEntries()
        entries = entries.filter { _, entry in !itemIDs.contains(entry.item.id) }
        persist(entries: entries)
    }

    /// Drop the database and extracted artwork entirely — the next forced scan
    /// re-parses every file's tags and re-extracts cover art from scratch
    /// (used by Settings → Regenerate Database).
    static func regenerateDatabase() {
        let fm = FileManager.default
        try? fm.removeItem(at: databaseURL)
        try? fm.removeItem(at: artworkFolder)
    }

    // MARK: - Folder visibility

    /// Files hides the app's Documents folder entirely while it is empty, so
    /// seeding this marker at launch is what makes "Music" show up under
    /// On My iPhone. The Artwork subfolder is also created here (not lazily
    /// on first cover extraction) so the album-art cache is always visible.
    static func ensureVisibleFolder() {
        let fm = FileManager.default
        try? fm.createDirectory(at: artworkFolder, withIntermediateDirectories: true)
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

    // MARK: - Import

    /// Copy a picked/dropped file into the sandbox and parse its tags.
    @discardableResult
    static func importFile(from sourceURL: URL) async throws -> MediaItem {
        let ext = sourceURL.pathExtension.lowercased()
        guard supportedExtensions.contains(ext) else {
            throw ImportError.unsupportedFormat(sourceURL.lastPathComponent)
        }

        let needsScope = sourceURL.startAccessingSecurityScopedResource()
        defer { if needsScope { sourceURL.stopAccessingSecurityScopedResource() } }

        let destination = folder.appendingPathComponent(sourceURL.lastPathComponent)
        if sourceURL != destination {
            if FileManager.default.fileExists(atPath: destination.path) {
                try? FileManager.default.removeItem(at: destination) // re-import = replace
            }
            do {
                try FileManager.default.copyItem(at: sourceURL, to: destination)
            } catch {
                throw ImportError.copyFailed
            }
        }
        return try await track(for: destination,
                               fallbackTitle: sourceURL.deletingPathExtension().lastPathComponent)
    }

    /// Recursively list supported audio files under a folder (synchronous:
    /// `DirectoryEnumerator` is unusable inside async functions under
    /// Swift 6 strict concurrency).
    private static func audioFiles(in folder: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: folder,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return [] }
        var urls: [URL] = []
        for case let url as URL in enumerator
        where supportedExtensions.contains(url.pathExtension.lowercased()) {
            urls.append(url)
        }
        return urls
    }

    // MARK: - Tag reading

    static func track(for url: URL, fallbackTitle: String) async throws -> MediaItem {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds

        // Common metadata (works across m4a/mp3/flac).
        var title: String?
        var artist: String?
        var album: String?
        var artworkData: Data?
        let common = try await asset.load(.commonMetadata)
        for item in common {
            guard let key = item.commonKey else { continue }
            switch key {
            case .commonKeyTitle: title = try await item.load(.stringValue)
            case .commonKeyArtist: artist = try await item.load(.stringValue)
            case .commonKeyAlbumName: album = try await item.load(.stringValue)
            case .commonKeyArtwork: artworkData = try await item.load(.dataValue)
            default: break
            }
        }

        // Format-specific keys: album artist, track & disc numbers. ID3 files
        // (mp3) expose them under .id3Metadata, m4a under .iTunesMetadata —
        // scan both and keep the first value found. The identifier schemes
        // differ per format and don't map to the common keys:
        //   mp3 ID3:   TRCK (track), TPOS (disc)            → "id3/trck", "id3/tpos"
        //   m4a AAC:   trkn / disk 4CCs                     → "itsk/trkn", "itsk/disk"
        //   FLAC/ogg:  Vorbis comments TRACKNUMBER/DISCNUMBER
        // Match on all of them (lowercased substring) — a matcher written for
        // one format silently misses the others ("disk" is not "disc", and
        // ID3's keys aren't the full words).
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
                || identifier.contains("disc") { // "discnumber" (vorbis) etc.
                discNumber = await number(from: item)
            }
        }

        // Cache artwork to a file so domain MediaItems can carry a plain URL.
        var artworkURL: URL?
        if let artworkData {
            try? FileManager.default.createDirectory(
                at: artworkFolder, withIntermediateDirectories: true
            )
            let isPNG = artworkData.starts(with: [0x89, 0x50, 0x4E, 0x47])
            let file = artworkFolder.appendingPathComponent(
                "\(hash(of: url.path)).\(isPNG ? "png" : "jpg")")
            if !FileManager.default.fileExists(atPath: file.path) {
                try? artworkData.write(to: file, options: .atomic)
            }
            artworkURL = file
        }

        return MediaItem(
            id: "local.\(url.path)",
            title: trimmed(title) ?? fallbackTitle,
            artistName: trimmed(artist) ?? "",
            albumTitle: trimmed(album),
            albumArtistName: trimmed(albumArtist),
            duration: duration.isFinite ? duration : nil,
            artworkURL: artworkURL,
            source: .localFile(fileURL: url),
            discNumber: discNumber,
            trackNumber: trackNumber
        )
    }

    private static func number(from item: AVMetadataItem) async -> Int? {
        if let numberValue = try? await item.load(.numberValue) {
            return numberValue.intValue
        }
        if let string = try? await item.load(.stringValue) {
            // "1/19", "1 of 2", "05", or a raw description like "<0000000a ...>"
            let first = string.split(whereSeparator: { $0 == "/" || $0 == " " }).first
            if let value = first.flatMap({ Int($0) }) {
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

    private static func trimmed(_ value: String?) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed?.isEmpty ?? true) ? nil : trimmed
    }

    private static func hash(of string: String) -> String {
        var hasher = Hasher()
        hasher.combine(string)
        return String(hasher.finalize(), radix: 36)
    }
}
