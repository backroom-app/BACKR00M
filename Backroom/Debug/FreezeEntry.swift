#if DEBUG
import Foundation

enum FreezeEntry {
    static let marker = "=== Freeze "
    static let reportPrefix = "amr-hang-"

    static func opening(_ started: Date, stack: [String], recent: [String]) -> String {
        var lines = [marker + stamp(started) + " (main thread stuck over a second)", "Where the code was stuck:"]
        lines += stack.isEmpty ? ["  not caught"] : stack.map { "  " + $0 }
        lines.append("What was going on (last lines of the touch log):")
        let said = recent.map { $0.trimmingCharacters(in: .newlines) }.filter { !$0.isEmpty }
        lines += said.isEmpty ? ["  nothing logged"] : said.map { "  " + $0 }
        return lines.joined(separator: "\n") + "\n"
    }

    static func closing(_ started: Date, lasted milliseconds: Int, screen: ScreenFacts) -> String {
        "--- Freeze \(stamp(started)) lasted \(milliseconds) ms. Screen: \(screen.summary)\n\n"
    }

    static func count(in log: String) -> Int {
        log.split(separator: "\n").filter { $0.hasPrefix(marker) }.count
    }

    static func staleReports(_ names: [String], keep: Int) -> [String] {
        let reports = names.filter { $0.hasPrefix(reportPrefix) && $0.hasSuffix(".json") }.sorted()
        return Array(reports.dropLast(keep))
    }

    static func reportName(_ ended: Date, index: Int) -> String {
        reportPrefix + format(ended, "yyyyMMdd-HHmmss") + "-\(index).json"
    }

    static func stamp(_ date: Date) -> String {
        format(date, "yyyy-MM-dd HH:mm:ss.SSS")
    }

    private static func format(_ date: Date, _ pattern: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = pattern
        return formatter.string(from: date)
    }
}
#endif
