import Foundation

enum LyricLineAlign {
    struct Ask: Equatable, Sendable {
        let indices: [Int]
        let lines: [String]
        let count: Int
    }

    static let mostLines = 400

    static func ask(_ texts: [String], only keep: (String) -> Bool = { _ in true }) -> Ask {
        var indices: [Int] = []
        var lines: [String] = []
        for (index, text) in texts.enumerated() where indices.count < mostLines {
            let line = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard hasWords(line), keep(line) else { continue }
            indices.append(index)
            lines.append(line)
        }
        return Ask(indices: indices, lines: lines, count: texts.count)
    }

    static func answer(_ reply: [String]?, to ask: Ask) -> [String?]? {
        guard let reply, reply.count == ask.lines.count, !ask.lines.isEmpty else { return nil }
        var out = [String?](repeating: nil, count: ask.count)
        var any = false
        for (slot, index) in ask.indices.enumerated() {
            let said = reply[slot].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !said.isEmpty, folded(said) != folded(ask.lines[slot]) else { continue }
            out[index] = said
            any = true
        }
        return any ? out : nil
    }

    static func hasWords(_ text: String) -> Bool {
        text.unicodeScalars.contains { $0.properties.isAlphabetic }
    }

    static func needsRomanizing(_ text: String) -> Bool {
        text.unicodeScalars.contains { $0.properties.isAlphabetic && !isLatin($0) }
    }

    static func language(_ code: String?) -> String? {
        guard let code else { return nil }
        let base = code.lowercased().split(whereSeparator: { $0 == "-" || $0 == "_" }).first.map(String.init) ?? ""
        return base.isEmpty || base == "auto" ? nil : base
    }

    static func sameLanguage(_ a: String?, _ b: String?) -> Bool {
        guard let a = language(a), let b = language(b) else { return false }
        return a == b
    }

    private static func isLatin(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x41...0x5A, 0x61...0x7A, 0xAA, 0xBA, 0xC0...0x24F, 0x1E00...0x1EFF, 0x2C60...0x2C7F, 0xA720...0xA7FF, 0xFF21...0xFF3A, 0xFF41...0xFF5A:
            true
        default:
            false
        }
    }

    private static func folded(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
            .filter { $0.isLetter || $0.isNumber }
    }
}
