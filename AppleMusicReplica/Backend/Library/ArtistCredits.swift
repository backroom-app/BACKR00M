import Foundation

enum ArtistCredits {
    static func primary(_ credit: String, known names: Set<String>) -> String {
        let trimmed = credit.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.components(separatedBy: ", ")
        guard parts.count > 1 else { return trimmed }
        for n in stride(from: parts.count - 1, through: 1, by: -1) {
            let head = parts[..<n].joined(separator: ", ")
            if names.contains(head.tagFolded) { return head }
        }
        return trimmed
    }

    static func names(_ credit: String, known: Set<String>) -> [String] {
        var names: [String] = []
        var rest = credit.trimmingCharacters(in: .whitespacesAndNewlines)
        while !rest.isEmpty {
            let head = primary(rest, known: known)
            names.append(head)
            if head == rest { break }
            rest = String(rest.dropFirst(head.count + 2)).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return names
    }
}
