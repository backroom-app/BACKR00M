import Foundation
import Testing
@testable import BackroomCore

struct SessionContinuedTextTests {
    private static let calendar: Calendar = {
        var made = Calendar(identifier: .gregorian)
        made.timeZone = TimeZone(identifier: "America/New_York") ?? made.timeZone
        return made
    }()
    private func at(_ month: Int, _ day: Int) -> Date {
        Self.calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 15))!
    }
    private func saved(_ start: Date, origin: String? = nil, parent: UUID? = nil) -> SessionHeader {
        var made = ListeningSession(id: UUID(), parent: parent, startedAt: start, endedAt: start.addingTimeInterval(600), heard: 600)
        made.origin = origin.map { SessionOrigin(kind: .album, id: nil, name: $0) }
        return SessionHeader(made, chunk: SessionCalendar.chunk(for: start))
    }

    @Test func continuedFromNamesTheDate() {
        let first = saved(at(11, 28), origin: "Blonde")
        let child = saved(at(12, 2), origin: "Blonde", parent: first.id)
        let line = "Continued from \(HistoryText.shortDay(first.startedAt))."
        #expect(HistoryText.continued(child, parent: first) == line,
                "a continued session says the date it came from, like the owner's \"Continued from November 28.\"")
        let other = saved(at(12, 3), origin: "Gym", parent: first.id)
        #expect(HistoryText.continued(other, parent: first) == line,
                "sessions are titled by date now, so an album name never shows in the line")
        let orphan = saved(at(12, 4), parent: UUID())
        #expect(HistoryText.continued(orphan, parent: nil) == "Continued from an earlier session.",
                "a session whose start was erased still says it was continued")
        #expect(HistoryText.continued(first, parent: nil) == nil, "a fresh session has no line")
    }

    @Test func continuationsCount() {
        #expect(HistoryText.continuations(1) == "Continued later.", "one continuation")
        #expect(HistoryText.continuations(2) == "Continued twice.", "the owner's \"Continued twice.\"")
        #expect(HistoryText.continuations(3) == "Continued 3 times.", "more than twice gives the count")
        #expect(HistoryText.originalSession == "View original session.", "the owner's \"View original session.\"")
    }
}
