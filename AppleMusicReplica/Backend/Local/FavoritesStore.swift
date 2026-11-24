import Combine
import Foundation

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

    private init() {
        songIDs = Set((FileDefaults.shared.stringArray(forKey: defaultsKey) ?? []).map(Self.stableKey))
        if let data = FileDefaults.shared.data(forKey: itemsKey),
           let items = try? JSONDecoder().decode([MediaItem].self, from: data) {
            storedItems = items
        }
    }

    nonisolated static func stableKey(_ id: String) -> String {
        let prefix = "local."
        guard id.hasPrefix(prefix) else { return id }
        return prefix + DatabaseStore.canonicalOverrideKey(String(id.dropFirst(prefix.count)))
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
        FileDefaults.shared.set(songIDs.sorted(), forKey: defaultsKey)
        FileDefaults.shared.set(try? JSONEncoder().encode(storedItems), forKey: itemsKey)
    }

    /// Streamed songs on screen, so a row can favorite them before they are stored. Not persisted, not in the library.
    func remember(_ items: [MediaItem]) {
        for item in items { shownItems[Self.stableKey(item.id)] = item }
    }

    /// The one resolver from a row's backend id to its MediaItem: library first, then stored favorites, then songs on screen.
    func item(forSourceID id: String) -> MediaItem? {
        let key = Self.stableKey(id)
        return LocalSearchIndex.shared.songs.first { Self.stableKey($0.id) == key }
            ?? storedItems.first { Self.stableKey($0.id) == key }
            ?? shownItems[key]
    }
}
