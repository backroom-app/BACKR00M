import Foundation
import Testing
@testable import BackroomCore

struct ListenClockTests {
    private static func listened(_ clock: inout ListenClock, from start: TimeInterval, to end: TimeInterval) {
        var t = start
        while t < end {
            t = min(t + 0.2, end)
            clock.played(to: t)
        }
    }

    @Test func aForwardJumpIsNotListening() {
        var clock = ListenClock()
        Self.listened(&clock, from: 0, to: 10)
        clock.jumped(to: 25)
        clock.played(to: 25.2)
        #expect(near(clock.heard, 10.2, within: 0.01), "a jump forward adds no heard time (heard \(clock.heard))")
    }

    @Test func scrubbingToTheEndDoesNotCount() {
        var clock = ListenClock()
        clock.jumped(to: 180)
        clock.played(to: 180.2)
        #expect(PlayCount.counts(clock.take() ?? 0) == false, "scrubbing to the end and hearing a moment is not a counted play")
    }

    @Test func aPlayIsTakenOnce() {
        var clock = ListenClock()
        Self.listened(&clock, from: 0, to: 150)
        #expect(near(clock.take() ?? 0, 150, within: 0.01), "a play is taken with its heard time")
        #expect(clock.take() == nil, "a play is taken once")
    }

    @Test func aPlayUnderTenSecondsIsKeptButDoesNotCount() {
        var clock = ListenClock()
        Self.listened(&clock, from: 0, to: 9)
        let heard = clock.take()
        #expect(heard != nil, "a play under 10 seconds is still taken")
        #expect(PlayCount.counts(heard ?? 0) == false, "a play under 10 seconds does not count")
    }

    @Test func tenSecondsCounts() {
        var clock = ListenClock()
        Self.listened(&clock, from: 0, to: 10.5)
        #expect(PlayCount.counts(clock.take() ?? 0), "a play past 10 seconds counts")
    }

    @Test func aSongNeverHeardIsNotAPlay() {
        var clock = ListenClock()
        clock.jumped(to: 60)
        #expect(clock.take() == nil, "a song that was never heard is not a play")
    }

    @Test func lastFMThresholdIsHalfTheSongOrFourMinutes() {
        #expect(PlaybackRules.listenThreshold(duration: 200) == 100, "Last.fm counts a short song at half its length")
        #expect(PlaybackRules.listenThreshold(duration: 1200) == 240, "Last.fm counts a long song at four minutes")
    }
}
