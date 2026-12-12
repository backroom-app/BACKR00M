import Combine
import Foundation

extension FavoritesFile {
    static let format = SavedFileFormat<Set<String>>(
        encode: { try FavoritesFile.encode(keys: $0) },
        decode: { data in
            guard let keys = FavoritesFile.decode(data) else { throw SavedFileUnreadable() }
            return keys
        })
}

@MainActor
final class FavoritesStore: ObservableObject {
    static let shared = FavoritesStore()

    @Published private(set) var songIDs: Set<String> = []
    @Published private(set) var storedItems: [MediaItem] = []
    private var shownItems: [String: MediaItem] = [:]

    private static let defaultsKey = "favorites.songs.v1"
    private static let itemsKey = "favorites.items.v1"

    private static let file = SavedFile<Set<String>>(FavoritesFile.name, format: FavoritesFile.format)
    private static let itemsFile = SavedFile<[MediaItem]>("Favorite Items.json", format: .json)

    private init() {
        if let keys = Self.file.value {
            songIDs = Set(keys.map(Self.stableKey))
        } else {
            let old = FileDefaults.shared.stringArray(forKey: Self.defaultsKey)
            songIDs = Set((old ?? []).map(Self.stableKey))
            Self.file.save(songIDs)
            #if DEBUG
            SavedMoveLog.log(Self.defaultsKey, FavoritesFile.name, ok: old != nil)
            #endif
        }
        FileDefaults.shared.removeObject(forKey: Self.defaultsKey)
        let items = Self.loadStoredItems(itemsKey: Self.itemsKey)
        storedItems = Self.restoredItems(items)
        if storedItems != items { Self.itemsFile.save(storedItems) }
        LibraryMirrors.watch(self)
    }

    static func loadStoredItems(itemsKey: String, file: SavedFile<[MediaItem]> = itemsFile,
                                defaults: FileDefaults = .shared) -> [MediaItem] {
        if let items = file.value { return items }
        guard let data = defaults.data(forKey: itemsKey),
              let items = try? JSONDecoder().decode([MediaItem].self, from: data) else {
            #if DEBUG
            SavedMoveLog.log(itemsKey, file.url.lastPathComponent, ok: false)
            #endif
            return []
        }
        #if DEBUG
        SavedMoveLog.log(itemsKey, file.url.lastPathComponent, ok: true)
        #endif
        file.save(items)
        defaults.removeObject(forKey: itemsKey)
        return items
    }

    nonisolated static func stableKey(_ id: String) -> String {
        let prefix = "local."
        guard id.hasPrefix(prefix) else { return id }
        return prefix + DatabaseStore.canonicalOverrideKey(String(id.dropFirst(prefix.count)))
    }

    nonisolated static func restoredItems(_ items: [MediaItem]) -> [MediaItem] {
        let documents = DatabaseStore.folder.path
        var result: [MediaItem] = []
        var indexByKey: [String: Int] = [:]
        for raw in items {
            let item = DatabaseStore.rebasedToDocuments(raw, documents: documents)
            let key = stableKey(item.id)
            guard let index = indexByKey[key] else {
                indexByKey[key] = result.count
                result.append(item)
                continue
            }
            if let added = item.dateAdded, added < (result[index].dateAdded ?? .distantFuture) {
                result[index] = item
            }
        }
        return result
    }

    func isFavorite(songID: String) -> Bool { songIDs.contains(Self.stableKey(songID)) }

    func toggle(_: LibraryWrite, _ item: MediaItem) {
        let key = Self.stableKey(item.id)
        var ids = songIDs
        var items = storedItems.filter { Self.stableKey($0.id) != key }
        if ids.remove(key) == nil {
            ids.insert(key)
            items.insert(item, at: 0)
            Task { await OfflineDownloadManager.shared.download(item, to: .favorites) }
        }
        songIDs = ids
        storedItems = items
        Self.file.save(ids)
        Self.itemsFile.save(items)
    }

    func remember(_: LibraryWrite, _ items: [MediaItem]) {
        for item in items { shownItems[Self.stableKey(item.id)] = item }
    }

    func item(forSourceID id: String) -> MediaItem? {
        let key = Self.stableKey(id)
        return LibraryState.shared.song(id)
            ?? storedItems.first { Self.stableKey($0.id) == key }
            ?? shownItems[key]
    }
}
