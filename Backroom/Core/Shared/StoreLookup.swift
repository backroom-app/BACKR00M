import Foundation

enum StoreLookup<Value> {
    case fresh(Value)
    case stale(Value)
    case notReady

    var value: Value? {
        switch self {
        case .fresh(let value), .stale(let value): value
        case .notReady: nil
        }
    }
}

struct CacheMisses: Sendable {
    static let firstWait: TimeInterval = 30
    static let longestWait: TimeInterval = 15 * 60

    let firstWait: TimeInterval
    let longestWait: TimeInterval
    private var misses: [String: (count: Int, at: Date)] = [:]

    init(firstWait: TimeInterval = CacheMisses.firstWait, longestWait: TimeInterval = CacheMisses.longestWait) {
        self.firstWait = firstWait
        self.longestWait = longestWait
    }

    func mayTry(_ key: String, now: Date) -> Bool {
        guard let miss = misses[key] else { return true }
        return now.timeIntervalSince(miss.at) >= wait(after: miss.count)
    }

    mutating func missed(_ key: String, now: Date) {
        let count = (misses[key]?.count ?? 0) + 1
        misses[key] = (count, now)
    }

    mutating func found(_ key: String) {
        misses[key] = nil
    }

    func wait(after count: Int) -> TimeInterval {
        guard count > 0 else { return 0 }
        let doubled = firstWait * pow(2, Double(min(count - 1, 16)))
        return min(doubled, longestWait)
    }
}
