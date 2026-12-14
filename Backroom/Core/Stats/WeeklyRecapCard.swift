import Foundation

enum WeeklyRecapCard: Equatable, Sendable {
    case waiting(daysLeft: Int)
    case ready

    static let notice = (title: "Your week is ready", body: "Your album of the week, top tracks and top artists are waiting. Tap to open your recap.")

    static func readyAt(started: Date, calendar: Calendar = .current) -> Date? {
        calendar.date(byAdding: .day, value: 7, to: calendar.startOfDay(for: started))
    }

    static func of(started: Date, now: Date, calendar: Calendar = .current) -> WeeklyRecapCard {
        guard let due = readyAt(started: started, calendar: calendar), now < due else { return .ready }
        let left = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: due).day ?? 1
        return .waiting(daysLeft: max(1, left))
    }

    var title: String {
        switch self {
        case .ready: "Your week is ready"
        case .waiting(let days): days == 1 ? "1 more day until weekly recap" : "\(days) more days until weekly recap"
        }
    }

    var isReady: Bool { self == .ready }
}
