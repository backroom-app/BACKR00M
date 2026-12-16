import Foundation
import TrackerKit

@MainActor
enum MyTrackers {
    private static let file = SavedFile<[Artist]>("My Trackers.json", format: .json)

    static var all: [Artist] { file.value ?? [] }

    static func isMine(_ artist: Artist) -> Bool {
        all.contains { $0.id == artist.id }
    }

    static func add(link: String, name: String) async throws -> Artist {
        let link = link.trimmingCharacters(in: .whitespacesAndNewlines)
        let found = try await TrackerAPI.shared.fetchTracker(link: link)
        let given = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let shown = given.isEmpty ? (found.response.name ?? "Tracker") : given
        let artist = Artist(name: shown, sheetId: link, source: found.source)
        file.update(default: []) { list in
            list.removeAll { $0.sheetId == link }
            list.insert(artist, at: 0)
        }
        return artist
    }

    static func remove(_ artist: Artist) {
        file.update(default: []) { list in list.removeAll { $0.id == artist.id } }
    }
}
