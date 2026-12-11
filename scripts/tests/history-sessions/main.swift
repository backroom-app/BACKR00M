import Foundation

var failures = 0

@MainActor func check(_ condition: Bool, _ what: String, line: Int = #line) {
    if !condition {
        failures += 1
        print("FAIL line \(line): \(what)")
    }
}

struct Play: ListenedPlay, Identifiable, Sendable {
    let id = UUID()
    let listenedArtist: String
    let playedAt: Date
    let heardSeconds: TimeInterval
}

let calendar: Calendar = {
    var made = Calendar(identifier: .gregorian)
    made.timeZone = TimeZone(identifier: "America/New_York") ?? made.timeZone
    made.firstWeekday = 1
    return made
}()
let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: 21))!
@MainActor func at(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
    calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
}
@MainActor func saved(_ start: Date, _ end: Date, origin: String? = nil, parent: UUID? = nil) -> SessionHeader {
    var made = ListeningSession(id: UUID(), parent: parent, startedAt: start, endedAt: end, heard: end.timeIntervalSince(start))
    made.origin = origin.map { SessionOrigin(kind: .playlist, id: nil, name: $0) }
    return SessionHeader(made, chunk: SessionCalendar.chunk(for: start))
}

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
check(grouped.count == 4, "plays fall into four sessions: the evening, the gym, the road trip and the old night")
check(grouped.map(\.plays.count) == [3, 3, 1, 2], "every play is in exactly one session, newest session first")
check(grouped.reduce(0) { $0 + $1.plays.count } == plays.count, "no play is lost or shown twice")
check(grouped[1].header?.id == gym.id && grouped[2].header?.id == road.id, "plays inside a saved session go to it, also one saved a few minutes after it ended")
check(grouped[0].header == nil && grouped[3].header == nil, "plays with no saved session are grouped by the 30-minute gap")
check(grouped[0].plays.first?.listenedArtist == "Queen", "a session lists its plays newest first")
check(PlaySessions.group([plays[3], plays[5]], headers: []).count == 1, "plays 25 minutes apart stay one session")
check(PlaySessions.group([plays[2], plays[3]], headers: []).count == 2, "plays hours apart are two sessions")

let listing = PlaySessions.listing(plays, headers: [gym, road], key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .newest, artist: nil), calendar: calendar)
check(listing.titles[grouped[1].id] == "Gym", "a saved session keeps its name")
check(listing.titles[grouped[0].id] == "Evening Session", "a session with no saved name is named after the time of day")
check(listing.continued[grouped[2].id]?.hasPrefix("Resumed from Gym") == true, "a resumed session says where it came from")
let orphan = saved(at(2, 9), at(2, 10), parent: UUID())
let lost = PlaySessions.listing([Play(listenedArtist: "Queen", playedAt: at(2, 9, 30), heardSeconds: 200)], headers: [orphan],
                                key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .newest, artist: nil))
check(lost.continued[orphan.id.uuidString] == "Resumed from an earlier session", "a resumed session whose start is gone says so")
check(listing.continued[grouped[1].id] == nil, "a fresh session is not marked as resumed")
let oldest = PlaySessions.listing(plays, headers: [gym, road], key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .oldest, artist: nil))
check(oldest.sessions.map(\.id) == grouped.reversed().map(\.id), "Oldest turns the order around")
let most = PlaySessions.listing(plays, headers: [gym, road], key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .listening, artist: nil))
check(most.sessions.first?.id == grouped[1].id, "Most Listening puts the longest session first")
let queen = PlaySessions.listing(plays, headers: [gym, road], key: PlaySessions.Key(plays: 0, sessions: 0, current: nil, order: .newest, artist: "QUEEN"))
check(queen.sessions.map(\.id) == [grouped[0].id, grouped[1].id, grouped[3].id], "an artist keeps only sessions with that artist, ignoring letter case")
check(queen.sessions.allSatisfy { $0.plays.allSatisfy { $0.listenedArtist == "Queen" } }, "an artist shows only that artist's plays")
let playing = PlaySessions.listing(plays, headers: [road], key: PlaySessions.Key(plays: 0, sessions: 0, current: gym, order: .newest, artist: nil))
check(playing.currentID == gym.id.uuidString && playing.sessions.contains { $0.id == gym.id.uuidString }, "the session playing now is in the list and marked")

check(SessionFolds.startsOpen(at(11, 20), now: now, calendar: calendar), "today's sessions start open")
check(SessionFolds.startsOpen(at(6, 12), now: now, calendar: calendar), "this week's sessions start open (the week started Sunday)")
check(!SessionFolds.startsOpen(at(5, 23), now: now, calendar: calendar), "last week's sessions start closed")
check(!SessionFolds.startsOpen(at(1, 22), now: now, calendar: calendar), "older sessions start closed")
var folds = SessionFolds()
check(folds.isOpen("a", end: at(11, 20), now: now, calendar: calendar), "a session from today is open until it is tapped")
folds.toggle("a")
check(!folds.isOpen("a", end: at(11, 20), now: now, calendar: calendar), "tapping today's arrow closes it")
folds.toggle("b")
check(folds.isOpen("b", end: at(1, 22), now: now, calendar: calendar), "tapping an old session's arrow opens it")
folds.toggle("a")
check(folds.isOpen("a", end: at(11, 20), now: now, calendar: calendar), "tapping again opens it again")

check(HistoryText.sessionLine(start: at(11, 20), songs: 3, heard: 355, now: now, calendar: calendar).hasSuffix(" · 3 songs · 6 min"), "a session line ends in its songs and time")

let newest = PlaySessions.order(grouped, by: .newest)
let dec11 = DateInterval(start: at(11, 0), end: at(12, 0))
check(PlaySessions.jump(newest, to: dec11) == newest[0].id, "holding a day's bar jumps to that day's first session in the list")
check(PlaySessions.jump(newest, to: DateInterval(start: at(9, 0), end: at(10, 0))) == road.id.uuidString, "holding Dec 9 jumps to the road trip")
check(PlaySessions.jump(newest, to: DateInterval(start: at(5, 0), end: at(6, 0))) == newest[3].id, "a day with no plays jumps to the nearest session")
check(PlaySessions.jump([PlaySession<Play>](), to: dec11) == nil, "an empty list has nowhere to jump")
let heads = PlaySessions.dayHeads(newest, order: .newest, calendar: calendar)
check(heads[newest[0].id] == at(11, 0) && heads[newest[1].id] == nil, "the first session of a day starts that day's heading, the next one doesn't")
check(heads[newest[2].id] == at(9, 0) && heads[newest[3].id] == at(1, 0), "every other day gets its own heading")
check(PlaySessions.dayHeads(newest, order: .listening, calendar: calendar).isEmpty, "sessions sorted by listening time have no day headings")

exit(failures == 0 ? 0 : 1)
