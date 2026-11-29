import Foundation

enum ArtistPhotoRules {
    static let foundStays: TimeInterval = 30 * 24 * 60 * 60
    static let missingStays: TimeInterval = 10 * 60

    static func shown(photo: URL?, album: URL?) -> URL? { photo ?? album }

    static func isFresh(_ template: String, age: TimeInterval) -> Bool {
        age < (template.isEmpty ? missingStays : foundStays)
    }

    static func template(inCatalog data: Data) -> String? {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let artist = (root?["data"] as? [[String: Any]])?.first
        let artwork = (artist?["attributes"] as? [String: Any])?["artwork"] as? [String: Any]
        return artwork?["url"] as? String
    }

    static func template(inPage pages: [[String: Any]]) -> String? {
        let sections = pages.flatMap { $0["sections"] as? [[String: Any]] ?? [] }
        let header = sections.first { ($0["id"] as? String)?.contains("ArtistDetailHeader") == true }
        let item = (header?["items"] as? [[String: Any]])?.first
        let circle = (item?["circleArtwork"] as? [String: Any])?["dictionary"] as? [String: Any]
        return circle?["url"] as? String
    }
}
