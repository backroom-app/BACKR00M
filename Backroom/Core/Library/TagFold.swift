import Foundation

extension String {
    var tagFolded: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}

extension String {
    private static let apostrophes: Set<Character> = ["'", "\u{2019}", "\u{2018}", "\u{02BC}", "`"]

    var searchFolded: String {
        tagFolded.filter { !String.apostrophes.contains($0) }
    }
}
