import Foundation

struct ListenClock {
    private(set) var heard: TimeInterval = 0
    private var last: TimeInterval
    private var taken = false

    init(at position: TimeInterval = 0) {
        last = position
    }

    mutating func played(to newPosition: TimeInterval) {
        let delta = newPosition - last
        if delta >= 0, delta < 20 { heard += delta }
        last = newPosition
    }

    mutating func jumped(to newPosition: TimeInterval) {
        last = newPosition
    }

    mutating func take() -> TimeInterval? {
        guard !taken, heard > 0 else { return nil }
        taken = true
        return heard
    }
}
