import Combine
import Foundation

/// Instant in-memory search over the local library.
///
/// The persistent metadata lives in ONE user-visible database —
/// `Documents/Library Database.json` (owned by DatabaseStore, rebuilt
/// incrementally by LibraryScanner). This index is the in-memory projection of it, refreshed by
/// `MediaLibrary.refresh` the moment cached albums appear at launch and again
/// when the incremental scan finishes. Filtering is pure in-memory, so
/// results arrive instantly as the user types.
@MainActor
final class LocalSearchIndex: ObservableObject {
    static let shared = LocalSearchIndex()

    @Published private(set) var songs: [MediaItem] = [] {
        didSet { songsVersion += 1 }
    }
    private(set) var songsVersion = 0
    @Published private(set) var albums: [LocalAlbum] = []

    private init() {}

    /// Refresh the projection — called whenever the library album set changes.
    func rebuild(albums newAlbums: [LocalAlbum]) {
        albums = newAlbums
        songs = newAlbums.flatMap(\.tracks)
    }

    func search(_ raw: String) -> (songs: [MediaItem], albums: [LocalAlbum]) {
        let query = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return (songs, albums) }
        func matches(_ value: String) -> Bool { value.lowercased().contains(query) }
        let songHits = songs.filter {
            matches($0.title) || matches($0.artistName) || matches($0.albumTitle ?? "")
        }
        let albumHits = albums.filter {
            matches($0.title) || matches($0.artistName)
        }
        return (songHits, albumHits)
    }
}
