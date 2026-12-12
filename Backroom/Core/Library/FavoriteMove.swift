import Foundation

enum FavoriteMove {
    struct Favorites: Equatable, Sendable {
        var keys: Set<String>
        var order: [String]
    }

    static func downloaded(_ favorites: Favorites, streamIDs: [String], as localID: String) -> Favorites {
        favorites
    }

    static func copy(of item: MediaItem, at file: URL) -> MediaItem {
        var copy = item
        copy.id = SongKey.localID(path: file.path)
        copy.source = .localFile(fileURL: file)
        return copy
    }
}
