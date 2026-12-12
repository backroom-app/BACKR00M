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
    enum Growth: Sendable {
        case doubling
        case linear
        case flat
    }

    static let firstWait: TimeInterval = 30
    static let longestWait: TimeInterval = 15 * 60

    let firstWait: TimeInterval
    let longestWait: TimeInterval
    let growth: Growth
    let freeMisses: Int
    let startsOverAfterWait: Bool
    let limit: Int?
    private var misses: [String: (count: Int, at: Date)] = [:]

    init(firstWait: TimeInterval = CacheMisses.firstWait,
         longestWait: TimeInterval = CacheMisses.longestWait,
         growth: Growth = .doubling,
         freeMisses: Int = 0,
         startsOverAfterWait: Bool = false,
         limit: Int? = nil) {
        self.firstWait = firstWait
        self.longestWait = longestWait
        self.growth = growth
        self.freeMisses = max(0, freeMisses)
        self.startsOverAfterWait = startsOverAfterWait
        self.limit = limit
    }

    static func flat(_ wait: TimeInterval, after freeMisses: Int = 0, startsOver: Bool = false, limit: Int? = nil) -> CacheMisses {
        CacheMisses(firstWait: wait, longestWait: wait, growth: .flat, freeMisses: freeMisses,
                    startsOverAfterWait: startsOver, limit: limit)
    }

    static let untilForgotten = CacheMisses(firstWait: .infinity, longestWait: .infinity, growth: .flat)

    func mayTry(_ key: String, now: Date) -> Bool {
        guard let miss = misses[key] else { return true }
        return now.timeIntervalSince(miss.at) >= wait(after: miss.count)
    }

    func count(_ key: String) -> Int {
        misses[key]?.count ?? 0
    }

    mutating func missed(_ key: String, now: Date) {
        var count = (misses[key]?.count ?? 0) + 1
        if startsOverAfterWait, let miss = misses[key], miss.count > freeMisses,
           now.timeIntervalSince(miss.at) >= wait(after: miss.count) {
            count = 1
        }
        if let limit, misses[key] == nil, misses.count >= limit {
            misses = [:]
        }
        misses[key] = (count, now)
    }

    mutating func found(_ key: String) {
        misses[key] = nil
    }

    mutating func forgetAll() {
        misses = [:]
    }

    func wait(after count: Int) -> TimeInterval {
        let counted = count - freeMisses
        guard counted > 0 else { return 0 }
        let grown: TimeInterval
        switch growth {
        case .doubling: grown = firstWait * pow(2, Double(min(counted - 1, 16)))
        case .linear: grown = firstWait * Double(counted)
        case .flat: grown = firstWait
        }
        return min(grown, longestWait)
    }
}
