import Foundation
import Testing
@testable import BackroomCore

struct SearchRepeatTests {
    @Test func beginRules() {
        var r = SearchRepeat()
        let ran1 = r.begin("drake")
        #expect(ran1, "a first search runs")
        r.finish("drake", answered: true)
        let ran2 = r.begin("drake")
        #expect(!ran2, "reopening Search on a finished search keeps its results instead of searching again")
        let ran3 = r.begin("drak")
        #expect(ran3, "a different query searches")
        let ran4 = r.begin("drake")
        #expect(ran4, "coming back to a query after another one started searches again")
        r.finish("drake", answered: true)
        let ran5 = r.begin("")
        #expect(ran5, "clearing the field runs")
        let ran6 = r.begin("drake")
        #expect(ran6, "after clearing, the same query searches again")
        var unfinished = SearchRepeat()
        let ran7 = unfinished.begin("drake")
        #expect(ran7, "a search runs")
        let ran8 = unfinished.begin("drake")
        #expect(ran8, "a search that never finished runs again on reopen")
        var offline = SearchRepeat()
        let ran9 = offline.begin("drake")
        #expect(ran9, "a search runs offline")
        offline.finish("drake", answered: false)
        let ran10 = offline.begin("drake")
        #expect(ran10, "a search no source answered runs again on reopen or the Search key")
    }

    @Test func reuse() {
        #expect(SearchRepeat.reuses(finished: true, age: 60), "a finished round is reused when the query comes back within minutes")
        #expect(!SearchRepeat.reuses(finished: false, age: 1), "a round cut short (no albums yet, or padded from an older copy) is searched again")
        #expect(!SearchRepeat.reuses(finished: true, age: SearchRepeat.reuseFor), "a finished round is searched again after five minutes")
        #expect(SearchRepeat.reuseFor == 5 * 60, "finished rounds are reused for five minutes")
    }

    @Test func finishedRounds() {
        #expect(SearchRepeat.finished(complete: true, albums: true, spotifyWanted: false, spotifyAnswered: false),
                "a round where every source answered is finished when Spotify is off")
        #expect(SearchRepeat.finished(complete: true, albums: true, spotifyWanted: true, spotifyAnswered: true),
                "a round with Spotify's order is finished when Spotify is on")
        #expect(!SearchRepeat.finished(complete: true, albums: true, spotifyWanted: true, spotifyAnswered: false),
                "a round whose Spotify call failed is searched again, so a repeat can pick up Spotify's order")
        #expect(!SearchRepeat.finished(complete: false, albums: true, spotifyWanted: false, spotifyAnswered: false),
                "a round a source did not answer is not finished")
        #expect(!SearchRepeat.finished(complete: true, albums: false, spotifyWanted: false, spotifyAnswered: false),
                "a round without the album search is not finished")
    }
}
