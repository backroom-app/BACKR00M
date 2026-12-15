import Foundation

enum DescriptionText {
    private static let italicMark = "\u{E000}"

    static func markdown(fromHTML html: String) -> String {
        let marked = html.replacingOccurrences(of: "</?(i|em)(\\s[^>]*)?>", with: italicMark, options: .regularExpression)
            .replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: .regularExpression)
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        return HTMLText.decodingEntities(marked)
            .replacingOccurrences(of: #"([\\*_\[\]`<])"#, with: #"\\$1"#, options: .regularExpression)
            .replacingOccurrences(of: italicMark, with: "*")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func hasTags(_ text: String) -> Bool {
        text.range(of: "(?<!\\\\)</?[A-Za-z][A-Za-z0-9]*(\\s[^<>]*)?/?>", options: .regularExpression) != nil
    }

    static func shown(_ text: String?) -> String? {
        guard let text else { return nil }
        let clean = hasTags(text) ? markdown(fromHTML: text) : text.trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.isEmpty ? nil : clean
    }

    static func about(apple: String?, wikipedia: String?) -> String? {
        let parts = [shown(apple), shown(wikipedia)].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: "\n\n")
    }
}
