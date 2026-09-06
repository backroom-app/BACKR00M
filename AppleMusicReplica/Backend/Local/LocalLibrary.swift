import AVFoundation
import Foundation

/// Local file library. Files are *copied* into the app sandbox on import
/// (mirrors Carmina's `DeviceLibrary` approach) so later access needs no
/// security-scoped bookmarks. Tag metadata comes from ID3/Vorbis via
/// AVFoundation — never guessed from filenames (Last.fm forbids that).
enum LocalLibrary {
    enum ImportError: Error {
        case unsupportedFormat(String)
        case copyFailed
    }

    static let supportedExtensions: Set<String> = [
        "mp3", "m4a", "aac", "wav", "flac", "aiff", "aif", "caf",
    ]

    static var folder: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("Music", isDirectory: true)
    }

    // MARK: - Import

    @discardableResult
    static func importFile(from sourceURL: URL) async throws -> MediaItem {
        let ext = sourceURL.pathExtension.lowercased()
        guard supportedExtensions.contains(ext) else {
            throw ImportError.unsupportedFormat(sourceURL.lastPathComponent)
        }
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

    /// Rescan the music folder — picks up files added while the app was closed.
    static func scan() async -> [MediaItem] {
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: nil
        ) else { return [] }
        var result: [MediaItem] = []
        for url in files where supportedExtensions.contains(url.pathExtension.lowercased()) {
            if let track = try? await track(for: url, fallbackTitle: url.deletingPathExtension().lastPathComponent) {
                result.append(track)
            }
        }
        return result.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    // MARK: - Tag reading

    static func track(for url: URL, fallbackTitle: String) async throws -> MediaItem {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds

        var title: String?
        var artist: String?
        var album: String?
        let metadata = try await asset.load(.commonMetadata)
        for item in metadata {
            guard let key = item.commonKey else { continue }
            switch key {
            case .commonKeyTitle:
                title = try await item.load(.stringValue)
            case .commonKeyArtist:
                artist = try await item.load(.stringValue)
            case .commonKeyAlbumName:
                album = try await item.load(.stringValue)
            default:
                break
            }
        }

        return MediaItem(
            id: "local.\(url.path)",
            title: title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? fallbackTitle,
            artistName: artist?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
            albumTitle: album?.trimmingCharacters(in: .whitespacesAndNewlines),
            albumArtistName: nil,
            duration: duration.isFinite ? duration : nil,
            artworkURL: nil,
            source: .localFile(fileURL: url)
        )
    }
}
