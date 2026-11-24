import Foundation

enum ArchiveTitle {
    private static let prefix = try? NSRegularExpression(pattern: #"^\d{1,3}\s*(?:-|\.)\s*(.+)$"#)

    static func songTitle(fromFileStem stem: String) -> String {
        let range = NSRange(stem.startIndex..., in: stem)
        guard let match = prefix?.firstMatch(in: stem, range: range),
              let title = Range(match.range(at: 1), in: stem) else { return stem }
        return String(stem[title])
    }
}
