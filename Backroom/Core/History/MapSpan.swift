import Foundation

enum MapSpan: String, CaseIterable, Sendable {
    case month, year, all

    static let standard = MapSpan.month

    var title: String {
        switch self {
        case .month: "Past Month"
        case .year: "Past Year"
        case .all: "All Time"
        }
    }

    func interval(now: Date, earliest: Date?, calendar: Calendar) -> DateInterval {
        let start: Date
        switch self {
        case .month: start = calendar.date(byAdding: .month, value: -1, to: now) ?? now
        case .year: start = calendar.date(byAdding: .year, value: -1, to: now) ?? now
        case .all: start = min(earliest ?? now, now)
        }
        return DateInterval(start: start, end: now)
    }
}

struct MapScrub: Equatable, Sendable {
    enum Handle: Sendable {
        case start, end
    }

    static let smallest = 0.02

    private(set) var start = 0.0
    private(set) var end = 1.0

    var isFull: Bool { start == 0 && end == 1 }

    mutating func drag(_ handle: Handle, to fraction: Double) {
        let wanted = min(max(fraction.isFinite ? fraction : 0, 0), 1)
        switch handle {
        case .start: start = min(wanted, end - Self.smallest)
        case .end: end = max(wanted, start + Self.smallest)
        }
    }

    func cut(_ range: DateInterval) -> DateInterval {
        guard !isFull else { return range }
        return DateInterval(start: range.start.addingTimeInterval(range.duration * start),
                            end: range.start.addingTimeInterval(range.duration * end))
    }
}
