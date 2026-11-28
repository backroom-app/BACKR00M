import XCTest
@testable import Backroom

final class EdgePickerHitTests: XCTestCase {
    private let origin = CGPoint(x: 390, y: 400)
    private func pick(_ dx: CGFloat, _ dy: CGFloat) -> Int? {
        EdgePickerHit.row(at: CGPoint(x: origin.x - dx, y: origin.y + dy), origin: origin,
                          count: 3, rowHeight: row)
    }
    /// The box's left edge sits 260pt left of the start.
    private func dismissed(_ dx: CGFloat, _ dy: CGFloat = 0) -> Bool {
        EdgePickerHit.dismisses(at: CGPoint(x: origin.x - dx, y: origin.y + dy), origin: origin, panelReach: 260)
    }

    private let row = CGFloat(48)
    /// How far below the start the middle of row `n` is.
    private func middleOf(_ n: CGFloat) -> CGFloat { EdgePickerHit.startGap + row * (n + 0.5) }

    /// At the start point, or above it: nothing.
    func testStartAndAbovePickNothing() {
        XCTAssertNil(pick(30, 0))
        XCTAssertNil(pick(30, EdgePickerHit.startGap / 2))
        XCTAssertNil(pick(30, -80))
    }

    /// Each step down picks the next row, past the bottom stays on the last.
    func testSlidingDownStepsThroughRows() {
        XCTAssertEqual(pick(30, middleOf(0)), 0)
        XCTAssertEqual(pick(30, middleOf(1)), 1)
        XCTAssertEqual(pick(30, middleOf(2)), 2)
        XCTAssertEqual(pick(30, middleOf(6)), 2)
    }

    /// Left and right drift don't matter while sliding down.
    func testSidewaysDriftKeepsRow() {
        XCTAssertEqual(pick(0, middleOf(1)), 1)
        XCTAssertEqual(pick(-10, middleOf(1)), 1)
        XCTAssertEqual(pick(100, middleOf(1)), 1)
    }

    /// Only a swipe well past the box's left edge closes it; just left of
    /// the box, even far down, keeps it open.
    func testOnlyFarPastTheBoxDismisses() {
        XCTAssertFalse(dismissed(100))
        XCTAssertFalse(dismissed(290))
        XCTAssertFalse(dismissed(290, 200))
        XCTAssertTrue(dismissed(340))
    }

    /// The pull starts on the right edge in the upper middle, never the bottom half.
    func testStartBandIsUpperMiddleOnly() {
        let bounds = CGRect(x: 0, y: 0, width: 402, height: 874)
        XCTAssertTrue(EdgePickerHit.inStartBand(CGPoint(x: 395, y: 874 * 0.3), bounds: bounds))
        XCTAssertTrue(EdgePickerHit.inStartBand(CGPoint(x: 395, y: 874 * 0.45), bounds: bounds))
        XCTAssertFalse(EdgePickerHit.inStartBand(CGPoint(x: 395, y: 874 * 0.55), bounds: bounds))
        XCTAssertFalse(EdgePickerHit.inStartBand(CGPoint(x: 395, y: 874 * 0.8), bounds: bounds))
        XCTAssertFalse(EdgePickerHit.inStartBand(CGPoint(x: 395, y: 874 * 0.1), bounds: bounds))
        XCTAssertFalse(EdgePickerHit.inStartBand(CGPoint(x: 300, y: 874 * 0.4), bounds: bounds))
    }
}
