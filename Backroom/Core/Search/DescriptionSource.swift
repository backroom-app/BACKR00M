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
    static let missStays: TimeInterval = 7 * 24 * 60 * 60
    static let foundStays: TimeInterval = 30 * 24 * 60 * 60

    static func isFresh(found: Bool, age: TimeInterval) -> Bool {
        age < (found ? foundStays : missStays)
    }

    static func note(wikipedia: WikipediaText?) -> String? {
        guard let wikipedia, !wikipedia.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let link = wikipedia.link else { return nil }
        return "\(escaped(wikipedia.text))\n\n[From Wikipedia](\(link.absoluteString))"
    }

    private static func escaped(_ text: String) -> String {
        var out = ""
        for character in text {
            if "\\*_[]`".contains(character) { out.append("\\") }
            out.append(character)
        }
        return out
    }

    static func moduleText(_ reply: [String: Any]?) -> WikipediaText? {
        guard let extract = reply?["text"] as? String, let title = reply?["title"] as? String else { return nil }
        let text = extract.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        let page = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !page.isEmpty else { return nil }
        return WikipediaText(text: text, title: page)
    }
}
