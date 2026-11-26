import Foundation

enum RecentSearches {
    static let storageKey = "amr.recentSearches.v1"
    static let limit = 50

    static func list(from raw: String) -> [String] {
        raw.split(separator: "\n").map(String.init)
    }

    static func remembering(_ text: String, in raw: String) -> String? {
        let term = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard term.count >= SearchQuery.minimumLength else { return nil }
        let rest = list(from: raw).filter { $0.caseInsensitiveCompare(term) != .orderedSame }
        return ([term] + rest).prefix(limit).joined(separator: "\n")
    }

    static func removing(_ term: String, from raw: String) -> String {
        list(from: raw).filter { $0 != term }.joined(separator: "\n")
    }
}
