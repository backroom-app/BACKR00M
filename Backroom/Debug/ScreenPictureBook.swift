#if DEBUG
import Foundation

enum ScreenPictureBook {
    static let folderName = "amr-screens"
    static let indexName = "index.txt"
    static let zipName = "Backroom screens.zip"
    static let limits = Limits(pictures: 400, bytes: 150 * 1024 * 1024)
    static let settingKey = "amr.keepScreenPictures"
    private static let longestPart = 40
    private static let changedShareStillSame = 0.001

    struct Limits: Sendable {
        var pictures: Int
        var bytes: Int
    }

    struct Picture: Sendable {
        var name: String
        var bytes: Int
    }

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

    static func isPage(_ screen: String, shownIn window: AnyObject?, appWindow: AnyObject?) -> Bool {
        guard let window, let appWindow, !screen.hasPrefix("_") else { return false }
        return window === appWindow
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
        if facts.presentedOnTop { parts.append("presented") }
        return parts.joined(separator: "-") + ".jpg"
    }

    static func indexLine(file: String, at date: Date, facts: ScreenFacts, touch: CGPoint?) -> String {
        let place = touch.map { "touch (\(Int($0.x.rounded())), \(Int($0.y.rounded())))" } ?? "no touch"
        let fields = [
            stamp(date),
            file,
            "top \(facts.top)",
            "title \(facts.title ?? "")",
            facts.presentedOnTop ? "presented on top" : "nothing presented",
            place,
            facts.summary,
        ]
        return fields.map(oneLine).joined(separator: "\t") + "\n"
    }

    static func stale(_ pictures: [Picture], limits: Limits) -> [String] {
        let newestFirst = pictures.filter { $0.name.hasSuffix(".jpg") }.sorted { $0.name > $1.name }
        var kept = 0
        var bytes = 0
        for picture in newestFirst {
            bytes += picture.bytes
            guard kept < limits.pictures, bytes <= limits.bytes else { break }
            kept += 1
        }
        return newestFirst.dropFirst(kept).map(\.name)
    }

    static func record(jpeg: Data, in folder: URL, at date: Date, facts: ScreenFacts, touch: CGPoint?, limits: Limits = limits) {
        makeOutOfBackups(folder)
        let name = fileName(date, facts: facts)
        guard (try? jpeg.write(to: folder.appendingPathComponent(name), options: .atomic)) != nil else { return }
        let index = folder.appendingPathComponent(indexName)
        append(indexLine(file: name, at: date, facts: facts, touch: touch), to: index)
        let old = stale(pictures(in: folder), limits: limits)
        guard !old.isEmpty else { return }
        for name in old {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
        }
        if let text = try? String(contentsOf: index, encoding: .utf8) {
            let gone = Set(old)
            let kept = text.split(separator: "\n").filter { !gone.contains(file(of: $0)) }
            try? Data(kept.map { $0 + "\n" }.joined().utf8).write(to: index, options: .atomic)
        }
    }

    static func count(in folder: URL) -> Int {
        pictures(in: folder).filter { $0.name.hasSuffix(".jpg") }.count
    }

    static func keepIfNew(_ kept: inout [UInt8], _ small: [UInt8]) -> Bool {
        guard !looksSame(kept, small) else { return false }
        kept = small
        return true
    }

    private static func looksSame(_ old: [UInt8], _ new: [UInt8]) -> Bool {
        guard !old.isEmpty, old.count == new.count else { return false }
        let changed = zip(old, new).count { $0 != $1 }
        return Double(changed) <= Double(old.count) * changedShareStillSame
    }

    private static func makeOutOfBackups(_ folder: URL) {
        guard !FileManager.default.fileExists(atPath: folder.path) else { return }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var folder = folder
        try? folder.setResourceValues(values)
    }

    private static func pictures(in folder: URL) -> [Picture] {
        let urls = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        return urls.map { url in
            Picture(name: url.lastPathComponent, bytes: (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0)
        }
    }

    private static func file(of line: Substring) -> String {
        let fields = line.split(separator: "\t", maxSplits: 2)
        return fields.count > 1 ? String(fields[1]) : ""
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
