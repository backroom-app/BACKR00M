import XCTest
@testable import Backroom

final class ListenClockTests: XCTestCase {
    private func listened(_ clock: inout ListenClock, from start: TimeInterval, to end: TimeInterval) {
        var t = start
        while t < end {
            t = min(t + 0.2, end)
            clock.played(to: t)
        }
    }

    func testAForwardJumpIsNotListening() {
        var clock = ListenClock()
        listened(&clock, from: 0, to: 10)
        clock.jumped(to: 25)
        clock.played(to: 25.2)
        XCTAssertEqual(clock.heard, 10.2, accuracy: 0.01)
    }

    func testScrubbingToTheEndIsNotAListen() {
        var clock = ListenClock()
        clock.jumped(to: 180)
        clock.played(to: 180.2)
        XCTAssertNil(clock.take(duration: 200))
    }

    func testASongHeardPastHalfCountsOnce() {
        var clock = ListenClock()
        listened(&clock, from: 0, to: 150)
        XCTAssertEqual(clock.take(duration: 200) ?? 0, 150, accuracy: 0.01)
        XCTAssertNil(clock.take(duration: 200))
    }

    func testASongHeardUnderHalfDoesNotCount() {
        var clock = ListenClock()
        listened(&clock, from: 0, to: 60)
        XCTAssertNil(clock.take(duration: 200))
    }

    func testFourMinutesCountsForALongSong() {
        var clock = ListenClock()
        listened(&clock, from: 0, to: 241)
        XCTAssertNotNil(clock.take(duration: 1200))
    }

    func testThresholdIsHalfTheSongOrFourMinutes() {
        XCTAssertEqual(PlaybackRules.listenThreshold(duration: 200), 100)
        XCTAssertEqual(PlaybackRules.listenThreshold(duration: 1200), 240)
    }
}
