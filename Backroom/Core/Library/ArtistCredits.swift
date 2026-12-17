import Foundation

enum ArtistCredits {
    static let mostParts = 64

    static func primary(_ credit: String, known names: Set<String>) -> String {
        let trimmed = credit.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.components(separatedBy: ", ")
        guard parts.count > 1 else { return trimmed }
        for n in stride(from: min(parts.count - 1, mostParts), through: 1, by: -1) {
            let head = parts[..<n].joined(separator: ", ")
            if names.contains(head.tagFolded) { return head }
        }
        return trimmed
    }

    static func names(_ credit: String, known: Set<String>) -> [String] {
        var names: [String] = []
        var rest = credit.trimmingCharacters(in: .whitespacesAndNewlines)
        while !rest.isEmpty {
            let head = names.count < mostParts ? primary(rest, known: known) : rest
            names.append(head)
            if head == rest { break }
            rest = String(rest.dropFirst(head.count + 2)).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return names
    }
}
