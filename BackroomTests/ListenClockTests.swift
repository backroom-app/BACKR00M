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

    func testScrubbingToTheEndDoesNotCount() {
        var clock = ListenClock()
        clock.jumped(to: 180)
        clock.played(to: 180.2)
        XCTAssertFalse(PlayCount.counts(clock.take() ?? 0))
    }

    func testAPlayIsTakenOnce() {
        var clock = ListenClock()
        listened(&clock, from: 0, to: 150)
        XCTAssertEqual(clock.take() ?? 0, 150, accuracy: 0.01)
        XCTAssertNil(clock.take())
    }

    func testAPlayUnderTenSecondsIsKeptButDoesNotCount() {
        var clock = ListenClock()
        listened(&clock, from: 0, to: 9)
        let heard = clock.take()
        XCTAssertNotNil(heard)
        XCTAssertFalse(PlayCount.counts(heard ?? 0))
    }

    func testTenSecondsCounts() {
        var clock = ListenClock()
        listened(&clock, from: 0, to: 10.5)
        XCTAssertTrue(PlayCount.counts(clock.take() ?? 0))
    }

    func testASongNeverHeardIsNotAPlay() {
        var clock = ListenClock()
        clock.jumped(to: 60)
        XCTAssertNil(clock.take())
    }

    func testLastFMThresholdIsHalfTheSongOrFourMinutes() {
        XCTAssertEqual(PlaybackRules.listenThreshold(duration: 200), 100)
        XCTAssertEqual(PlaybackRules.listenThreshold(duration: 1200), 240)
    }
}
