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
        guard !query.isEmpty else { return raw.tagFolded.isEmpty ? (songs, albums) : ([], []) }
        func matches(_ value: String) -> Bool { value.searchFolded.contains(query) }
        let songHits = songs.filter {
            matches($0.title) || matches($0.artistName) || matches($0.albumTitle ?? "")
        }
        let albumHits = albums.filter {
            matches($0.title) || matches($0.artistName)
        }
        return (songHits, albumHits)
    }

    enum Hit: Identifiable {
        case album(LocalAlbum)
        case song(MediaItem)

        var id: String {
            switch self {
            case .album(let album): "album \(album.id)"
            case .song(let song): "song \(song.id)"
            }
        }
    }

    /// Albums and songs in one list, best match first: a title equal to the
    /// query, then one starting with it, then one containing it, then an
    /// artist or album match. Albums go first among equal matches.
    nonisolated static func combined(_ raw: String, songs: [MediaItem], albums: [LocalAlbum]) -> [Hit] {
        let query = raw.searchFolded
        func score(title: String, others: [String]) -> Int {
            let folded = title.searchFolded
            if folded == query { return 0 }
            if folded.hasPrefix(query) { return 1 }
            if folded.contains(query) { return 2 }
            if others.contains(where: { $0.searchFolded.hasPrefix(query) }) { return 3 }
            return 4
        }
        let ranked = albums.map { (score(title: $0.title, others: [$0.artistName]) * 2, Hit.album($0)) }
            + songs.map { (score(title: $0.title, others: [$0.artistName, $0.albumTitle ?? ""]) * 2 + 1, Hit.song($0)) }
        return ranked.enumerated()
            .sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }
            .map(\.element.1)
    }
}
