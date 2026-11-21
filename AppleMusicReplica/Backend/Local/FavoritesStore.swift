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

    func toggle(songID: String, item: MediaItem? = nil) {
        storedItems.removeAll { $0.id == songID }
        if songIDs.contains(songID) {
            songIDs.remove(songID)
        } else {
            songIDs.insert(songID)
            let known = (item?.id == songID ? item : nil) ?? LocalSearchIndex.shared.songs.first { $0.id == songID }
            if let known { storedItems.insert(known, at: 0) }
        }
        FileDefaults.shared.set(songIDs.sorted(), forKey: defaultsKey)
        FileDefaults.shared.set(try? JSONEncoder().encode(storedItems), forKey: itemsKey)
    }
}
