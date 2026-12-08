import Foundation

enum SoundMatchLimits {
    static let longestSeconds: Double = 20 * 60
    static let largestBytes = 1_000_000_000
    static let mostTries = 2

    static func shouldDecode(seconds: Double?, bytes: Int?) -> Bool {
        guard let seconds, seconds.isFinite, seconds > 0, seconds <= longestSeconds,
              let bytes, bytes > 0, bytes <= largestBytes else { return false }
        return true
    }

    static func mostFrames(sampleRate: Double) -> Int {
        Int((longestSeconds + 60) * sampleRate)
    }

    static func shouldTry(after tries: Int) -> Bool {
        tries < mostTries
    }

    static func lengthsTooFarApart(_ a: Double, _ b: Double) -> Bool {
        guard a.isFinite, b.isFinite else { return false }
        return abs(a - b) > 3
    }

    static func rewritten(_ paths: [String], now: [String: TimeInterval],
                          saved: (String) -> TimeInterval?) -> [String] {
        paths.filter { path in
            guard let before = saved(path) else { return false }
            return before != (now[path] ?? 0)
        }
    }
}
