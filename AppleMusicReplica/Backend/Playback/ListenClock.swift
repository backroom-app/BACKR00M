import Foundation

struct ListenClock {
    private(set) var heard: TimeInterval = 0
    private var last: TimeInterval
    private var position: TimeInterval

    init(at position: TimeInterval = 0) {
        last = position
        self.position = position
    }

    mutating func played(to newPosition: TimeInterval) {
        let delta = newPosition - last
        if delta >= 0, delta < 20 { heard += delta }
        last = newPosition
        position = newPosition
    }

    mutating func jumped(to newPosition: TimeInterval) {
        position = newPosition
    }

    mutating func take(duration: TimeInterval?) -> TimeInterval? {
        let listened = max(heard, position)
        return listened >= 3 ? listened : nil
    }
}
