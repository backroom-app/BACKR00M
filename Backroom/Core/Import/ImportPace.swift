import Foundation

struct ImportPace: Equatable, Sendable {
    static let perMinute = 20.0
    static let window: TimeInterval = 60
    static let longestBackoff: TimeInterval = 600

    private(set) var tokens: Double
    private(set) var checked: Date
    private(set) var heldUntil: Date?
    private(set) var refusals = 0

    init(now: Date) {
        tokens = Self.perMinute
        checked = now
    }

    private static var perSecond: Double { perMinute / window }

    mutating func take(now: Date) -> TimeInterval {
        refill(now)
        if let heldUntil, heldUntil > now { return heldUntil.timeIntervalSince(now) }
        heldUntil = nil
        if tokens >= 1 {
            tokens -= 1
            return 0
        }
        return (1 - tokens) / Self.perSecond
    }

    func isHeld(now: Date) -> Bool {
        heldUntil.map { $0 > now } ?? false
    }

    mutating func answered() {
        refusals = 0
    }

    mutating func refused(retryAfter: TimeInterval?, now: Date) {
        refusals += 1
        tokens = 0
        checked = now
        let backoff = min(Self.window * pow(2, Double(refusals - 1)), Self.longestBackoff)
        heldUntil = now.addingTimeInterval(retryAfter.map { max($0, 0) } ?? backoff)
    }

    private mutating func refill(_ now: Date) {
        let passed = max(now.timeIntervalSince(checked), 0)
        tokens = min(Self.perMinute, tokens + passed * Self.perSecond)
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

    static func secondsLeft(until: Date, now: Date) -> Int {
        max(Int(until.timeIntervalSince(now).rounded(.up)), 0)
    }

    static func line(done: Int, total: Int, waitingUntil: Date?, now: Date) -> String {
        let count = "\(done) of \(total) songs"
        guard let waitingUntil, waitingUntil > now else { return "Importing… \(count)" }
        return "Waiting for Apple, \(secondsLeft(until: waitingUntil, now: now)) s · \(count)"
    }
}
