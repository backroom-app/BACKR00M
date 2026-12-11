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
    static let zipName = "Backroom screens.zip"
    static let kept = 400
    static let settingKey = "amr.keepScreenPictures"
    private static let longestPart = 40

    enum Finger: Sendable {
        case down, lifted
    }

    struct Booking: Sendable {
        private(set) var booked = false

        mutating func book(isOn: Bool) -> Bool {
            guard isOn, !booked else { return false }
            booked = true
            return true
        }

        mutating func taken() {
            booked = false
        }
    }

    static func allLifted(_ fingers: [Finger]) -> Bool {
        !fingers.isEmpty && !fingers.contains(.down)
    }

    static func stamp(_ date: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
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

    private static func trimmedIndex(_ text: String, keep: Int) -> String {
        let lines = text.split(separator: "\n", omittingEmptySubsequences: true)
        guard lines.count > keep else { return text }
        return lines.suffix(keep).map { $0 + "\n" }.joined()
    }

    static func record(jpeg: Data, in folder: URL, at date: Date, facts: ScreenFacts, touch: CGPoint?, keep: Int = kept) {
        let files = FileManager.default
        makeOutOfBackups(folder)
        let name = fileName(date, facts: facts)
        guard (try? jpeg.write(to: folder.appendingPathComponent(name), options: .atomic)) != nil else { return }
        let index = folder.appendingPathComponent(indexName)
        append(indexLine(file: name, at: date, facts: facts, touch: touch), to: index)
        let old = stale(names(in: folder), keep: keep)
        guard !old.isEmpty else { return }
        for name in old {
            try? files.removeItem(at: folder.appendingPathComponent(name))
        }
        if let text = try? String(contentsOf: index, encoding: .utf8) {
            try? Data(trimmedIndex(text, keep: keep).utf8).write(to: index, options: .atomic)
        }
    }

    static func count(in folder: URL) -> Int {
        names(in: folder).filter { $0.hasSuffix(".jpg") }.count
    }

    static func same(_ old: [UInt8], _ new: [UInt8]) -> Bool {
        !old.isEmpty && old == new
    }

    private static func makeOutOfBackups(_ folder: URL) {
        guard !FileManager.default.fileExists(atPath: folder.path) else { return }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var folder = folder
        try? folder.setResourceValues(values)
    }

    private static func names(in folder: URL) -> [String] {
        (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
    }

    private static func append(_ line: String, to index: URL) {
        if !FileManager.default.fileExists(atPath: index.path) {
            _ = FileManager.default.createFile(atPath: index.path, contents: nil)
        }
        guard let handle = try? FileHandle(forWritingTo: index) else { return }
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data(line.utf8))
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
