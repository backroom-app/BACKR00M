import Foundation
import Testing
@testable import BackroomCore

struct SessionArtistsTests {
    private struct Play: ListenedPlay {
        let listenedArtist: String
        let playedAt: Date
        let heardSeconds: TimeInterval
    }

    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func header(length: TimeInterval = 3600) -> SessionHeader {
        let made = ListeningSession(id: UUID(), parent: nil, startedAt: start, endedAt: start.addingTimeInterval(length), heard: length)
        return SessionHeader(made, chunk: "c")
    }

    @Test func windowRunsFromStartToFiveMinutesAfterEnd() {
        let head = header()
        let window = SessionArtists.window(head)
        #expect(window.lowerBound == start, "the window starts when the session started")
        #expect(window.upperBound == start.addingTimeInterval(3600 + 300), "the window ends five minutes after the session ended")
    }

    @Test func playsOnTheWindowEdgesCountAndOutsideOnesDoNot() {
        let head = header()
        let plays = [
            Play(listenedArtist: "Before", playedAt: start.addingTimeInterval(-1), heardSeconds: 10),
            Play(listenedArtist: "AtStart", playedAt: start, heardSeconds: 10),
            Play(listenedArtist: "AtEnd", playedAt: start.addingTimeInterval(3900), heardSeconds: 10),
            Play(listenedArtist: "After", playedAt: start.addingTimeInterval(3901), heardSeconds: 10)
        ]
        let names = Set(SessionArtists.artists(in: head, entries: plays).map(\.name))
        #expect(names == ["AtStart", "AtEnd"], "a play exactly at the start and at the late-record limit counts, one second outside does not")
    }

    @Test func secondsAddUpPerArtistIgnoringCaseAndSortByTime() throws {
        let head = header()
        let plays = [
            Play(listenedArtist: "Queen", playedAt: start.addingTimeInterval(10), heardSeconds: 100),
            Play(listenedArtist: "ABBA", playedAt: start.addingTimeInterval(20), heardSeconds: 250),
            Play(listenedArtist: "QUEEN", playedAt: start.addingTimeInterval(30), heardSeconds: 200),
            Play(listenedArtist: "", playedAt: start.addingTimeInterval(40), heardSeconds: 999)
        ]
        let result = SessionArtists.artists(in: head, entries: plays)
        try #require(result.count == 2, "two artists remain after merging case and dropping the blank name")
        #expect(result[0].name == "Queen", "the artist with more total seconds comes first")
        #expect(result[0].seconds == 300, "plays of one artist spelled in different case add up")
        #expect(result[1].name == "ABBA" && result[1].seconds == 250, "the second artist keeps its own total")
    }

    @Test func artistsWithEqualTimeSortByName() {
        let head = header()
        let names = ["queen", "Bach", "ABBA", "Cher", "beyoncé", "Adele", "Muse", "Drake", "Elvis", "Sade", "Toto", "Yes"]
        let plays = names.enumerated().map { Play(listenedArtist: $1, playedAt: start.addingTimeInterval(Double($0)), heardSeconds: 60) }
        let sorted = ["ABBA", "Adele", "Bach", "beyoncé", "Cher", "Drake", "Elvis", "Muse", "queen", "Sade", "Toto", "Yes"]
        #expect(SessionArtists.artists(in: head, entries: plays).map(\.name) == sorted, "artists with the same time are listed A to Z, ignoring case")
        #expect(SessionArtists.artists(in: head, entries: plays.reversed()).map(\.name) == sorted, "the order does not depend on the order the plays were recorded")
    }

    @Test func namesSortByPlayCountThenByName() {
        let at = start
        let plays = [
            Play(listenedArtist: "Bach", playedAt: at, heardSeconds: 1),
            Play(listenedArtist: "Queen", playedAt: at, heardSeconds: 1),
            Play(listenedArtist: "queen", playedAt: at, heardSeconds: 1),
            Play(listenedArtist: "ABBA", playedAt: at, heardSeconds: 1),
            Play(listenedArtist: "ABBA", playedAt: at, heardSeconds: 1),
            Play(listenedArtist: "Cher", playedAt: at, heardSeconds: 1),
            Play(listenedArtist: "", playedAt: at, heardSeconds: 1)
        ]
        #expect(SessionArtists.names(plays) == ["ABBA", "Queen", "Bach", "Cher"], "most plays first, ties by name, case merged, blanks dropped")
    }

    @Test func nothingPlayedGivesNothing() {
        let none: [Play] = []
        #expect(SessionArtists.artists(in: header(), entries: none).isEmpty, "no plays give no artists")
        #expect(SessionArtists.names(none).isEmpty, "no plays give no names")
    }
}
