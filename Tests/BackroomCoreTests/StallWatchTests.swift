import Foundation
import Testing
@testable import BackroomCore

struct StallWatchTests {
    @Test func aSongThatStopsOnItsOwnIsPlayedAgainOnceBuffered() {
        var watch = StallWatch()
        #expect(watch.step(engine: .paused, wantsToPlay: true, buffered: false, atEnd: false, now: 0) == .wait,
                "a song the engine paused by itself is waited on, not shown as paused")
        #expect(watch.isStalled)
        #expect(watch.step(engine: .paused, wantsToPlay: true, buffered: true, atEnd: false, now: 0.4) == .retry,
                "once audio is buffered it plays again (owner: song pauses by itself right at the start)")
        #expect(watch.step(engine: .paused, wantsToPlay: true, buffered: true, atEnd: false, now: 0.6) == .wait,
                "never two retries within a second")
        #expect(watch.step(engine: .paused, wantsToPlay: true, buffered: true, atEnd: false, now: 1.5) == .retry)
        #expect(watch.tries == 2)
    }

    @Test func playingAgainEndsTheStall() {
        var watch = StallWatch()
        _ = watch.step(engine: .paused, wantsToPlay: true, buffered: false, atEnd: false, now: 0)
        #expect(watch.step(engine: .playing, wantsToPlay: true, buffered: true, atEnd: false, now: 3) == .none)
        #expect(!watch.isStalled && watch.tries == 0)
    }

    @Test func aPauseTheListenerAskedForIsNeverUndone() {
        var watch = StallWatch()
        #expect(watch.step(engine: .paused, wantsToPlay: false, buffered: true, atEnd: false, now: 0) == .none)
        #expect(!watch.isStalled, "tapping pause is a pause, not a stall (owner: tapping play repauses it)")
    }

    @Test func theEndOfASongIsNotAStall() {
        var watch = StallWatch()
        #expect(watch.step(engine: .paused, wantsToPlay: true, buffered: true, atEnd: true, now: 0) == .none)
    }

    @Test func anEngineStillWaitingIsLeftToLoad() {
        var watch = StallWatch()
        #expect(watch.step(engine: .waiting, wantsToPlay: true, buffered: true, atEnd: false, now: 0) == .wait)
        #expect(watch.step(engine: .waiting, wantsToPlay: true, buffered: true, atEnd: false, now: 5) == .wait)
    }

    @Test func aStallThatNeverEndsIsShownAsAnError() {
        var watch = StallWatch()
        _ = watch.step(engine: .waiting, wantsToPlay: true, buffered: false, atEnd: false, now: 0)
        #expect(watch.step(engine: .waiting, wantsToPlay: true, buffered: false, atEnd: false, now: StallWatch.giveUpAfter - 0.1) == .wait)
        #expect(watch.step(engine: .waiting, wantsToPlay: true, buffered: false, atEnd: false, now: StallWatch.giveUpAfter) == .giveUp,
                "a stall is retried or shown as an error, never left silent (owner #46)")
        #expect(!watch.isStalled)
        #expect(PlainReason.playFailure(StallError(), provider: "YouTube Music", online: true)
                == "YouTube Music isn't working right now. The song stopped loading.")
    }

    @Test func aStallWithNothingBufferedStillTriesAfterASecond() {
        var watch = StallWatch()
        #expect(watch.step(engine: .paused, wantsToPlay: true, buffered: false, atEnd: false, now: 0) == .wait)
        #expect(watch.step(engine: .paused, wantsToPlay: true, buffered: false, atEnd: false, now: StallWatch.retryGap) == .retry)
    }
}
