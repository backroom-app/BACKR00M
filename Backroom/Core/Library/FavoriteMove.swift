import Foundation

enum FavoriteMove {
    struct Favorites: Equatable, Sendable {
        var keys: Set<String>
        var order: [String]
    }

    static func downloaded(_ favorites: Favorites, streamIDs: [String], as localID: String) -> Favorites {
        let moving = Set(streamIDs.map(SongKey.stable))
        guard !favorites.keys.isDisjoint(with: moving) else { return favorites }
        let local = SongKey.stable(localID)
        var keys = favorites.keys.subtracting(moving)
        keys.insert(local)
        var order: [String] = []
        var placed = false
        for id in favorites.order {
            let key = SongKey.stable(id)
            guard key == local || moving.contains(key) else {
                order.append(id)
                continue
            }
            if !placed { order.append(localID) }
            placed = true
        }
        return Favorites(keys: keys, order: order)
    }

    static func copy(of item: MediaItem, at file: URL) -> MediaItem {
        var copy = item
        copy.id = SongKey.localID(path: file.path)
        copy.source = .localFile(fileURL: file)
        return copy
    }
}
