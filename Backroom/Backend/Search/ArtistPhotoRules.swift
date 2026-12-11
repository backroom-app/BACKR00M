import Foundation

enum ArtistPhotoKind: String, Codable, Sendable, Hashable {
    case apple
    case commons
    case tracker
}

struct ArtistPhotoFind: Codable, Sendable, Hashable {
    var template: String
    var credit: String? = nil
    var kind: ArtistPhotoKind = .apple
}

enum ArtistPhotoRules {
    static let foundStays: TimeInterval = 30 * 24 * 60 * 60
    static let missingStays: TimeInterval = 10 * 60
    static let confirmedMissStays: TimeInterval = 3 * 24 * 60 * 60
    static let noPhoto = "-"

    static func shown(photo: URL?, album: URL?) -> URL? { photo ?? album }

    static func albumCover(_ covers: [URL?]) -> URL? { covers.lazy.compactMap { $0 }.first }

    static let flatTolerance = 24
    static let flatShare = 0.97

    static func isFlat(rgba: [UInt8]) -> Bool {
        let count = rgba.count / 4
        guard count > 0 else { return true }
        var sums = [0, 0, 0, 0]
        for pixel in 0..<count {
            for channel in 0..<4 { sums[channel] += Int(rgba[pixel * 4 + channel]) }
        }
        let mean = sums.map { $0 / count }
        var near = 0
        for pixel in 0..<count where (0..<4).allSatisfy({ abs(Int(rgba[pixel * 4 + $0]) - mean[$0]) <= flatTolerance }) {
            near += 1
        }
        return Double(near) >= Double(count) * flatShare
    }

    static let musicianWords = ["singer", "rapper", "musician", "band", "group", "songwriter", "producer", "dj",
                                "duo", "composer", "vocalist", "guitarist", "pianist", "drummer", "music"]

    static func wikidataCandidates(inSearch data: Data, name: String) -> [String] {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let wanted = folded(name)
        return (root?["search"] as? [[String: Any]] ?? []).compactMap { entry in
            guard let id = entry["id"] as? String, id.hasPrefix("Q"),
                  let label = entry["label"] as? String, folded(label) == wanted,
                  isMusician(entry["description"] as? String) else { return nil }
            return id
        }
    }

    static func isMusician(_ description: String?) -> Bool {
        guard let description else { return false }
        let words = Set(description.lowercased().split { !$0.isLetter }.map(String.init))
        return musicianWords.contains { words.contains($0) }
    }

    static func commonsFile(inClaims data: Data) -> String? {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let claims = (root?["claims"] as? [String: Any])?["P18"] as? [[String: Any]]
        let snak = claims?.first?["mainsnak"] as? [String: Any]
        let name = (snak?["datavalue"] as? [String: Any])?["value"] as? String
        return name.flatMap { $0.isEmpty ? nil : $0 }
    }

    struct CommonsImage: Equatable, Sendable {
        let url: String
        let license: String
        let author: String?
    }

    static func commonsImage(inInfo data: Data) -> CommonsImage? {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let pages = ((root?["query"] as? [String: Any])?["pages"] as? [String: Any])?.values
        guard let info = (pages?.first as? [String: Any]).flatMap({ ($0["imageinfo"] as? [[String: Any]])?.first }),
              let url = info["thumburl"] as? String, isCommonsUpload(URL(string: url)) else { return nil }
        let meta = info["extmetadata"] as? [String: Any] ?? [:]
        func field(_ name: String) -> String? {
            ((meta[name] as? [String: Any])?["value"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        }
        guard let license = field("LicenseShortName"), isFree(license: license, nonFree: field("NonFree")) else { return nil }
        let author = field("Artist")
        guard author != nil || isPublicDomain(license) else { return nil }
        return CommonsImage(url: url, license: license, author: author)
    }

    static func isFree(license: String, nonFree: String?) -> Bool {
        if let nonFree, ["true", "1", "yes"].contains(nonFree.lowercased()) { return false }
        let words = license.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
        guard !words.contains("nc"), !words.contains("nd") else { return false }
        return isPublicDomain(license) || words.starts(with: ["cc", "by"])
    }

    static func isPublicDomain(_ license: String) -> Bool {
        let words = license.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
        return words.first == "cc0" || words.first == "pd" || words.starts(with: ["public", "domain"])
    }

    static func credit(author: String?, license: String) -> String {
        [author, license, "Wikimedia Commons"].compactMap { $0 }.joined(separator: ", ")
    }

    static func photoURL(_ find: ArtistPhotoFind, filled: (String) -> URL?) -> URL? {
        guard isPhoto(find.template) else { return nil }
        switch find.kind {
        case .apple: return filled(find.template)
        case .commons: return URL(string: find.template).flatMap { isCommonsUpload($0) ? $0 : nil }
        case .tracker: return URL(string: find.template).flatMap { $0.scheme?.lowercased() == "https" ? $0 : nil }
        }
    }

    static func isCommonsUpload(_ url: URL?) -> Bool {
        guard let url, url.scheme?.lowercased() == "https" else { return false }
        return url.host?.lowercased() == "upload.wikimedia.org"
    }

    private static func folded(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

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
