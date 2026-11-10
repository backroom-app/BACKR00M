import Foundation

/// The Search tab's recent searches: last 50, newest first.
///
/// SearchView owns the value (an `@AppStorage` string under `storageKey`,
/// one term per line); this type only reads and reshapes that string, so the
/// rules can be read and tested without the view.
enum RecentSearches {
    static let storageKey = "amr.recentSearches.v1"

    static func list(from raw: String) -> [String] {
        raw.split(separator: "\n").map(String.init)
    }

    /// The stored string with `text` moved (or added) to the front, or nil
    /// when the trimmed term is under 2 characters and nothing is remembered.
    /// An earlier entry that differs only by case is replaced, not duplicated.
    static func remembering(_ text: String, in raw: String) -> String? {
        let term = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard term.count >= 2 else { return nil }
        let rest = list(from: raw).filter { $0.caseInsensitiveCompare(term) != .orderedSame }
        return ([term] + rest).prefix(50).joined(separator: "\n")
    }
}
