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

    private let defaultsKey = "favorites.songs.v1"
    private let itemsKey = "favorites.items.v1"

    private init() {
        songIDs = Set(FileDefaults.shared.stringArray(forKey: defaultsKey) ?? [])
        if let data = FileDefaults.shared.data(forKey: itemsKey),
           let items = try? JSONDecoder().decode([MediaItem].self, from: data) {
            storedItems = items
        }
    }

    func isFavorite(songID: String) -> Bool { songIDs.contains(songID) }

    /// The only way a screen favorites or unfavorites a song. Always keeps the full item.
    func toggle(_ item: MediaItem) {
        storedItems.removeAll { $0.id == item.id }
        if songIDs.contains(item.id) {
            songIDs.remove(item.id)
        } else {
            songIDs.insert(item.id)
            storedItems.insert(item, at: 0)
            Task { await OfflineDownloadManager.shared.download(item, to: .favorites) }
        }
        FileDefaults.shared.set(songIDs.sorted(), forKey: defaultsKey)
        FileDefaults.shared.set(try? JSONEncoder().encode(storedItems), forKey: itemsKey)
    }

    /// The one resolver from a row's backend id to its MediaItem: library first, then stored favorites.
    func item(forSourceID id: String) -> MediaItem? {
        LocalSearchIndex.shared.songs.first { $0.id == id } ?? storedItems.first { $0.id == id }
    }
}
