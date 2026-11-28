import XCTest
@testable import Backroom

final class EdgePickerHitTests: XCTestCase {
    private let origin = CGPoint(x: 390, y: 400)
    private func pick(_ dx: CGFloat, _ dy: CGFloat) -> Int? {
        EdgePickerHit.row(at: CGPoint(x: origin.x - dx, y: origin.y + dy), origin: origin,
                          count: 3, rowHeight: 48)
    }
    /// The box's left edge sits 260pt left of the start.
    private func dismissed(_ dx: CGFloat, _ dy: CGFloat = 0) -> Bool {
        EdgePickerHit.dismisses(at: CGPoint(x: origin.x - dx, y: origin.y + dy), origin: origin, panelReach: 260)
    }

    /// At the start point, or above it: nothing.
    func testStartAndAbovePickNothing() {
        XCTAssertNil(pick(30, 0))
        XCTAssertNil(pick(30, 40))
        XCTAssertNil(pick(30, -80))
    }

    /// Each step down picks the next row, past the bottom stays on the last.
    func testSlidingDownStepsThroughRows() {
        XCTAssertEqual(pick(30, 50), 0)
        XCTAssertEqual(pick(30, 100), 1)
        XCTAssertEqual(pick(30, 150), 2)
        XCTAssertEqual(pick(30, 400), 2)
    }

    /// Left and right drift don't matter while sliding down.
    func testSidewaysDriftKeepsRow() {
        XCTAssertEqual(pick(0, 100), 1)
        XCTAssertEqual(pick(-10, 100), 1)
        XCTAssertEqual(pick(100, 100), 1)
    }

    /// Only a swipe well past the box's left edge closes it; just left of
    /// the box, even far down, keeps it open.
    func testOnlyFarPastTheBoxDismisses() {
        XCTAssertFalse(dismissed(100))
        XCTAssertFalse(dismissed(290))
        XCTAssertFalse(dismissed(290, 200))
        XCTAssertTrue(dismissed(340))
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
