import XCTest
@testable import Backroom

final class EdgePickerHitTests: XCTestCase {
    private let origin = CGPoint(x: 390, y: 400)
    private func pick(_ dx: CGFloat, _ dy: CGFloat, current: Int? = nil) -> Int? {
        EdgePickerHit.sector(at: CGPoint(x: origin.x - dx, y: origin.y + dy), origin: origin,
                             count: 3, current: current, threshold: 24)
    }

    func testStraightLeftPicksMiddle() {
        XCTAssertEqual(pick(60, 0), 1)
        XCTAssertEqual(pick(60, 30), 1)
    }

    func testUpLeftPicksTop() {
        XCTAssertEqual(pick(30, -60), 0)
        XCTAssertEqual(pick(0, -60), 0)
    }

    func testDownLeftPicksBottom() {
        XCTAssertEqual(pick(30, 60), 2)
        XCTAssertEqual(pick(0, 200), 2)
    }

    /// Far away still counts: only the direction matters.
    func testFarAwayKeepsDirection() {
        XCTAssertEqual(pick(10, 400, current: 2), 2)
    }

    /// Back at the start point: nothing.
    func testNearStartPicksNothing() {
        XCTAssertNil(pick(10, 5))
        XCTAssertNil(pick(4, 3, current: 1))
    }

    /// A small drift back toward the start keeps the pick.
    func testSmallDriftBackKeepsPick() {
        XCTAssertEqual(pick(14, 0, current: 1), 1)
    }

    /// The pull can start well above or below the middle of the screen.
    func testStartBandCoversMiddleHalf() {
        let bounds = CGRect(x: 0, y: 0, width: 402, height: 874)
        XCTAssertTrue(EdgePickerHit.inStartBand(CGPoint(x: 395, y: 874 * 0.28), bounds: bounds))
        XCTAssertTrue(EdgePickerHit.inStartBand(CGPoint(x: 395, y: 874 * 0.72), bounds: bounds))
        XCTAssertFalse(EdgePickerHit.inStartBand(CGPoint(x: 395, y: 874 * 0.1), bounds: bounds))
        XCTAssertFalse(EdgePickerHit.inStartBand(CGPoint(x: 300, y: 437), bounds: bounds))
    }
}
