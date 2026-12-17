import Foundation

enum LyricShown {
    struct Lines: Equatable, Sendable {
        let big: String
        let small: String?
        let wordSynced: Bool
    }

    static func lines(text: String, romanized: String?, hasWords: Bool, romanizedMain: Bool) -> Lines {
        guard let romanized, !romanized.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return Lines(big: text, small: nil, wordSynced: hasWords)
        }
        if romanizedMain {
            return Lines(big: romanized, small: text, wordSynced: false)
        }
        return Lines(big: text, small: romanized, wordSynced: hasWords)
    }
}
