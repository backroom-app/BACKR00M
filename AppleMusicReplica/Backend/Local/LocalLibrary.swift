import AVFoundation
import Foundation

/// Local file library. Files are *copied* into the app sandbox on import
/// (mirrors Carmina's `DeviceLibrary` approach) so later access needs no
/// security-scoped bookmarks. Metadata comes from the file's own tags via
/// AVFoundation — never guessed from filenames (Last.fm forbids that).
///
/// The library folder IS the app's Documents root, i.e. the folder the user
/// sees in Files → On My iPhone → "Music". Important iOS quirk: that folder
/// only materialises once Documents contains at least one item, so the app
/// seeds a marker file ("Add music here.txt") at launch — see
/// `ensureVisibleFolder()`. Artwork goes to Caches, NOT Documents, so the
/// visible folder stays clean.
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

    /// Extracted cover art cache. Kept OUT of Documents so the folder the
    /// user drops files into only ever shows audio + the marker file. If the
    /// system evicts Caches, the next scan re-extracts from the file tags.
    static var artworkFolder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Artwork", isDirectory: true)
    }

    /// Files hides the app's Documents folder entirely while it is empty, so
    /// seeding this marker at launch is what makes "Music" show up under
    /// On My iPhone. (Confirmed against iOS behavior reports: the folder
    /// appears once Documents has content and vanishes again if emptied.)
    static func ensureVisibleFolder() {
        let fm = FileManager.default
        let marker = folder.appendingPathComponent("Add music here.txt")
        guard !fm.fileExists(atPath: marker.path) else { return }
        let text = """
        Add music to Music

        Drag audio files (mp3, m4a, aac, wav, flac, aiff) into this folder.
        They appear in the app's Library tab automatically.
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

        // Files from the Files app / drag & drop are security-scoped: ask for
        // read access for the duration of the copy.
        let needsScope = sourceURL.startAccessingSecurityScopedResource()
        defer { if needsScope { sourceURL.stopAccessingSecurityScopedResource() } }

        try FileManager.default.createDirectory(
            at: folder, withIntermediateDirectories: true
        )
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

    /// Rescan the folder recursively — users organise audio into their own
    /// subfolders inside the app's Documents (by artist/album, etc.), so the
    /// scan walks every level. Also (re)seeds the marker that keeps the
    /// folder visible.
    static func scan() async -> [MediaItem] {
        ensureVisibleFolder()
        // DirectoryEnumerator must not be touched from async contexts at all
        // (Swift 6), so collect the file list in a synchronous helper first.
        var result: [MediaItem] = []
        for url in audioFiles(in: folder) {
            if let track = try? await track(for: url,
                                            fallbackTitle: url.deletingPathExtension().lastPathComponent) {
                result.append(track)
            }
        }
        return result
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

        // Format-specific keys: album artist, track & disc numbers.
        var albumArtist: String?
        var trackNumber: Int?
        var discNumber: Int?
        let itunes = try await asset.loadMetadata(for: .iTunesMetadata)
        let id3 = try await asset.loadMetadata(for: .id3Metadata)
        for item in itunes {
            guard let identifier = item.identifier else { continue }
            switch identifier {
            case AVMetadataIdentifier.iTunesMetadataAlbumArtist:
                albumArtist = try await item.load(.stringValue)
            case AVMetadataIdentifier.iTunesMetadataTrackNumber:
                trackNumber = await number(from: item)
            case AVMetadataIdentifier.iTunesMetadataDiscNumber:
                discNumber = await number(from: item)
            default: break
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

    private static func hash(of string: String) -> String {
        var hasher = Hasher()
        hasher.combine(string)
        return String(hasher.finalize(), radix: 36)
    }
}
