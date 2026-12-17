import Foundation
import TrackerKit

@MainActor
enum TrackerArtistPhotos {
    static func photo(_ name: String) async -> URL? {
        let api = TrackerAPI.shared
        guard let artists = try? await api.fetchArtists(),
              let artist = TrackerArtistMatch.pick(name, in: artists) else { return nil }
        return await api.artistImageURL(for: artist)
    }
}
