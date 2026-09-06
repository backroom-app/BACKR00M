import Combine
import Foundation

/// An album as shown in the UI: local tracks grouped by their album tag.
struct LocalAlbum: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    /// Album artist when the tags agree on one; "Various Artists" for
    /// compilations (many distinct track artists, no album artist).
    let artistName: String
    let artworkURL: URL?
    /// Sorted by disc/track number (falling back to title).
    let tracks: [MediaItem]

    var duration: TimeInterval {
        tracks.reduce(0) { $0 + ($1.duration ?? 0) }
    }
}

/// Owns the "albums" view of the local library. Kept deliberately dumb: it
/// scans the sandbox music folder and regroups; every write path goes through
/// `LocalLibrary` (import) or the Files app (drop).
@MainActor
final class MediaLibrary: ObservableObject {
    static let shared = MediaLibrary()

    @Published private(set) var albums: [LocalAlbum] = []
    @Published private(set) var isScanning = false
    @Published private(set) var lastImportError: String?

    private init() {
        // Make the Files-app folder visible even before any music is imported
        // (see LocalLibrary.ensureVisibleFolder).
        LocalLibrary.ensureVisibleFolder()
    }

    /// Re-scan the folder and regroup albums. Cheap enough to run on appear
    /// and after every import; fine for a placeholder UI.
    func refresh() async {
        isScanning = true
        defer { isScanning = false }
        let tracks = await LocalLibrary.scan()
        albums = Self.group(intoAlbums: tracks)
        // Keep the instant-search database in lockstep with every scan
        // (regenerated from scratch on every launch via warmUp).
        LocalSearchIndex.shared.rebuild(albums: albums)
        print("[MediaLibrary] scan finished: \(tracks.count) track(s) -> \(albums.count) album(s)")
    }

    /// Import one or more picked/dropped audio files, then refresh.
    func importFiles(at urls: [URL]) async {
        var failed = 0
        for url in urls {
            do {
                _ = try await LocalLibrary.importFile(from: url)
            } catch {
                failed += 1
            }
        }
        lastImportError = failed > 0
            ? "\(failed) of \(urls.count) file(s) could not be imported"
            : nil
        await refresh()
    }

    /// Files dropped *from within the app's own music folder* (e.g. local
    /// re-arrangement) are already imported — just rescan.
    func rescanIfNeeded(urls: [URL]) async {
        await refresh()
    }

    // MARK: - Grouping

    static func group(intoAlbums tracks: [MediaItem]) -> [LocalAlbum] {
        let grouped = Dictionary(grouping: tracks) {
            ($0.albumTitle ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        }
        return grouped.values.map { albumTracks in
            let title = albumTracks.compactMap(\.albumTitle).first ?? "Unknown Album"
            let albumArtist = Set(albumTracks.compactMap(\.albumArtistName))
            let trackArtists = Set(albumTracks.map(\.artistName).filter { !$0.isEmpty })
            let artistName: String
            if albumArtist.count == 1, let artist = albumArtist.first {
                artistName = artist
            } else if trackArtists.count == 1, let artist = trackArtists.first {
                artistName = artist
            } else {
                artistName = "Various Artists"
            }
            let sorted = albumTracks.sorted {
                if $0.discNumber != $1.discNumber {
                    return ($0.discNumber ?? 1) < ($1.discNumber ?? 1)
                }
                if $0.trackNumber != $1.trackNumber,
                   let a = $0.trackNumber, let b = $1.trackNumber {
                    return a < b
                }
                return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }
            return LocalAlbum(
                id: "album.\(title.lowercased())",
                title: title,
                artistName: artistName,
                artworkURL: sorted.compactMap(\.artworkURL).first,
                tracks: sorted
            )
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}
