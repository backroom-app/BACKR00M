import Combine
import Foundation

@MainActor
final class LocalSearchIndex: ObservableObject {
    static let shared = LocalSearchIndex(following: MediaLibrary.shared.$albums)

    @Published private(set) var songs: [MediaItem] = []
    @Published private(set) var albums: [LocalAlbum] = []

    private var feed: AnyCancellable?

    init<Albums: Publisher>(following albums: Albums) where Albums.Output == [LocalAlbum], Albums.Failure == Never {
        feed = albums.sink { [weak self] newAlbums in
            MainActor.assumeIsolated { self?.rebuild(albums: newAlbums) }
        }
    }

    private func rebuild(albums newAlbums: [LocalAlbum]) {
        albums = newAlbums
        songs = newAlbums.flatMap(\.tracks)
    }

    func search(_ raw: String) -> (songs: [MediaItem], albums: [LocalAlbum]) {
        Self.hits(raw, songs: songs, albums: albums)
    }

    nonisolated static func hits(_ raw: String, songs: [MediaItem], albums: [LocalAlbum]) -> (songs: [MediaItem], albums: [LocalAlbum]) {
        let query = raw.searchFolded
        guard !query.isEmpty else { return (songs, albums) }
        func matches(_ value: String) -> Bool { value.searchFolded.contains(query) }
        let songHits = songs.filter {
            matches($0.title) || matches($0.artistName) || matches($0.albumTitle ?? "")
        }
        let albumHits = albums.filter {
            matches($0.title) || matches($0.artistName)
        }
        return (songHits, albumHits)
    }
}
