import Foundation

struct ArtistCredit: Equatable, Sendable {
    let names: [String]
    let keys: [Set<String>]
    let whole: String

    init(_ raw: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        var names: [String] = []
        var keys: [Set<String>] = []
        for part in Self.parts(of: trimmed) {
            let (name, alias) = Self.splitAlias(part)
            let key = Self.key(name)
            guard !key.isEmpty else { continue }
            names.append(name)
            keys.append(Set([key, alias.map(Self.key), Self.band(name).map(Self.key)].compactMap { $0 }.filter { !$0.isEmpty }.map(Self.canonical)))
        }
        self.names = names
        self.keys = keys
        whole = names.map { Self.canonical(Self.key($0)) }.joined(separator: "|")
    }

    var lead: String { names.first ?? "" }

    var isEmpty: Bool { names.isEmpty }

    func matches(_ other: ArtistCredit) -> Bool {
        if isEmpty || other.isEmpty { return isEmpty && other.isEmpty }
        if whole == other.whole { return true }
        let theirs = other.keys.reduce(into: Set<String>()) { $0.formUnion($1) }
        return keys.contains { !$0.isDisjoint(with: theirs) }
    }

    static func key(_ name: String) -> String {
        var text = name.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
        for (letter, plain) in letters { text = text.replacingOccurrences(of: letter, with: plain) }
        text = text.replacingOccurrences(of: #"(?<=\p{L})!"#, with: "i", options: .regularExpression)
            .replacingOccurrences(of: "$", with: "s")
            .replacingOccurrences(of: #"\s*[&+]\s*"#, with: " and ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("the "), text.count > 4 { text.removeFirst(4) }
        return String(text.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }.map(Character.init))
    }

    private static let letters: [(String, String)] = [("ø", "o"), ("æ", "ae"), ("œ", "oe"), ("ß", "ss"), ("ł", "l"), ("đ", "d"), ("ð", "d"), ("þ", "th")]

    private static let aliases: [String: String] = [
        "ye": "kanyewest",
        "ladya": "ladyantebellum",
        "hallandoates": "darylhallandjohnoates",
        "방탄소년단": "bts",
        "bangtanboys": "bts",
    ]

    private static func canonical(_ key: String) -> String {
        aliases[key] ?? key
    }

    static let groups: Set<String> = Set([
        "Simon & Garfunkel", "Hall & Oates", "Daryl Hall & John Oates", "Crosby, Stills, Nash & Young",
        "Crosby, Stills & Nash", "Earth, Wind & Fire", "Belle and Sebastian", "Chloe x Halle", "Tyler, The Creator",
        "Mumford & Sons", "Of Monsters and Men", "Peter, Paul and Mary", "Of Mice & Men", "Iron & Wine",
        "Kool & the Gang", "Brooks & Dunn", "Big & Rich", "Dan + Shay", "Sonny & Cher", "Captain & Tennille",
        "Ike & Tina Turner", "Ashford & Simpson", "Peaches & Herb", "Jan and Dean", "Years & Years",
        "Macklemore & Ryan Lewis", "Angus & Julia Stone", "Simon and Garfunkel", "Salt-N-Pepa",
    ].map(key))

    private static let strong = try? NSRegularExpression(pattern: #"\s+(?:feat\.?|ft\.?|featuring|with|prod\.?\s+by|vs\.?|versus|con|y|et|und|and)\s+|\s*[&+;,]\s*|\s+/\s+"#, options: [.caseInsensitive])
    private static let times = try? NSRegularExpression(pattern: #"\s+[xX×]\s+"#)

    static func parts(of credit: String) -> [String] {
        joined(split(credit, on: strong)).flatMap { part in
            groups.contains(key(part)) ? [part] : joined(split(part, on: times))
        }
    }

    private struct Piece {
        let text: String
        let separator: String
    }

    private static func split(_ text: String, on regex: NSRegularExpression?) -> [Piece] {
        guard let regex else { return [Piece(text: text, separator: "")] }
        let whole = text as NSString
        var pieces: [Piece] = []
        var start = 0
        var gap = ""
        for match in regex.matches(in: text, range: NSRange(location: 0, length: whole.length)) {
            pieces.append(Piece(text: whole.substring(with: NSRange(location: start, length: match.range.location - start)), separator: gap))
            gap = whole.substring(with: match.range)
            start = match.range.location + match.range.length
        }
        pieces.append(Piece(text: whole.substring(from: start), separator: gap))
        return pieces
    }

    private static func joined(_ pieces: [Piece]) -> [String] {
        var parts: [String] = []
        var index = 0
        while index < pieces.count {
            var end = index
            var text = pieces[index].text
            for last in stride(from: pieces.count - 1, to: index, by: -1) {
                let candidate = (index...last).map { $0 == index ? pieces[$0].text : pieces[$0].separator + pieces[$0].text }.joined()
                if groups.contains(key(candidate)) || joinsBand(pieces[index...last]) {
                    end = last
                    text = candidate
                    break
                }
            }
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { parts.append(trimmed) }
            index = end + 1
        }
        return parts
    }

    private static func joinsBand(_ pieces: ArraySlice<Piece>) -> Bool {
        guard pieces.count == 2, let next = pieces.last else { return false }
        let gap = next.separator.trimmingCharacters(in: .whitespaces).lowercased()
        return ["&", "+", "and"].contains(gap) && next.text.lowercased().hasPrefix("the ")
    }

    private static func band(_ part: String) -> String? {
        let pieces = split(part, on: strong)
        guard pieces.count == 2, joinsBand(pieces[...]), !groups.contains(key(part)) else { return nil }
        return pieces[1].text
    }

    private static func splitAlias(_ part: String) -> (String, String?) {
        guard part.hasSuffix(")"), let open = part.lastIndex(of: "(") else { return (part, nil) }
        let inner = String(part[part.index(after: open)..<part.index(before: part.endIndex)])
        let outer = part[..<open].trimmingCharacters(in: .whitespaces)
        guard !outer.isEmpty, !inner.unicodeScalars.contains(where: { $0.isASCII && CharacterSet.letters.contains($0) }) else { return (part, nil) }
        return (outer, inner)
    }
}
