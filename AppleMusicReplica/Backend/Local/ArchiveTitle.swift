import Foundation

enum ArchiveTitle {
    static func songTitle(fromFileStem stem: String) -> String {
        guard let match = stem.wholeMatch(of: #/\d{1,3}\s*[-.]\s*(.+)/#) else { return stem }
        return String(match.1)
    }
}
