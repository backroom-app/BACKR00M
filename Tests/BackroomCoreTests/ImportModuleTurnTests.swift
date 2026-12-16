import Foundation
import Testing
@testable import BackroomCore

struct ImportModuleTurnTests {
    @Test func theTopModuleIsAskedFirstAndTheNextOnlyWhenItHasNoMatch() {
        var turn = ImportModuleTurn(order: ["youtube-music", "web-catalog", "soundcloud"])
        turn.newSong()
        #expect(turn.next == "youtube-music", "owner, Dec 15: songs come from whatever module is at the top of the user's list")
        turn.noMatch(in: "youtube-music")
        #expect(turn.next == "web-catalog", "the next module down is asked only when the top one has no match")
        turn.noMatch(in: "web-catalog")
        turn.noMatch(in: "soundcloud")
        #expect(turn.next == nil, "no module had it: the song is listed as not found")
        turn.newSong()
        #expect(turn.next == "youtube-music", "every song starts again at the top")
    }

    @Test func theUsersOrderIsKeptAsGiven() {
        let turn = ImportModuleTurn(order: ["soundcloud", "youtube-music", "soundcloud"])
        #expect(turn.order == ["soundcloud", "youtube-music"], "the user's saved order, each module once")
        #expect(turn.next == "soundcloud")
    }

    @Test func aModuleThatStoppedAnsweringIsSkippedForTheRestOfTheImport() {
        var turn = ImportModuleTurn(order: ["youtube-music", "web-catalog"])
        turn.giveUp(on: "youtube-music")
        turn.newSong()
        #expect(turn.next == "web-catalog")
        #expect(turn.anyLeft)
        turn.giveUp(on: "web-catalog")
        #expect(!turn.anyLeft, "with every module out, the import stops and says so")
        #expect(ImportModuleTurn(order: []).next == nil && !ImportModuleTurn(order: []).anyLeft)
    }

    @Test func theStopSaysWhichModulesStopped() {
        #expect(ImportModuleTurn.stopped(names: ["YouTube Music"]).hasPrefix("YouTube Music stopped answering."))
        #expect(ImportModuleTurn.stopped(names: ["A", "B", "C"]).hasPrefix("A, B and C stopped answering."))
        #expect(!ImportModuleTurn.stopped(names: []).contains("Apple"))
        #expect(!ImportModuleTurn.noModules.contains("Apple"))
    }

    @Test func songsMatchedAtOnceEachKeepTheirOwnPlaceInTheOrder() {
        var turn = ImportModuleTurn(order: ["youtube-music", "web-catalog"])
        #expect(turn.next(skipping: []) == "youtube-music")
        #expect(turn.next(skipping: ["youtube-music"]) == "web-catalog", "one song's miss moves only that song down the list")
        #expect(turn.next(skipping: []) == "youtube-music", "another song still starts at the top")
        turn.giveUp(on: "youtube-music")
        #expect(turn.next(skipping: []) == "web-catalog", "a module given up on is skipped by every song")
        #expect(turn.next(skipping: ["web-catalog"]) == nil)
    }
}
