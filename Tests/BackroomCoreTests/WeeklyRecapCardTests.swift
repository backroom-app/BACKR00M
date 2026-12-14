import Foundation
import Testing
@testable import BackroomCore

struct WeeklyRecapCardTests {
    private static let calendar: Calendar = {
        var made = Calendar(identifier: .gregorian)
        made.timeZone = TimeZone(identifier: "America/New_York") ?? made.timeZone
        return made
    }()
    private func at(_ day: Int, _ hour: Int) -> Date {
        Self.calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    @Test func countdown() {
        let started = at(7, 15)
        #expect(WeeklyRecapCard.of(started: started, now: at(7, 16), calendar: Self.calendar) == .waiting(daysLeft: 7), "the first day of the week has seven days to go")
        #expect(WeeklyRecapCard.of(started: started, now: at(13, 23), calendar: Self.calendar) == .waiting(daysLeft: 1), "the last day before the week is full has one to go")
        #expect(WeeklyRecapCard.of(started: started, now: at(14, 0), calendar: Self.calendar) == .ready, "a full week after the day it started, the recap is ready")
        #expect(WeeklyRecapCard.of(started: started, now: at(20, 9), calendar: Self.calendar) == .ready)
        #expect(WeeklyRecapCard.waiting(daysLeft: 3).title == "3 more days until weekly recap", "before a full week the card counts the days, never says ready (owner, Dec 14)")
        #expect(WeeklyRecapCard.waiting(daysLeft: 1).title == "1 more day until weekly recap")
        #expect(!WeeklyRecapCard.waiting(daysLeft: 2).isReady && WeeklyRecapCard.ready.isReady)
    }
}
