import Foundation

struct PausingClock: Equatable {
    private var banked: TimeInterval = 0
    private var since: TimeInterval?

    func time(at now: TimeInterval) -> TimeInterval {
        banked + max(now - (since ?? now), 0)
    }

    mutating func run(_ on: Bool, at now: TimeInterval) {
        if on {
            if since == nil { since = now }
        } else if let start = since {
            banked += max(now - start, 0)
            since = nil
        }
    }
}
