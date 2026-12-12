import Combine
import Foundation

extension FavoritesFile {
    fileprivate static let format = SavedFileFormat<Set<String>>(
        encode: { try FavoritesFile.encode(keys: $0) },
        decode: { data in
            guard let keys = FavoritesFile.decode(data) else { throw SavedFileUnreadable() }
            return keys
        })
}

@MainActor
final class FavoritesStore: ObservableObject {
    let songIDShelf: LibraryShelf<Set<String>>
    let storedItemShelf: LibraryShelf<[MediaItem]>
    private let shownShelf: LibraryShelf<[String: MediaItem]>
    let objectWillChange: ObservableObjectPublisher
    private let forwarding: [AnyCancellable]

    private static let defaultsKey = "favorites.songs.v1"
    private static let itemsKey = "favorites.items.v1"

    private static let savedIDs = SavedRead<Set<String>>(FavoritesFile.name, format: FavoritesFile.format)
    private static let savedItems = SavedRead<[MediaItem]>("Favorite Items.json", format: .json)

    var songIDs: Set<String> { songIDShelf.value }
    var storedItems: [MediaItem] { storedItemShelf.value }

    init(_ write: borrowing LibraryWrite) {
        let ids: Set<String>
        let movedIDs: Bool
        if let keys = Self.savedIDs.value {
            ids = Set(keys.map(Self.stableKey))
            movedIDs = false
        } else {
            let old = FileDefaults.shared.stringArray(forKey: Self.defaultsKey)
            ids = Set((old ?? []).map(Self.stableKey))
            movedIDs = true
            #if DEBUG
            SavedMoveLog.log(Self.defaultsKey, FavoritesFile.name, ok: old != nil)
            #endif
        }
        songIDShelf = LibraryShelf(write, ids, saved: Self.savedIDs)
        if movedIDs { songIDShelf.set(write, ids) }
        FileDefaults.shared.removeObject(forKey: Self.defaultsKey)
        let loaded = Self.loadStoredItems(itemsKey: Self.itemsKey, saved: Self.savedItems.value,
                                          fileName: "Favorite Items.json")
        let restored = Self.restoredItems(loaded.items)
        storedItemShelf = LibraryShelf(write, restored, saved: Self.savedItems)
        if loaded.moved || restored != loaded.items { storedItemShelf.set(write, restored) }
        shownShelf = LibraryShelf(write, [:], saved: nil)
        let change = ObservableObjectPublisher()
        objectWillChange = change
        forwarding = [songIDShelf.objectWillChange.sink { change.send() },
                      storedItemShelf.objectWillChange.sink { change.send() }]
        LibraryMirrors.watch(self)
    }

    static func loadStoredItems(itemsKey: String, saved: [MediaItem]?, fileName: String,
                                defaults: FileDefaults = .shared) -> (items: [MediaItem], moved: Bool) {
        if let saved { return (saved, false) }
        guard let data = defaults.data(forKey: itemsKey),
              let items = try? JSONDecoder().decode([MediaItem].self, from: data) else {
            #if DEBUG
            SavedMoveLog.log(itemsKey, fileName, ok: false)
            #endif
            return ([], false)
        }
        #if DEBUG
        SavedMoveLog.log(itemsKey, fileName, ok: true)
        #endif
        defaults.removeObject(forKey: itemsKey)
        return (items, true)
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

    func toggle(_ write: borrowing LibraryWrite, _ item: MediaItem) {
        let key = Self.stableKey(item.id)
        var ids = songIDs
        var items = storedItems.filter { Self.stableKey($0.id) != key }
        if ids.remove(key) == nil {
            ids.insert(key)
            items.insert(item, at: 0)
            Task { await OfflineDownloadManager.shared.download(item, to: .favorites) }
        }
        songIDShelf.set(write, ids)
        storedItemShelf.set(write, items)
    }

    func remember(_ write: borrowing LibraryWrite, _ items: [MediaItem]) {
        var shown = shownShelf.value
        for item in items { shown[Self.stableKey(item.id)] = item }
        shownShelf.set(write, shown)
    }

    func item(forSourceID id: String) -> MediaItem? {
        let key = Self.stableKey(id)
        return LibraryState.shared.song(id)
            ?? storedItems.first { Self.stableKey($0.id) == key }
            ?? shownShelf.value[key]
    }
}
