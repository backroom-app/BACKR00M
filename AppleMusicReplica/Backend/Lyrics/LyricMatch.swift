import Foundation

enum LyricMatch {
    static func firstLine(in lines: [String], matching query: String) -> String? {
        let needle = fold(query)
        guard !needle.isEmpty else { return nil }
        return lines.first { fold($0).contains(needle) }
    }

    static func fold(_ text: String) -> String {
        let plain = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        let kept = plain.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) || $0 == " " }
        return String(String.UnicodeScalarView(kept))
            .split(separator: " ").joined(separator: " ")
    }
}
