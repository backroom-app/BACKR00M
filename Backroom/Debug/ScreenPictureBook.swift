#if DEBUG
import Foundation

struct ScreenFacts: Sendable, Equatable {
    var tab: String
    var nowPlayingOpen: Bool
    var shown: [String]
    var pages: [String]
    var top: String
    var title: String?
    var sheetOpen: Bool

    var summary: String {
        "\(tab) tab; Now Playing \(nowPlayingOpen ? "open" : "closed"); shown: \(shown.joined(separator: " > "))"
            + (pages.isEmpty ? "" : "; pages: " + pages.joined(separator: ", "))
    }
}

enum ScreenPictureBook {
    static let folderName = "amr-screens"
    static let indexName = "index.txt"
    static let kept = 400
    static let settingKey = "amr.keepScreenPictures"
    private static let longestPart = 40

    static func stamp(_ date: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond], from: date)
        let milliseconds = (parts.nanosecond ?? 0) / 1_000_000
        return String(format: "%04d%02d%02d-%02d%02d%02d-%03d",
                      parts.year ?? 0, parts.month ?? 0, parts.day ?? 0,
                      parts.hour ?? 0, parts.minute ?? 0, parts.second ?? 0, milliseconds)
    }

    static func fileName(_ date: Date, facts: ScreenFacts) -> String {
        var parts = [stamp(date), safe(facts.top)]
        if let title = facts.title.map(safe), !title.isEmpty { parts.append(title) }
        if facts.nowPlayingOpen { parts.append("np") }
        if facts.sheetOpen { parts.append("sheet") }
        return parts.joined(separator: "-") + ".jpg"
    }

    static func indexLine(file: String, at date: Date, facts: ScreenFacts, touch: CGPoint?) -> String {
        let place = touch.map { "touch (\(Int($0.x.rounded())), \(Int($0.y.rounded())))" } ?? "no touch"
        let fields = [
            stamp(date),
            file,
            "top \(facts.top)",
            "title \(facts.title ?? "")",
            facts.sheetOpen ? "sheet open" : "no sheet",
            place,
            facts.summary,
        ]
        return fields.map(oneLine).joined(separator: "\t") + "\n"
    }

    static func stale(_ names: [String], keep: Int) -> [String] {
        let pictures = names.filter { $0.hasSuffix(".jpg") }.sorted()
        return Array(pictures.prefix(max(0, pictures.count - keep)))
    }

    static func trimmedIndex(_ text: String, keep: Int) -> String {
        let lines = text.split(separator: "\n", omittingEmptySubsequences: true)
        guard lines.count > keep else { return text }
        return lines.suffix(keep).map { $0 + "\n" }.joined()
    }

    static func same(_ old: [UInt8], _ new: [UInt8]) -> Bool {
        !old.isEmpty && old == new
    }

    private static func safe(_ text: String) -> String {
        let allowed = Set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
        var out = ""
        for character in text {
            if allowed.contains(character) {
                out.append(character)
            } else if out.last != "_", !out.isEmpty {
                out.append("_")
            }
        }
        while out.last == "_" { out.removeLast() }
        return String(out.prefix(longestPart))
    }

    private static func oneLine(_ text: String) -> String {
        text.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\t", with: " ")
    }
}
#endif
