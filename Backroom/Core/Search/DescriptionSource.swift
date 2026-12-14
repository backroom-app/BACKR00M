import Foundation

struct WikipediaText: Codable, Sendable, Equatable {
    var text: String
    var title: String

    var link: URL? {
        let page = title.replacingOccurrences(of: " ", with: "_")
        var allowed = CharacterSet.urlPathAllowed
        allowed.remove(charactersIn: "&")
        return page.addingPercentEncoding(withAllowedCharacters: allowed).flatMap { URL(string: "https://en.wikipedia.org/wiki/\($0)") }
    }
}

enum DescriptionSource {
    enum Origin: String, Codable, Sendable { case apple, wikipedia }

    struct Pick: Equatable, Sendable {
        var text: String
        var origin: Origin
    }

    static let missStays: TimeInterval = 7 * 24 * 60 * 60
    static let foundStays: TimeInterval = 30 * 24 * 60 * 60

    static func isFresh(found: Bool, age: TimeInterval) -> Bool {
        age < (found ? foundStays : missStays)
    }

    static func pick(apple: String?, wikipedia: WikipediaText?) -> Pick? {
        if let apple, !apple.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return Pick(text: apple, origin: .apple)
        }
        guard let wikipedia, !wikipedia.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let link = wikipedia.link else { return nil }
        return Pick(text: "\(escaped(wikipedia.text))\n\nFrom [Wikipedia](\(link.absoluteString))", origin: .wikipedia)
    }

    private static func escaped(_ text: String) -> String {
        var out = ""
        for character in text {
            if "\\*_[]`".contains(character) { out.append("\\") }
            out.append(character)
        }
        return out
    }

    static func albumCandidates(inSearch data: Data, title: String) -> [String] {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let wanted = folded(title)
        return (root?["search"] as? [[String: Any]] ?? []).compactMap { entry in
            guard let id = entry["id"] as? String, id.hasPrefix("Q"),
                  let label = entry["label"] as? String, folded(label) == wanted,
                  let description = entry["description"] as? String,
                  description.lowercased().split(whereSeparator: { !$0.isLetter }).contains("album") else { return nil }
            return id
        }
    }

    static func isAlbum(inEntity data: Data, id: String, performer: String) -> Bool {
        guard let claims = entity(data, id)?["claims"] as? [String: Any] else { return false }
        return values(claims["P31"]).contains("Q482994") && values(claims["P175"]).contains(performer)
    }

    static func englishTitle(inEntity data: Data, id: String) -> String? {
        let links = entity(data, id)?["sitelinks"] as? [String: Any]
        let title = (links?["enwiki"] as? [String: Any])?["title"] as? String
        return title.flatMap { $0.isEmpty ? nil : $0 }
    }

    static func summary(in data: Data) -> WikipediaText? {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        guard root?["type"] as? String != "disambiguation",
              let extract = root?["extract"] as? String, let title = root?["title"] as? String else { return nil }
        let text = extract.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        return text.isEmpty ? nil : WikipediaText(text: text, title: title)
    }

    private static func entity(_ data: Data, _ id: String) -> [String: Any]? {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        return (root?["entities"] as? [String: Any])?[id] as? [String: Any]
    }

    private static func values(_ claim: Any?) -> [String] {
        (claim as? [[String: Any]] ?? []).compactMap {
            (((($0["mainsnak"] as? [String: Any])?["datavalue"] as? [String: Any])?["value"]) as? [String: Any])?["id"] as? String
        }
    }

    private static func folded(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
