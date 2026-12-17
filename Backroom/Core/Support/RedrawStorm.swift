import Foundation

struct RedrawStorm {
    struct Report: Equatable {
        let passes: Int
        let seconds: TimeInterval
        let changed: [String]
    }

    static let limit = 40
    static let window: TimeInterval = 1

    private var recent: [(time: TimeInterval, changed: Set<String>)] = []
    private var stormStart: TimeInterval?
    private var stormPasses = 0
    private var nextReport = limit
    private var last: [String: String]?
    private var changed: Set<String> = []

    mutating func pass(at time: TimeInterval, values: [String: String]) -> Report? {
        var moved: Set<String> = []
        if let last {
            for key in Set(last.keys).union(values.keys) where last[key] != values[key] {
                moved.insert(key)
            }
        }
        last = values
        recent.append((time, moved))
        recent.removeAll { time - $0.time >= Self.window }
        guard recent.count >= Self.limit || stormStart != nil else { return nil }
        if stormStart == nil {
            stormStart = recent.first?.time
            stormPasses = recent.count - 1
            nextReport = Self.limit
            changed = recent.dropLast().reduce(into: []) { $0.formUnion($1.changed) }
        } else if recent.count < Self.limit / 2 {
            stormStart = nil
            return nil
        }
        stormPasses += 1
        changed.formUnion(moved)
        guard stormPasses >= nextReport, let start = stormStart else { return nil }
        nextReport *= 2
        return Report(passes: stormPasses, seconds: time - start, changed: changed.sorted())
    }
}
