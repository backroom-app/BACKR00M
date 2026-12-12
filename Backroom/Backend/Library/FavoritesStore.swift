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
    private var forwarding: [AnyCancellable] = []

    private static let defaultsKey = "favorites.songs.v1"
    private static let itemsKey = "favorites.items.v1"

    private static let savedIDs = SavedRead<Set<String>>(FavoritesFile.name, format: FavoritesFile.format)
    private static let savedItems = SavedRead<[MediaItem]>("Favorite Items.json", format: .json)

    var songIDs: Set<String> { songIDShelf.value }
    var storedItems: [MediaItem] { storedItemShelf.value }

    init(_ write: borrowing LibraryWrite,
         libraryCopy: (MediaItem) -> URL? = { OfflineDownloadManager.libraryURL(forRemoteID: $0.id) }) {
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
        forwarding = [songIDShelf.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() },
                      storedItemShelf.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() }]
        for item in storedItems where item.source.isStream {
            guard let file = libraryCopy(item) else { continue }
            moveDownloaded(write, streamIDs: [item.id], to: FavoriteMove.copy(of: item, at: file))
        }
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
        SongKey.stable(id)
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

    func set(_ write: borrowing LibraryWrite, _ item: MediaItem, favorite on: Bool) {
        if songIDs.contains(Self.stableKey(item.id)) != on { toggle(write, item) }
    }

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

    func moveDownloaded(_ write: borrowing LibraryWrite, streamIDs: [String], to copy: MediaItem) {
        let now = FavoriteMove.Favorites(keys: songIDs, order: storedItems.map(\.id))
        let next = FavoriteMove.downloaded(now, streamIDs: streamIDs, as: copy.id)
        guard next != now else { return }
        let byID = Dictionary(storedItems.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        songIDShelf.set(write, next.keys)
        storedItemShelf.set(write, next.order.compactMap { $0 == copy.id ? copy : byID[$0] })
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
