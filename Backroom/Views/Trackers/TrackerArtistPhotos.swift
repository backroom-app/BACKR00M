import Foundation
import TrackerKit

@MainActor
enum TrackerArtistPhotos {
    static func photo(_ name: String) async -> TrackerPhotoAnswer {
        let api = TrackerAPI.shared
        do {
            let artists = try await api.fetchArtists()
            guard let artist = TrackerArtistMatch.pick(name, in: artists) else { return .none }
            return TrackerPhotoAnswer(await api.artistImageURL(for: artist))
        } catch {
            return TrackerPhotoAnswer(failure: error)
        }
    }
}
