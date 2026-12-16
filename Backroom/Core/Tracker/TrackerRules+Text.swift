import Foundation

enum TrackerRules {
    private static let deadMarkings = ["inaudible", "not available", "unavailable", "lost", "n/a", "not found"]
    private static let minimumRecordingSeconds: TimeInterval = 20
    private static let monthNames = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]

    private static let floorBitrateRegex = try? NSRegularExpression(pattern: "(?<!\\d)(?<!\\d/)(64|96|128)(?!(\\.\\d+)?\\s*khz)(\\s*(kbps|kps|kb)|[^\\d/]|$)")
    private static let leadingFeatureRegex = try? NSRegularExpression(
        pattern: #"^(?:feat\.?|ft\.?|featuring|with)\s+(.+)$"#, options: .caseInsensitive)
    private static let titleFeatureRegex = try? NSRegularExpression(
        pattern: #"(?<!\s)\s*(?:[\(\[]\s*(?:feat\.?|ft\.?|featuring)\s+([^)\]]+)[\)\]]|\s(?:feat\.?|ft\.?|featuring)(?>\s+(.+)))\s*$"#,
        options: .caseInsensitive)
    private static let parenFeatureRegex = try? NSRegularExpression(
        pattern: #"\((?:feat\.?|ft\.?|featuring|with)\s+([^)]+)\)"#, options: .caseInsensitive)
    private static let fullDateRegex = try? NSRegularExpression(
        pattern: "(?i)\\b(\(monthNames.joined(separator: "|")))[a-z]*\\s+(\\d{1,2}),?\\s+(\\d{4})")
    private static let yearRegex = try? NSRegularExpression(pattern: "\\b(19|20)\\d{2}\\b")

    static func seconds(_ length: String?) -> TimeInterval? {
        guard let first = length?.split(whereSeparator: \.isWhitespace).first else { return nil }
        let parts = first.split(separator: ":", omittingEmptySubsequences: false).map { Double($0) }
        guard !parts.isEmpty, !parts.contains(nil) else { return nil }
        return SongLength.usable(parts.reduce(0) { $0 * 60 + ($1 ?? 0) })
    }

    static func isDeadMarking(_ value: String) -> Bool {
        let folded = value.lowercased()
        return deadMarkings.contains { folded.contains($0) }
    }

    static func isLongEnough(_ length: String?) -> Bool {
        guard let seconds = seconds(length) else { return true }
        return seconds >= minimumRecordingSeconds
    }

    static func isLowQuality(_ quality: String?) -> Bool {
        guard let quality else { return false }
        let folded = quality.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        if folded.contains("low") { return true }
        return floorBitrateRegex?.firstMatch(in: folded, options: [], range: NSRange(folded.startIndex..., in: folded)) != nil
    }

    static func splitArtistPrefix(_ title: String) -> (artist: String?, title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let r = trimmed.range(of: " - ") else { return (nil, trimmed) }
        let prefix = trimmed[..<r.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
        let rest = trimmed[r.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prefix.isEmpty, !rest.isEmpty else { return (nil, trimmed) }
        return (prefix, rest)
    }

    static func featuredArtists(in title: String, credits: [String] = []) -> String? {
        if let feat = capture(parenFeatureRegex, in: title) { return feat }
        for credit in credits {
            let t = credit.trimmingCharacters(in: .whitespacesAndNewlines)
            if let feat = capture(parenFeatureRegex, in: t) ?? capture(leadingFeatureRegex, in: t) { return feat }
        }
        return nil
    }

    static func splitTitleFeature(_ title: String) -> (title: String, featured: String?) {
        guard title.dropFirst(TagText.longest).isEmpty,
              let m = titleFeatureRegex?.firstMatch(in: title, options: [], range: NSRange(title.startIndex..., in: title)),
              let whole = Range(m.range, in: title) else {
            return (title, nil)
        }
        let groupRange = m.range(at: 1).location != NSNotFound ? m.range(at: 1) : m.range(at: 2)
        let featured = Range(groupRange, in: title).map {
            title[$0].trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let rest = String(title[..<whole.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
        guard let featured, !featured.isEmpty, !rest.isEmpty else { return (title, nil) }
        return (rest, featured)
    }

    private static func capture(_ regex: NSRegularExpression?, in text: String) -> String? {
        guard let m = regex?.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)),
              let r = Range(m.range(at: 1), in: text) else { return nil }
        let value = text[r].trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    static func trackerDate(_ s: String?) -> Date? {
        guard let s, !s.isEmpty else { return nil }
        let cal = Calendar(identifier: .gregorian)
        let range = NSRange(s.startIndex..., in: s)
        if let m = fullDateRegex?.firstMatch(in: s, options: [], range: range),
           let mr = Range(m.range(at: 1), in: s),
           let dr = Range(m.range(at: 2), in: s),
           let yr = Range(m.range(at: 3), in: s),
           let month = monthNames.firstIndex(of: s[mr].lowercased()).map({ $0 + 1 }),
           let day = Int(s[dr]), let year = Int(s[yr]),
           let date = cal.date(from: DateComponents(year: year, month: month, day: day)) {
            return date
        }
        if let m = yearRegex?.firstMatch(in: s, options: [], range: range),
           let r = Range(m.range(at: 0), in: s),
           let year = Int(s[r]) {
            return cal.date(from: DateComponents(year: year, month: 1, day: 1))
        }
        return nil
    }
}
