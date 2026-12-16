import Foundation
import Testing
@testable import BackroomCore

struct ImportWindowTests {
    @Test func aWindowStartsAsManySongsAsItIsWide() {
        var window = ImportWindow(count: 10, width: 4)
        #expect(window.start() == [0, 1, 2, 3])
        #expect(window.start().isEmpty, "no more than the width are asked at once")
        var short = ImportWindow(count: 2, width: 4)
        #expect(short.start() == [0, 1])
        var none = ImportWindow(count: 0, width: 4)
        #expect(none.start().isEmpty && none.isDone)
    }

    @Test func answersAreHandedBackInTheListsOrder() {
        var window = ImportWindow(count: 5, width: 3)
        _ = window.start()
        #expect(window.land(2).isEmpty, "the third song's answer waits for the first two, so the playlist keeps its order")
        #expect(window.start() == [3], "a landed song frees its place for the next one")
        #expect(window.land(0) == [0])
        #expect(window.land(1) == [1, 2])
        #expect(window.start() == [4])
        #expect(window.land(4).isEmpty)
        #expect(window.land(3) == [3, 4])
        #expect(window.isDone)
    }

    @Test func aStrayOrRepeatedAnswerIsIgnored() {
        var window = ImportWindow(count: 3, width: 2)
        _ = window.start()
        #expect(window.land(0) == [0])
        #expect(window.land(0).isEmpty, "an answer handed out once is not handed out again")
        #expect(window.land(2).isEmpty, "a song not started yet cannot land")
        #expect(window.land(-1).isEmpty)
        #expect(window.inFlight == 1)
    }

    @Test func songsAreMatchedSeveralAtOnce() {
        #expect(ImportWindow.songsAtOnce >= 4, "owner, Dec 16: 200 songs one search at a time is slow; a module answers several at once")
        var window = ImportWindow(count: 200)
        #expect(window.start().count == ImportWindow.songsAtOnce)
    }

    @Test func refusalsDuringOneHoldCountAsOne() {
        let start = Date(timeIntervalSince1970: 1_000_000)
        var pace = ImportPace(now: start)
        for _ in 0..<ImportWindow.songsAtOnce { pace.refused(retryAfter: 30, now: start) }
        #expect(!pace.givenUp, "the songs that were in flight when the module said wait are one refusal, not one each")
        #expect(pace.refusals == 1)
        pace.refused(retryAfter: 30, now: start.addingTimeInterval(31))
        #expect(pace.refusals == 2, "a refusal after the wait is over counts again")
    }
}
