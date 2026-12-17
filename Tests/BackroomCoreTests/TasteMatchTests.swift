import Foundation
import Testing
@testable import BackroomCore

struct TasteMatchTests {
    @Test func readsTheServerAnswer() throws {
        let json = #"{"status":"ok","score":72,"artists":[{"name":"SZA"}],"songs":[{"title":"Saturn","artist":"SZA"}]}"#
        let match = try JSONDecoder().decode(TasteMatch.self, from: Data(json.utf8))
        #expect(match == TasteMatch(status: .ok, score: 72, artists: [.init(name: "SZA")], songs: [.init(title: "Saturn", artist: "SZA")]))
        #expect(match.ring == 0.72)
        #expect(match.percent == "72%")
    }

    @Test func ghostAndFewHaveNoScore() throws {
        for status in ["ghost", "few"] {
            let match = try JSONDecoder().decode(TasteMatch.self, from: Data(#"{"status":"\#(status)"}"#.utf8))
            #expect(match.ring == 0, "no ring without a comparison")
            #expect(match.percent == "–")
            #expect(match.artists.isEmpty && match.songs.isEmpty)
        }
        #expect(TasteMatch(status: .ghost, score: 50).ring == 0, "a ghost or too-few answer never draws a ring, even with a score in it")
        #expect(TasteMatch(status: .few, score: 50).percent == "–")
        #expect(TasteMatch(status: .ghost).words(friend: "Maya").contains("ghost mode"))
        #expect(TasteMatch(status: .few).words(friend: "Maya").contains("20 plays in the last 90 days"),
                "the words name the server's limits (compare_taste: 20 plays, 90 days)")
    }

    @Test func scoreStaysAPercent() throws {
        let high = try JSONDecoder().decode(TasteMatch.self, from: Data(#"{"status":"ok","score":140}"#.utf8))
        let low = try JSONDecoder().decode(TasteMatch.self, from: Data(#"{"status":"ok","score":-3}"#.utf8))
        #expect(high.score == 100 && low.score == 0, "the ring never overflows or runs backwards")
    }

    @Test func wordsFollowTheScore() {
        #expect(TasteMatch(status: .ok, score: 80).words(friend: "Maya") == "You and Maya are taste twins.")
        #expect(TasteMatch(status: .ok, score: 79).words(friend: "Maya") == "You and Maya have a lot in common.")
        #expect(TasteMatch(status: .ok, score: 60).words(friend: "Maya") == "You and Maya have a lot in common.")
        #expect(TasteMatch(status: .ok, score: 35).words(friend: "Maya") == "You and Maya meet in the middle.")
        #expect(TasteMatch(status: .ok, score: 34).words(friend: "Maya") == "You and Maya live in different worlds.")
        #expect(TasteMatch(status: .ok, score: 0).words(friend: "Maya") == "You and Maya share nothing yet.")
    }
}
