import Foundation
import Testing
@testable import BackroomCore

struct LockScreenSyncTests {
    @Test func aPauseThePlayerMadeByItselfReachesTheLockScreen() {
        let playing = LockScreenSync.state(trackID: "a", showsPlaying: true, playbackRate: 1, elapsed: 30)
        let paused = LockScreenSync.state(trackID: "a", showsPlaying: false, playbackRate: 1, elapsed: 30)
        #expect(paused.rate == 0)
        #expect(LockScreenSync.pushesOnTick(paused, over: playing, showsPlaying: false, advancing: false),
                "the lock screen never keeps showing playing after the app shows paused (owner, Dec 16)")
    }

    @Test func aResumeReachesTheLockScreen() {
        let paused = LockScreenSync.state(trackID: "a", showsPlaying: false, playbackRate: 1, elapsed: 30)
        let playing = LockScreenSync.state(trackID: "a", showsPlaying: true, playbackRate: 1, elapsed: 30)
        #expect(LockScreenSync.pushesOnTick(playing, over: paused, showsPlaying: true, advancing: true))
    }

    @Test func nothingChangedPushesNothing() {
        let paused = LockScreenSync.state(trackID: "a", showsPlaying: false, playbackRate: 1, elapsed: 30.4)
        let same = LockScreenSync.state(trackID: "a", showsPlaying: false, playbackRate: 1, elapsed: 30.9)
        #expect(!LockScreenSync.pushesOnTick(same, over: paused, showsPlaying: false, advancing: false))
        let playing = LockScreenSync.state(trackID: "a", showsPlaying: true, playbackRate: 1, elapsed: 30.4)
        let later = LockScreenSync.state(trackID: "a", showsPlaying: true, playbackRate: 1, elapsed: 30.9)
        #expect(!LockScreenSync.pushesOnTick(later, over: playing, showsPlaying: true, advancing: true),
                "while playing, iOS runs the clock itself between seconds")
    }

    @Test func aLoadingSongKeepsTheLockScreenClockStill() {
        let loading = LockScreenSync.state(trackID: "a", showsPlaying: true, playbackRate: 1, elapsed: 30.2)
        let stillLoading = LockScreenSync.state(trackID: "a", showsPlaying: true, playbackRate: 1, elapsed: 30.2)
        #expect(LockScreenSync.pushesOnTick(stillLoading, over: loading, showsPlaying: true, advancing: false),
                "while the song shows playing but is not moving, its time is written again so the lock screen does not run ahead")
    }

    @Test func theLockScreenShowsWhatTheAppShows() {
        #expect(LockScreenSync.state(trackID: "a", showsPlaying: true, playbackRate: 1.5, elapsed: 0).rate == 1.5,
                "the chosen speed, never a fixed 1")
        #expect(LockScreenSync.state(trackID: "a", showsPlaying: false, playbackRate: 1.5, elapsed: 0).rate == 0)
        #expect(LockScreenSync.state(trackID: "a", showsPlaying: true, playbackRate: 1, elapsed: 0)
                != LockScreenSync.state(trackID: "b", showsPlaying: true, playbackRate: 1, elapsed: 0))
    }

    @Test func playAndPauseSetAStateAndToggleFollowsWhatIsShown() {
        for shown in [true, false] {
            #expect(LockScreenSync.wantsPlaying(after: .play, showsPlaying: shown), "Play always plays")
            #expect(!LockScreenSync.wantsPlaying(after: .pause, showsPlaying: shown), "Pause always pauses")
            #expect(LockScreenSync.wantsPlaying(after: .toggle, showsPlaying: shown) == !shown,
                    "the headphone toggle does the opposite of what the app shows, like its own button")
        }
    }
}
