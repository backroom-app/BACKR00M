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
///
/// The scan NEVER mutates what the UI is showing: it reports what it found
/// (added / re-tagged / removed counts) and the caller decides — normally
/// that means persisting the refreshed database and asking the user to
/// restart, so a session always shows one consistent snapshot.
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
    }

    /// What one incremental scan pass found, so the UI can decide whether to
    /// prompt for a restart (files added or re-tagged by another app) without
    /// churning what is already on screen.
    struct ScanOutcome {
        let tracks: [MediaItem]
        /// Files parsed that were not in the database before.
        let added: Int
        /// Existing files re-parsed because their modification time changed
        /// (their tags/art may have been edited in another app).
        let changed: Int
        /// Database rows dropped because the audio file no longer exists.
        let removed: Int

        /// Changes the user actually cares about seeing: a restart prompt is
        /// shown only for these. Silent file deletions update the database
        /// but never prompt.
        var restartWorthy: Bool { added > 0 || changed > 0 }
    }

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
    static func scanIncremental() async -> ScanOutcome {
        ensureVisibleFolder()

        // Synchronous enumerator pass (DirectoryEnumerator is unusable inside
        // async functions under Swift 6), then reuse/parse off the main
        // thread.
        let urls = audioFiles(in: folder)
        let oldEntries = loadEntries()

        var byPath: [String: StoredEntry] = oldEntries
        let audioPaths = Set(urls.map(\.path))
        var removed = 0

        // 1) Drop database rows whose file no longer exists.
        for path in oldEntries.keys where !audioPaths.contains(path) {
            byPath.removeValue(forKey: path)
            removed += 1
        }

        // 2) Parse only new or modified files.
        var added = 0
        var changed = 0
        for url in urls {
            let path = url.path
            let modified = modificationDate(of: url)
            if let entry = oldEntries[path], entry.modified == modified {
                continue // untouched → reuse cached metadata
            }
            guard let track = try? await track(for: url,
                                               fallbackTitle: url.deletingPathExtension().lastPathComponent) else {
                continue // unreadable — leave the previous row alone
            }
            if oldEntries[path] == nil {
                added += 1
            } else {
                changed += 1
            }
            byPath[path] = StoredEntry(modified: modified, item: track)
        }

        if added > 0 || changed > 0 || removed > 0 || oldEntries.isEmpty {
            persist(entries: byPath)
        }
        return ScanOutcome(
            tracks: byPath.values.map(\.item),
            added: added,
            changed: changed,
            removed: removed
        )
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
        // scan both and keep the first value found.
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
            if trackNumber == nil, identifier.contains("tracknumber") || identifier.contains("trkn") {
                trackNumber = await number(from: item)
            }
            if discNumber == nil, identifier.contains("disc") {
                discNumber = await number(from: item)
            }
        }

        // Cache artwork to a file so domain MediaItems can carry a plain URL.
        // The filename hashes the FULL path with a stable (non-random) hash,
        // so re-parsing the same file reuses the same cover file — a re-tag
        // overwrites it in place and the URL in the database never goes stale.
        var artworkURL: URL?
        if let artworkData {
            try? FileManager.default.createDirectory(
                at: artworkFolder, withIntermediateDirectories: true
            )
            let isPNG = artworkData.starts(with: [0x89, 0x50, 0x4E, 0x47])
            let file = artworkFolder.appendingPathComponent(
                "\(stableHash(of: url.path)).\(isPNG ? "png" : "jpg")")
            if (try? Data(contentsOf: file)) != artworkData {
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
        if let string = try? await item.load(.stringValue),
           let first = string.split(separator: "/").first,
           let value = Int(first.trimmingCharacters(in: .whitespaces)) {
            return value
        }
        return nil
    }

    private static func trimmed(_ value: String?) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed?.isEmpty ?? true) ? nil : trimmed
    }

    /// FNV-1a 64-bit — unlike `Hasher`, the result is identical on every
    /// launch, which is what keeps artwork file names (and the URLs stored in
    /// the database) stable across sessions.
    private static func stableHash(of string: String) -> String {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in string.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return String(hash, radix: 16)
    }
}
