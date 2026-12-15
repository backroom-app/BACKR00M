import Foundation
import Testing
@testable import BackroomCore

struct NetworkLedgerTests {
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private func at(_ month: Int, _ day: Int) -> Date {
        Self.calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    @Test func countsThisMonthByHost() {
        let visits = [
            NetworkVisit(host: "Apple", purpose: "Place names for your sessions", requests: 3, bytes: 0, at: at(12, 13)),
            NetworkVisit(host: "Apple", purpose: "Place names for your sessions", requests: 5, bytes: 0, at: at(12, 11)),
            NetworkVisit(host: "overpass-api.de", purpose: "Speed limits", requests: 1, bytes: 12_000_000, at: at(12, 14)),
            NetworkVisit(host: "Apple", purpose: "Place names for your sessions", requests: 9, bytes: 0, at: at(11, 30))
        ]
        let month = NetworkLedger.month(visits, now: at(12, 15), calendar: Self.calendar)
        #expect(month.map(\.host) == ["Apple", "overpass-api.de"], "one line per host, most requests first")
        #expect(month.first?.requests == 8, "only this month's requests count")
        #expect(month.last?.bytes == 12_000_000, "downloads add their size")
        #expect(NetworkLedger.total(visits, now: at(12, 15), calendar: Self.calendar) == 9, "the menu's count is this month's requests")
    }

    @Test func keepsTheNewestVisits() {
        let visits = (0..<500).map { NetworkVisit(host: "Apple", purpose: "x", requests: 1, bytes: 0, at: at(12, 1).addingTimeInterval(Double($0))) }
        let kept = NetworkLedger.adding(NetworkVisit(host: "Apple", purpose: "x", requests: 1, bytes: 0, at: at(12, 2)), to: visits)
        #expect(kept.count == NetworkLedger.kept, "the list stays short")
        #expect(kept.first?.at == at(12, 2), "newest first")
    }

    @Test func sizesReadLikeTheDesign() {
        #expect(NetworkLedger.size(12_000_000) == "12 MB")
        #expect(NetworkLedger.size(1_500) == "2 KB")
        #expect(NetworkLedger.size(0) == "0 KB")
    }
}
