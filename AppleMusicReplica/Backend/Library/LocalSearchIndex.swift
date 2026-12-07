import Combine
import Foundation

@MainActor
final class LocalSearchIndex: ObservableObject {
    static let shared = LocalSearchIndex(following: MediaLibrary.shared.$albums)

    typealias Hit = LibrarySearch.Hit

    @Published private(set) var songs: [MediaItem] = []
    @Published private(set) var albums: [LocalAlbum] = []

    private var feed: AnyCancellable?
    private var folds: LibrarySearch?

    init<Albums: Publisher>(following albums: Albums) where Albums.Output == [LocalAlbum], Albums.Failure == Never {
        feed = albums.sink { [weak self] newAlbums in
            MainActor.assumeIsolated { self?.rebuild(albums: newAlbums) }
        }
    }

    private func rebuild(albums newAlbums: [LocalAlbum]) {
        albums = newAlbums
        songs = newAlbums.flatMap(\.tracks)
        folds = nil
    }

    private func folded() -> LibrarySearch {
        if let folds { return folds }
        let built = LibrarySearch(songs: songs, albums: albums)
        folds = built
        return built
    }

    func search(_ raw: String) -> (songs: [MediaItem], albums: [LocalAlbum]) {
        folded().hits(raw)
    }

    func ranked(_ raw: String) -> [Hit] {
        folded().ranked(raw)
    }

    nonisolated static func hits(_ raw: String, songs: [MediaItem], albums: [LocalAlbum]) -> (songs: [MediaItem], albums: [LocalAlbum]) {
        LibrarySearch(songs: songs, albums: albums).hits(raw)
    }
}

struct LibrarySearch: Sendable {
    enum Hit: Identifiable, Sendable {
        case album(LocalAlbum)
        case song(MediaItem)

        var id: String {
            switch self {
            case .album(let album): "album \(album.id)"
            case .song(let song): "song \(song.id)"
            }
        }
    }

    private struct Song: Sendable {
        let item: MediaItem
        let title: String
        let artist: String
        let album: String

        func matches(_ query: String) -> Bool {
            title.contains(query) || artist.contains(query) || album.contains(query)
        }
    }

    private struct Album: Sendable {
        let item: LocalAlbum
        let title: String
        let artist: String

        func matches(_ query: String) -> Bool {
            title.contains(query) || artist.contains(query)
        }
    }

    private let songs: [Song]
    private let albums: [Album]

    init(songs: [MediaItem], albums: [LocalAlbum]) {
        self.songs = songs.map {
            Song(item: $0, title: $0.title.searchFolded, artist: $0.artistName.searchFolded,
                 album: ($0.albumTitle ?? "").searchFolded)
        }
        self.albums = albums.map { Album(item: $0, title: $0.title.searchFolded, artist: $0.artistName.searchFolded) }
    }

    private func matched(_ raw: String) -> (query: String, songs: [Song], albums: [Album]) {
        let query = raw.searchFolded
        guard !query.isEmpty else { return raw.tagFolded.isEmpty ? (query, songs, albums) : (query, [], []) }
        return (query, songs.filter { $0.matches(query) }, albums.filter { $0.matches(query) })
    }

    func hits(_ raw: String) -> (songs: [MediaItem], albums: [LocalAlbum]) {
        let found = matched(raw)
        return (found.songs.map(\.item), found.albums.map(\.item))
    }

    /// Albums and songs in one list, best match first: a title equal to the
    /// query, then one starting with it, then one containing it, then an
    /// artist or album match. Albums go first among equal matches.
    func ranked(_ raw: String) -> [Hit] {
        let found = matched(raw)
        let query = found.query
        func score(title: String, others: [String]) -> Int {
            if title == query { return 0 }
            if title.hasPrefix(query) { return 1 }
            if title.contains(query) { return 2 }
            if others.contains(where: { $0.hasPrefix(query) }) { return 3 }
            return 4
        }
        let ranked = found.albums.map { (score(title: $0.title, others: [$0.artist]) * 2, Hit.album($0.item)) }
            + found.songs.map { (score(title: $0.title, others: [$0.artist, $0.album]) * 2 + 1, Hit.song($0.item)) }
        return ranked.enumerated()
            .sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }
            .map(\.element.1)
    }
}
