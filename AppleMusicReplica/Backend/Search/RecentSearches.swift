import Foundation

enum RecentSearches {
    static let storageKey = "amr.recentSearches.v1"

    static func list(from raw: String) -> [String] {
        raw.split(separator: "\n").map(String.init)
    }

    static func remembering(_ text: String, in raw: String) -> String? {
        let term = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard term.count >= 2 else { return nil }
        let rest = list(from: raw).filter { $0.caseInsensitiveCompare(term) != .orderedSame }
        return ([term] + rest).prefix(50).joined(separator: "\n")
    }
}
