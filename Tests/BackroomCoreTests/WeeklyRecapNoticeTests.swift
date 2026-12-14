import Foundation
import Testing
@testable import BackroomCore

struct WeeklyRecapNoticeTests {
    private static let calendar: Calendar = {
        var made = Calendar(identifier: .gregorian)
        made.timeZone = TimeZone(identifier: "America/New_York") ?? made.timeZone
        return made
    }()
    private func at(_ day: Int, _ hour: Int) -> Date {
        Self.calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    @Test func plan() throws {
        let notice = try #require(WeeklyRecapNotice.plan(started: at(7, 15), now: at(9, 12), calendar: Self.calendar))
        #expect(notice.fireAt == at(14, 0), "the notice fires the moment the recap becomes ready")
        #expect(notice.title == WeeklyRecapCard.notice.title && notice.body == WeeklyRecapCard.notice.body)
        #expect(notice.id == WeeklyRecapNotice.weekID(started: at(7, 15), calendar: Self.calendar), "one id per week, so scheduling again never makes a second notice")
        #expect(WeeklyRecapNotice.plan(started: at(7, 22), now: at(10, 12), calendar: Self.calendar)?.id == notice.id, "the same week keeps its id whatever hour it is asked")
        #expect(WeeklyRecapNotice.plan(started: at(14, 9), now: at(15, 12), calendar: Self.calendar)?.id != notice.id, "a new week gets a new id, so the old one is replaced")
        #expect(WeeklyRecapNotice.plan(started: at(7, 15), now: at(14, 1), calendar: Self.calendar) == nil, "a recap already ready schedules nothing")
    }

    @Test func pastRecaps() {
        let first = PastRecap(id: "a", readyAt: at(7, 0), album: "SOS", artist: "SZA", plays: 41, time: "2 h")
        let second = PastRecap(id: "b", readyAt: at(14, 0), album: "GNX", artist: "Kendrick Lamar", plays: 30, time: "1 h")
        let list = PastRecaps.adding(second, to: PastRecaps.adding(first, to: []))
        #expect(list.map(\.id) == ["b", "a"], "past recaps are kept newest first")
        #expect(list.first?.album == "GNX" && list.first?.artist == "Kendrick Lamar", "past recaps keep the album and artist uncensored")
        #expect(PastRecaps.adding(second, to: list).count == 2, "opening the same week's recap again adds nothing")
    }
}
