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
        case start
    }

    static let shortest: TimeInterval = 86_400

    private(set) var start = 0.0

    var isFull: Bool { start == 0 }

    mutating func drag(_ handle: Handle, to fraction: Double) {
        start = min(max(fraction.isFinite ? fraction : 0, 0), 1)
    }

    func cut(_ range: DateInterval) -> DateInterval {
        guard !isFull else { return range }
        let latest = range.end.addingTimeInterval(-min(Self.shortest, range.duration))
        let from = min(range.start.addingTimeInterval(range.duration * start), latest)
        return DateInterval(start: from, end: range.end)
    }
}
