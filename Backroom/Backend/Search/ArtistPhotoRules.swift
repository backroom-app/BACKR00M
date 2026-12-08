import Foundation

enum ArtistPhotoRules {
    static let foundStays: TimeInterval = 30 * 24 * 60 * 60
    static let missingStays: TimeInterval = 10 * 60
    static let confirmedMissStays: TimeInterval = 3 * 24 * 60 * 60
    static let noPhoto = "-"

    static func shown(photo: URL?, album: URL?) -> URL? { photo ?? album }

    static func isFresh(_ template: String, age: TimeInterval) -> Bool {
        if template == noPhoto { return age < confirmedMissStays }
        return age < (template.isEmpty ? missingStays : foundStays)
    }

    static func shouldSave(_ template: String) -> Bool { !template.isEmpty }

    static func isPhoto(_ template: String) -> Bool { !template.isEmpty && template != noPhoto }

    static func idIsFresh(_ id: String, age: TimeInterval) -> Bool { !id.isEmpty || age < confirmedMissStays }

    static func photo(inPage pages: [[String: Any]]) -> String? {
        guard header(inPage: pages) != nil else { return nil }
        return template(inPage: pages) ?? noPhoto
    }

    static func photo(inCatalog data: Data) -> String? {
        guard artist(inCatalog: data)?["attributes"] is [String: Any] else { return nil }
        return template(inCatalog: data) ?? noPhoto
    }

    static func photo(amp: String?, page: String?) -> String? {
        if let amp, isPhoto(amp) { return amp }
        return page ?? amp
    }

    static func template(inCatalog data: Data) -> String? {
        let artwork = (artist(inCatalog: data)?["attributes"] as? [String: Any])?["artwork"] as? [String: Any]
        return artwork?["url"] as? String
    }

    static func template(inPage pages: [[String: Any]]) -> String? {
        let item = (header(inPage: pages)?["items"] as? [[String: Any]])?.first
        let circle = (item?["circleArtwork"] as? [String: Any])?["dictionary"] as? [String: Any]
        return circle?["url"] as? String
    }

    private static func artist(inCatalog data: Data) -> [String: Any]? {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        return (root?["data"] as? [[String: Any]])?.first
    }

    private static func header(inPage pages: [[String: Any]]) -> [String: Any]? {
        let sections = pages.flatMap { $0["sections"] as? [[String: Any]] ?? [] }
        return sections.first { ($0["id"] as? String)?.contains("ArtistDetailHeader") == true }
    }
}
