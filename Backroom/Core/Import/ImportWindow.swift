import Foundation

struct ImportWindow: Equatable, Sendable {
    static let songsAtOnce = 6

    let count: Int
    let width: Int
    private(set) var started = 0
    private(set) var handedOut = 0
    private(set) var landed: Set<Int> = []

    init(count: Int, width: Int = songsAtOnce) {
        self.count = max(count, 0)
        self.width = max(width, 1)
    }

    var inFlight: Int {
        started - handedOut - landed.count
    }

    var isDone: Bool {
        handedOut == count
    }

    mutating func start() -> [Int] {
        var now: [Int] = []
        while started < count, inFlight < width {
            now.append(started)
            started += 1
        }
        return now
    }

    mutating func land(_ index: Int) -> [Int] {
        guard index >= handedOut, index < started, !landed.contains(index) else { return [] }
        landed.insert(index)
        var ready: [Int] = []
        while landed.remove(handedOut) != nil {
            ready.append(handedOut)
            handedOut += 1
        }
        return ready
    }
}
