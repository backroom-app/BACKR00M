import Foundation

enum AlbumEditionKey {
    private static let editionWords: Set<String> = [
        "deluxe", "edition", "expanded", "remaster", "remastered", "anniversary", "bonus", "special",
        "collector", "collectors", "super", "explicit", "clean", "version", "reissue", "extended",
    ]

    private static let separateRecordWords: Set<String> = [
        "part", "pt", "vol", "volume", "mixed", "mix", "remix", "remixes", "live", "acoustic",
        "instrumental", "instrumentals", "chapter", "act", "disc", "cd", "side",
    ]

    private static func namesOnlyAnEdition(_ text: Substring) -> Bool {
        let words = text.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
        return words.contains(where: editionWords.contains) && !words.contains(where: separateRecordWords.contains)
    }

    static func key(_ title: String) -> String {
        var kept = ""
        var rest = Substring(title)
        while let open = rest.firstIndex(where: { $0 == "(" || $0 == "[" }) {
            let closing: Character = rest[open] == "(" ? ")" : "]"
            guard let close = rest[open...].firstIndex(of: closing) else { break }
            kept += rest[..<open]
            let inner = rest[rest.index(after: open)..<close]
            if !namesOnlyAnEdition(inner) { kept += " \(inner) " }
            rest = rest[rest.index(after: close)...]
        }
        kept += rest
        if let dash = kept.range(of: " - ", options: .backwards), namesOnlyAnEdition(kept[dash.upperBound...]) {
            kept = String(kept[..<dash.lowerBound])
        }
        return kept.tagFolded.filter { $0.isLetter || $0.isNumber }
    }
}
