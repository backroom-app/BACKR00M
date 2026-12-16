import Foundation

struct ImportPace: Equatable, Sendable {
    static let window: TimeInterval = 60
    static let longestBackoff: TimeInterval = 600
    static let refusalsInARow = 5

    let perMinute: Double?
    private(set) var tokens: Double
    private(set) var checked: Date
    private(set) var heldUntil: Date?
    private(set) var refusals = 0

    init(now: Date, perMinute: Double? = nil) {
        self.perMinute = perMinute
        tokens = perMinute ?? 0
        checked = now
    }

    var givenUp: Bool {
        refusals >= Self.refusalsInARow
    }

    mutating func take(now: Date) -> TimeInterval {
        refill(now)
        if let heldUntil, heldUntil > now { return heldUntil.timeIntervalSince(now) }
        heldUntil = nil
        guard let perMinute else { return 0 }
        if tokens >= 1 {
            tokens -= 1
            return 0
        }
        return (1 - tokens) / (perMinute / Self.window)
    }

    func isHeld(now: Date) -> Bool {
        heldUntil.map { $0 > now } ?? false
    }

    mutating func answered() {
        refusals = 0
    }

    mutating func refused(retryAfter: TimeInterval?, now: Date) {
        if let heldUntil, heldUntil > now {
            if let retryAfter { self.heldUntil = max(heldUntil, now.addingTimeInterval(max(retryAfter, 0))) }
            return
        }
        refusals += 1
        tokens = 0
        checked = now
        let backoff = min(Self.window * pow(2, Double(refusals - 1)), Self.longestBackoff)
        heldUntil = now.addingTimeInterval(retryAfter.map { max($0, 0) } ?? backoff)
    }

    private mutating func refill(_ now: Date) {
        let passed = max(now.timeIntervalSince(checked), 0)
        if let perMinute { tokens = min(perMinute, tokens + passed * perMinute / Self.window) }
        checked = now
    }

    static func retryAfter(_ header: String?, now: Date) -> TimeInterval? {
        guard let text = header?.trimmingCharacters(in: .whitespaces), !text.isEmpty else { return nil }
        if let seconds = TimeInterval(text) { return seconds >= 0 && seconds.isFinite ? seconds : nil }
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.timeZone = TimeZone(identifier: "GMT")
        format.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
        guard let date = format.date(from: text) else { return nil }
        return max(date.timeIntervalSince(now), 0)
    }

    static func retryAfter(inMessage message: String) -> TimeInterval? {
        let text = message.lowercased()
        let pattern = #/(?:retry[- ]after|try again in|wait)[^0-9]{0,12}([0-9]{1,6})\s*(ms|milliseconds?|s|sec|secs|seconds?|m|min|mins|minutes?)?\b/#
        guard let hit = text.firstMatch(of: pattern), let number = Double(hit.1) else { return nil }
        switch hit.2.map(String.init) ?? "s" {
        case "ms", "millisecond", "milliseconds": return number / 1000
        case "m", "min", "mins", "minute", "minutes": return number * 60
        default: return number
        }
    }

    static func secondsLeft(until: Date, now: Date) -> Int {
        max(Int(until.timeIntervalSince(now).rounded(.up)), 0)
    }

    static func line(done: Int, total: Int, waitingFor name: String?, until: Date?, now: Date) -> String {
        let count = "\(done) of \(total) songs"
        guard let until, until > now else { return "Importing… \(count)" }
        return "Waiting for \(name ?? "your module"), \(secondsLeft(until: until, now: now)) s · \(count)"
    }
}
