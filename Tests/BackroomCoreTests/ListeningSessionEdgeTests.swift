import Foundation
import Testing
@testable import BackroomCore

struct ListeningSessionEdgeTests {
    private let start = Date(timeIntervalSince1970: 1_700_000_000)

    private func snapshot(playing: Bool) -> PlayerSnapshot {
        PlayerSnapshot(queue: ["a", "b"], listOrder: [], position: 0, elapsed: 0, shuffled: false,
                       repeatMode: .off, isPlaying: playing, origin: nil)
    }

    private func resume(afterPause gap: TimeInterval) -> (closed: ListeningSession?, tracker: SessionTracker) {
        var tracker = SessionTracker()
        _ = tracker.observe(snapshot(playing: true), at: start)
        _ = tracker.observe(snapshot(playing: false), at: start.addingTimeInterval(60))
        let closed = tracker.observe(snapshot(playing: true), at: start.addingTimeInterval(60 + gap))
        return (closed, tracker)
    }

    @Test func pauseOfExactlyTheIdleGapKeepsTheSession() {
        let result = resume(afterPause: SessionTracker.idleGap)
        #expect(result.closed == nil, "a pause of exactly the idle gap does not close the session")
        #expect(result.tracker.active?.startedAt == start, "the same session carries on after a pause of exactly the idle gap")
    }

    @Test func pauseJustPastTheIdleGapStartsANewSession() throws {
        let result = resume(afterPause: SessionTracker.idleGap + 1)
        let closed = try #require(result.closed, "a pause past the idle gap closes the old session")
        #expect(closed.startedAt == start, "the closed session is the old one")
        #expect(result.tracker.active?.startedAt != start, "a new session starts after a pause past the idle gap")
    }

    @Test func pauseJustUnderTheIdleGapKeepsTheSession() {
        let result = resume(afterPause: SessionTracker.idleGap - 1)
        #expect(result.closed == nil, "a pause just under the idle gap does not close the session")
    }

    private func period(_ hour: Int, _ minute: Int) throws -> SessionCalendar.Period {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 3, day: 4, hour: hour, minute: minute)))
        return SessionCalendar.period(of: date, calendar: calendar)
    }

    @Test func periodBoundaries() throws {
        #expect(try period(4, 59) == .lateNight, "4:59 is late night")
        #expect(try period(5, 0) == .morning, "5:00 is morning")
        #expect(try period(11, 59) == .morning, "11:59 is morning")
        #expect(try period(12, 0) == .afternoon, "12:00 is afternoon")
        #expect(try period(16, 59) == .afternoon, "16:59 is afternoon")
        #expect(try period(17, 0) == .evening, "17:00 is evening")
        #expect(try period(21, 59) == .evening, "21:59 is evening")
        #expect(try period(22, 0) == .lateNight, "22:00 is late night")
        #expect(try period(0, 0) == .lateNight, "midnight is late night")
    }
}
