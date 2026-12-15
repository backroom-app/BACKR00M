import Foundation

struct SchoolPlace: Hashable, Sendable {
    let name: String
    let place: String

    var shown: String { place.isEmpty ? name : "\(name), \(place)" }
}

enum SchoolSearch {
    static let fewestLetters = 2
    static let most = 25

    static func query(_ text: String) -> String? {
        let words = text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        return words.count >= fewestLetters ? words : nil
    }

    static func place(city: String?, region: String?) -> String {
        [city, region].compactMap { $0?.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: ", ")
    }

    static func rows(_ found: [SchoolPlace], for text: String) -> [SchoolPlace] {
        let asked = fold(text)
        var seen = Set<String>()
        let kept = found.filter { school in
            let name = school.name.trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty else { return false }
            return seen.insert(fold(school.name) + "|" + fold(school.place)).inserted
        }
        let ranked = kept.enumerated().sorted { a, b in
            let left = rank(a.element, asked), right = rank(b.element, asked)
            return left != right ? left < right : a.offset < b.offset
        }
        return Array(ranked.map(\.element).prefix(most))
    }

    private static func rank(_ school: SchoolPlace, _ asked: String) -> Int {
        let name = fold(school.name)
        if name.hasPrefix(asked) { return 0 }
        if name.split(separator: " ").contains(where: { $0.hasPrefix(asked) }) { return 1 }
        return name.contains(asked) ? 2 : 3
    }

    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
