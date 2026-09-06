import Combine
import Foundation

/// Favorited SONGS (per the design: albums cannot be favorited — the star is
/// a per-track favorite, exactly like Apple Music's). Keys are the backend
/// MediaItem ids, persisted in UserDefaults. Songs resolve against the live
/// library so favorites survive rescans.
@MainActor
final class FavoritesStore: ObservableObject {
    static let shared = FavoritesStore()

    @Published private(set) var songIDs: Set<String> = []

    private let defaultsKey = "favorites.songs.v1"

    private init() {
        songIDs = Set(UserDefaults.standard.stringArray(forKey: defaultsKey) ?? [])
    }

    func isFavorite(songID: String) -> Bool { songIDs.contains(songID) }

    func toggle(songID: String) {
        if songIDs.contains(songID) {
            songIDs.remove(songID)
        } else {
            songIDs.insert(songID)
        }
        UserDefaults.standard.set(songIDs.sorted(), forKey: defaultsKey)
    }
}
