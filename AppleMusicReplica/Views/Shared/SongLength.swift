import Foundation

enum SongLength {
    static let longest: TimeInterval = 10_000_000

    static func usable(_ seconds: TimeInterval?) -> TimeInterval? {
        guard let seconds, seconds.isFinite, seconds >= 0, seconds <= longest else { return nil }
        return seconds
    }

    static func reported(seconds: Any?, milliseconds: Any?) -> TimeInterval? {
        usable((seconds as? NSNumber)?.doubleValue)
            ?? usable((milliseconds as? NSNumber).map { $0.doubleValue / 1000 })
    }

    static func whole(_ seconds: TimeInterval?) -> Int {
        usable(seconds).map { Int($0.rounded()) } ?? 0
    }

    static func clock(_ seconds: TimeInterval) -> String {
        let total = whole(seconds)
        guard total >= 3600 else { return String(format: "%d:%02d", total / 60, total % 60) }
        return String(format: "%d:%02d:%02d", total / 3600, total / 60 % 60, total % 60)
    }

    static func text(_ seconds: TimeInterval?) -> String? {
        guard let seconds = usable(seconds), seconds > 0 else { return nil }
        return clock(seconds)
    }
}
