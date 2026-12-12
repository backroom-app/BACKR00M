import Foundation

enum LibrarySongSort: String, CaseIterable, Identifiable {
    case recent, title, artist, album
    var id: String { rawValue }
    var label: String {
        switch self {
        case .recent: return "Recently Added"
        case .title: return "Title"
        case .artist: return "Artist"
        case .album: return "Album"
        }
    }

    init(raw: String) {
        self = LibrarySongSort(rawValue: raw) ?? .recent
    }
}

struct LibraryArtistRow: Identifiable {
    let name: String
    let count: Int
    var id: String { name }
}

enum LibraryLists {
    static func songIDs(albumIDs: [String], tracks: (String) -> [String]?) -> [String] {
        albumIDs.flatMap { id in tracks(id) ?? [] }
    }

    static func newestFirst<Album>(_ albums: [Album], tracks: (Album) -> [MediaItem]) -> [Int] {
        let newest = albums.map { tracks($0).compactMap(\.dateAdded).max() ?? .distantPast }
        return albums.indices.sorted { newest[$0] != newest[$1] ? newest[$0] > newest[$1] : $0 < $1 }
    }

    static func artistRows(_ named: [String: [Int]]) -> [LibraryArtistRow] {
        named
            .map { LibraryArtistRow(name: $0.key, count: $0.value.count) }
            .sorted {
                if $0.count != $1.count { return $0.count > $1.count }
                return $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
    }

    static func ordered(_ all: [MediaItem], sort: LibrarySongSort,
                        albums: () -> [[String]]) -> [MediaItem] {
        switch sort {
        case .recent:
            return all.sorted {
                let l = $0.dateAdded ?? .distantPast
                let r = $1.dateAdded ?? .distantPast
                if l != r { return l > r }
                return $0.title.localizedStandardCompare($1.title) == .orderedAscending
            }
        case .title:
            return all.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case .artist:
            let place = albumPlace(albums())
            return all.sorted {
                let artist = $0.artistName.localizedStandardCompare($1.artistName)
                if artist != .orderedSame { return artist == .orderedAscending }
                return albumOrder($0, $1, place)
            }
        case .album:
            let place = albumPlace(albums())
            return all.sorted { albumOrder($0, $1, place) }
        }
    }

    static func albumPlace(_ albums: [[String]]) -> [String: Int] {
        var place: [String: Int] = [:]
        for (index, tracks) in albums.enumerated() {
            for track in tracks where place[track] == nil { place[track] = index }
        }
        return place
    }

    static func albumOrder(_ a: MediaItem, _ b: MediaItem, _ place: [String: Int]) -> Bool {
        let title = (a.albumTitle ?? "").localizedStandardCompare(b.albumTitle ?? "")
        if title != .orderedSame { return title == .orderedAscending }
        return (place[a.id] ?? 0, a.discNumber ?? 1, a.trackNumber ?? 9999)
            < (place[b.id] ?? 0, b.discNumber ?? 1, b.trackNumber ?? 9999)
    }
}
