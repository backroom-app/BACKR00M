import Combine
import Foundation

extension FavoritesFile {
    static let format = SavedFileFormat<Set<String>>(
        encode: { FavoritesFile.encode(keys: $0) },
        decode: { data in
            guard let keys = FavoritesFile.decode(data) else { throw SavedFileUnreadable() }
            return keys
        })
}

/// Favorited SONGS (per the design: albums cannot be favorited — the star is
/// a per-track favorite, exactly like Apple Music's). Keys are the backend
/// MediaItem ids, persisted in UserDefaults. Each favorite also keeps its
/// MediaItem so streamed (non-library) songs can still be listed and played.
@MainActor
final class FavoritesStore: ObservableObject {
    static let shared = FavoritesStore()

    @Published private(set) var songIDs: Set<String> = []
    @Published private(set) var storedItems: [MediaItem] = []
    private var shownItems: [String: MediaItem] = [:]

    private let defaultsKey = "favorites.songs.v1"
    private let itemsKey = "favorites.items.v1"

    private static let file = SavedFile<Set<String>>(FavoritesFile.name, format: FavoritesFile.format)
    private static let itemsFile = SavedFile<[MediaItem]>("Favorite Items.json", format: .json)

    private init() {
        if let keys = Self.file.value {
            songIDs = keys
        } else {
            songIDs = Set((FileDefaults.shared.stringArray(forKey: defaultsKey) ?? []).map(Self.stableKey))
            saveFile()
        }
        FileDefaults.shared.removeObject(forKey: defaultsKey)
        let items = Self.loadStoredItems(itemsKey: itemsKey)
        storedItems = Self.restoredItems(items)
        if storedItems != items { Self.itemsFile.save(storedItems) }
        LibraryMirrors.watch(self)
    }

    private static func loadStoredItems(itemsKey: String) -> [MediaItem] {
        if let items = itemsFile.value { return items }
        guard let data = FileDefaults.shared.data(forKey: itemsKey),
              let items = try? JSONDecoder().decode([MediaItem].self, from: data) else { return [] }
        itemsFile.save(items)
        Work.io.write { FileDefaults.shared.removeObject(forKey: itemsKey) }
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

    /// The only way a screen favorites or unfavorites a song. Always keeps the full item.
    func toggle(_ item: MediaItem) {
        let key = Self.stableKey(item.id)
        storedItems.removeAll { Self.stableKey($0.id) == key }
        if songIDs.contains(key) {
            songIDs.remove(key)
        } else {
            songIDs.insert(key)
            storedItems.insert(item, at: 0)
            Task { await OfflineDownloadManager.shared.download(item, to: .favorites) }
        }
        saveFile()
        Self.itemsFile.save(storedItems)
    }

    private func saveFile() {
        Self.file.save(songIDs)
    }

    /// Streamed songs on screen, so a row can favorite them before they are stored. Not persisted, not in the library.
    func remember(_ items: [MediaItem]) {
        for item in items { shownItems[Self.stableKey(item.id)] = item }
    }

    /// The one resolver from a row's backend id to its MediaItem: library first, then stored favorites, then songs on screen.
    func item(forSourceID id: String) -> MediaItem? {
        let key = Self.stableKey(id)
        return LibraryState.shared.song(id)
            ?? storedItems.first { Self.stableKey($0.id) == key }
            ?? shownItems[key]
    }
}
