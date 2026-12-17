import Foundation
import Testing
@testable import BackroomCore

struct HistorySessionsTests {
    private struct Play: ListenedPlay, Identifiable, Sendable {
        let id = UUID()
        let listenedArtist: String
        let playedAt: Date
        let heardSeconds: TimeInterval
    }

    private static let calendar: Calendar = {
        var made = Calendar(identifier: .gregorian)
        made.timeZone = TimeZone(identifier: "America/New_York") ?? made.timeZone
        made.firstWeekday = 1
        return made
    }()
    private var calendar: Calendar { Self.calendar }
    private var now: Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 21))! }
    private func at(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }
    private func saved(_ start: Date, _ end: Date, origin: String? = nil, parent: UUID? = nil) -> SessionHeader {
        var made = ListeningSession(id: UUID(), parent: parent, startedAt: start, endedAt: end, heard: end.timeIntervalSince(start))
        made.origin = origin.map { SessionOrigin(kind: .playlist, id: nil, name: $0) }
        return SessionHeader(made, chunk: SessionCalendar.chunk(for: start))
    }

    @Test func sessions() throws {
        let gym = saved(at(11, 7), at(11, 8), origin: "Gym")
        let road = saved(at(9, 18), at(9, 19), origin: "Road Trip", parent: gym.id)
        let plays = [
            Play(listenedArtist: "Queen", playedAt: at(11, 7, 4), heardSeconds: 200),
            Play(listenedArtist: "ABBA", playedAt: at(11, 7, 8), heardSeconds: 220),
            Play(listenedArtist: "Queen", playedAt: at(11, 8, 3), heardSeconds: 180),
            Play(listenedArtist: "Bach", playedAt: at(11, 20, 3), heardSeconds: 180),
            Play(listenedArtist: "Bach", playedAt: at(11, 20, 25), heardSeconds: 5),
            Play(listenedArtist: "Queen", playedAt: at(11, 20, 28), heardSeconds: 170),
            Play(listenedArtist: "ABBA", playedAt: at(9, 18, 30), heardSeconds: 200),
            Play(listenedArtist: "ABBA", playedAt: at(1, 22, 30), heardSeconds: 200),
            Play(listenedArtist: "Queen", playedAt: at(1, 22, 40), heardSeconds: 200),
        ]

        let grouped = PlaySessions.group(plays, headers: [gym, road])
        try #require(grouped.count == 4, "plays fall into four sessions: the evening, the gym, the road trip and the old night")
        #expect(grouped.map(\.plays.count) == [3, 3, 1, 2], "every play is in exactly one session, newest session first")
        #expect(grouped.reduce(0) { $0 + $1.plays.count } == plays.count, "no play is lost or shown twice")
        #expect(grouped[1].header?.id == gym.id && grouped[2].header?.id == road.id, "plays inside a saved session go to it, also one saved a few minutes after it ended")
        #expect(grouped[0].header == nil && grouped[3].header == nil, "plays with no saved session are grouped by the 30-minute gap")
        #expect(grouped[0].plays.first?.listenedArtist == "Queen", "a session lists its plays newest first")
        #expect(PlaySessions.group([plays[3], plays[5]], headers: []).count == 1, "plays 25 minutes apart stay one session")
        #expect(PlaySessions.group([plays[2], plays[3]], headers: []).count == 2, "plays hours apart are two sessions")

        let listing = PlaySessions.listing(plays, headers: [gym, road], key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .newest, artist: nil), calendar: calendar)
        #expect(listing.titles[grouped[1].id] == HistoryText.day(grouped[1].start, calendar: calendar), "a saved session is titled by its date, not its album or playlist (owner, Dec 14)")
        #expect(listing.titles[grouped[0].id] == HistoryText.day(grouped[0].start, calendar: calendar), "a session with no saved name is titled by its date too")
        #expect(listing.continued[grouped[2].id] == "Continued from \(HistoryText.shortDay(gym.startedAt)).", "a continued session says the date it came from")
        let orphan = saved(at(2, 9), at(2, 10), parent: UUID())
        let lost = PlaySessions.listing([Play(listenedArtist: "Queen", playedAt: at(2, 9, 30), heardSeconds: 200)], headers: [orphan],
                                        key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .newest, artist: nil))
        #expect(lost.continued[orphan.id.uuidString] == "Continued from an earlier session.", "a resumed session whose start is gone says so")
        #expect(listing.continued[grouped[1].id] == nil, "a fresh session is not marked as resumed")
        let oldest = PlaySessions.listing(plays, headers: [gym, road], key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .oldest, artist: nil))
        #expect(oldest.sessions.map(\.id) == grouped.reversed().map(\.id), "Oldest turns the order around")
        let most = PlaySessions.listing(plays, headers: [gym, road], key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .listening, artist: nil))
        #expect(most.sessions.first?.id == grouped[1].id, "Most Listening puts the longest session first")
        let queen = PlaySessions.listing(plays, headers: [gym, road], key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .newest, artist: "QUEEN"))
        #expect(queen.sessions.map(\.id) == [grouped[0].id, grouped[1].id, grouped[3].id], "an artist keeps only sessions with that artist, ignoring letter case")
        #expect(queen.sessions.allSatisfy { $0.plays.allSatisfy { $0.listenedArtist == "Queen" } }, "an artist shows only that artist's plays")
        let playing = PlaySessions.listing(plays, headers: [road], key: PlaySessions.Key(plays: 0, sessions: 0, current: gym, order: .newest, artist: nil))
        #expect(playing.currentID == gym.id.uuidString && playing.sessions.contains { $0.id == gym.id.uuidString }, "the session playing now is in the list and marked")

        #expect(SessionFolds.startsOpen(at(11, 20), now: now, calendar: calendar), "today's sessions start open")
        #expect(SessionFolds.startsOpen(at(6, 12), now: now, calendar: calendar), "this week's sessions start open (the week started Sunday)")
        #expect(!SessionFolds.startsOpen(at(5, 23), now: now, calendar: calendar), "last week's sessions start closed")
        #expect(!SessionFolds.startsOpen(at(1, 22), now: now, calendar: calendar), "older sessions start closed")
        var folds = SessionFolds()
        #expect(folds.isOpen("a", end: at(11, 20), now: now, calendar: calendar), "a session from today is open until it is tapped")
        folds.toggle("a")
        #expect(!folds.isOpen("a", end: at(11, 20), now: now, calendar: calendar), "tapping today's arrow closes it")
        folds.toggle("b")
        #expect(folds.isOpen("b", end: at(1, 22), now: now, calendar: calendar), "tapping an old session's arrow opens it")
        folds.toggle("a")
        #expect(folds.isOpen("a", end: at(11, 20), now: now, calendar: calendar), "tapping again opens it again")

        #expect(HistoryText.sessionLine(start: at(11, 20), songs: 3, heard: 355, now: now, calendar: calendar).hasSuffix(" · 3 songs · 6 min"), "a session line ends in its songs and time")

        let newest = PlaySessions.order(grouped, by: .newest)
        try #require(newest.count == 4, "ordering the sessions keeps all four")
        let dec11 = DateInterval(start: at(11, 0), end: at(12, 0))
        #expect(PlaySessions.jump(newest, to: dec11) == newest[0].id, "holding a day's bar jumps to that day's first session in the list")
        #expect(PlaySessions.jump(newest, to: DateInterval(start: at(9, 0), end: at(10, 0))) == road.id.uuidString, "holding Dec 9 jumps to the road trip")
        #expect(PlaySessions.jump(newest, to: DateInterval(start: at(5, 0), end: at(6, 0))) == newest[3].id, "a day with no plays jumps to the nearest session")
        #expect(PlaySessions.jump([PlaySession<Play>](), to: dec11) == nil, "an empty list has nowhere to jump")
        let heads = PlaySessions.dayHeads(newest, order: .newest, calendar: calendar)
        #expect(heads[newest[0].id] == at(11, 0) && heads[newest[1].id] == nil, "the first session of a day starts that day's heading, the next one doesn't")
        #expect(heads[newest[2].id] == at(9, 0) && heads[newest[3].id] == at(1, 0), "every other day gets its own heading")
        #expect(PlaySessions.dayHeads(newest, order: .listening, calendar: calendar).isEmpty, "sessions sorted by listening time have no day headings")
    }

    @Test func exactGapStaysOneSession() {
        let first = Play(listenedArtist: "Queen", playedAt: at(5, 10), heardSeconds: 0)
        let atGap = Play(listenedArtist: "Queen", playedAt: at(5, 10).addingTimeInterval(SessionTracker.idleGap), heardSeconds: 0)
        let pastGap = Play(listenedArtist: "Queen", playedAt: at(5, 10).addingTimeInterval(SessionTracker.idleGap + 1), heardSeconds: 0)
        #expect(PlaySessions.group([atGap, first], headers: []).count == 1, "a play that starts exactly the idle gap after the last one ended stays in its session")
        #expect(PlaySessions.group([pastGap, first], headers: []).count == 2, "a play that starts a second past the idle gap starts a new session")
    }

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

    private func playing(from origin: SessionOrigin) -> PlayerSnapshot {
        PlayerSnapshot(queue: ["a", "b"], listOrder: [], position: 0, elapsed: 0, shuffled: false,
                       repeatMode: .off, isPlaying: true, origin: origin)
    }

    @Test func aPlaylistRenamedWhileItPlaysKeepsItsNewName() {
        var tracker = SessionTracker()
        _ = tracker.observe(playing(from: SessionOrigin(kind: .playlist, id: "p1", name: "Road")), at: start)
        _ = tracker.observe(playing(from: SessionOrigin(kind: .playlist, id: "p1", name: "Night")), at: start.addingTimeInterval(30))
        #expect(tracker.active?.origin?.name == "Night", "a playlist renamed while it plays names the session as it is now")
        _ = tracker.observe(playing(from: SessionOrigin(kind: .playlist, id: "p2", name: "Gym")), at: start.addingTimeInterval(60))
        #expect(tracker.active?.origin?.name == "Night", "another playlist never takes over the session's origin")
        _ = tracker.observe(playing(from: SessionOrigin(kind: .album, id: nil, name: "Other")), at: start.addingTimeInterval(90))
        #expect(tracker.active?.origin?.name == "Night", "an album never takes over a playlist's session")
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
        let fresh = try #require(result.tracker.active, "a new session is playing after a pause past the idle gap")
        #expect(fresh.startedAt == start.addingTimeInterval(60 + SessionTracker.idleGap + 1), "the new session starts when playing resumed")
        #expect(fresh.id != closed.id, "the new session is not the closed one")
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
