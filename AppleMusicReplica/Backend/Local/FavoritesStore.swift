import Combine
import Foundation

/// Albums the user hearted (stored by title + artist, so favorites survive
/// rescans and the album itself is looked up live from the library). Keys are
/// persisted in UserDefaults.
@MainActor
final class FavoritesStore: ObservableObject {
    static let shared = FavoritesStore()

    @Published private(set) var keys: Set<String> = []

    private let defaultsKey = "favorites.albums.v1"

    private init() {
        keys = Set(UserDefaults.standard.stringArray(forKey: defaultsKey) ?? [])
    }

    static func key(forAlbumTitle title: String, artist: String) -> String {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanArtist = artist.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return "\(cleanArtist) :: \(cleanTitle)"
    }

    func isFavorite(_ key: String) -> Bool { keys.contains(key) }

    func toggle(_ key: String) {
        if keys.contains(key) {
            keys.remove(key)
        } else {
            keys.insert(key)
        }
        UserDefaults.standard.set(keys.sorted(), forKey: defaultsKey)
    }
}
