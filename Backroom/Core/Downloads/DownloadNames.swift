import Foundation

enum DownloadNames {
    private static let bracketVersionMarker = try? NSRegularExpression(pattern: "(?i)\\s*[\\(\\[]\\s*v\\s*\\d+\\s*[\\)\\]]", options: [])
    private static let bareVersionMarker = try? NSRegularExpression(pattern: "(?i)(?:^|[\\s_-])+v\\d+(?:$|[\\s_-])+", options: [])
    private static let whitespaceRun = try? NSRegularExpression(pattern: "\\s{2,}", options: [])
    private static let maxNameBytes = 200

    static func sanitizedDownloadTitle(_ raw: String) -> String {
        var s = raw
        s = bracketVersionMarker?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: "") ?? s
        s = bareVersionMarker?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ") ?? s
        let filtered = s.unicodeScalars.filter { sc in
            if (0x1F300...0x1FAFF).contains(sc.value) { return false }
            if (0x2600...0x27BF).contains(sc.value) { return false }
            if (0x2B00...0x2BFF).contains(sc.value) { return false }
            if (0xFE00...0xFE0F).contains(sc.value) { return false }
            if sc.value == 0x200D || sc.value == 0x20E3 { return false }
            if sc.isASCII { return true }
            return !sc.properties.isEmoji
        }
        s = String(String.UnicodeScalarView(filtered))
        s = whitespaceRun?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ") ?? s
        s = s.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-_—–·|"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? raw.trimmingCharacters(in: .whitespacesAndNewlines) : s
    }

    static func artistFolderName(_ raw: String, appFolders: [String]) -> String {
        let name = sanitizePathComponent(raw)
        let taken = appFolders.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
        return taken ? name + "_" : name
    }

    static func sanitizePathComponent(_ raw: String) -> String {
        let invalid = CharacterSet(charactersIn: "/\\:*?\"<>|")
        let cleaned = raw.components(separatedBy: invalid).joined(separator: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.isEmpty || cleaned == "." || cleaned == ".." { return "Untitled" }
        let dots = cleaned.prefix { $0 == "." }.count
        var name = String(repeating: "_", count: dots) + String(cleaned.dropFirst(dots).prefix(max(0, 90 - dots)))
        while name.utf8.count > maxNameBytes { name.removeLast() }
        return name
    }
}
