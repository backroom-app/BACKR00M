import Combine
import Foundation

/// Instant search over the local library.
///
/// The database is REGENERATED from scratch on every app launch (each
/// `MediaLibrary.refresh` — which warmUp triggers at startup — rebuilds it
/// from the freshly scanned folder). The in-memory copy serves queries, and a
/// lightweight JSON snapshot is written to Caches on every rebuild so the
/// on-disk database is always current with the last scan. Filtering runs in
/// memory, so results arrive instantly as the user types.
@MainActor
final class LocalSearchIndex: ObservableObject {
    static let shared = LocalSearchIndex()

    @Published private(set) var songs: [MediaItem] = []
    @Published private(set) var albums: [LocalAlbum] = []

    private init() {}

    /// Full regeneration — called after every library scan.
    func rebuild(albums newAlbums: [LocalAlbum]) {
        albums = newAlbums
        songs = newAlbums.flatMap(\.tracks)
        writeSnapshot()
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

    // MARK: - Snapshot

    /// Stored in the app's Documents folder (the folder shown in Files under
    /// On My iPhone → Music) so users can inspect and even repair the
    /// database when tags are wrong.
    private var snapshotURL: URL {
        LocalLibrary.folder.appendingPathComponent("Library Search Database.json")
    }

    private func writeSnapshot() {
        let records = songs.map { item -> SnapshotRecord in
            SnapshotRecord(
                id: item.id,
                title: item.title,
                artist: item.artistName,
                album: item.albumTitle ?? "",
                duration: item.duration ?? 0
            )
        }
        let data = try? JSONEncoder().encode(records)
        try? data?.write(to: snapshotURL, options: .atomic)
    }
}

/// Lightweight on-disk mirror of the searchable index.
private struct SnapshotRecord: Codable {
    let id: String
    let title: String
    let artist: String
    let album: String
    let duration: TimeInterval
}
