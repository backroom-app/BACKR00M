import XCTest
@testable import Backroom

final class EdgePickerHitTests: XCTestCase {
    private let origin = CGPoint(x: 390, y: 400)
    private func pick(_ dx: CGFloat, _ dy: CGFloat) -> Int? {
        EdgePickerHit.row(at: CGPoint(x: origin.x - dx, y: origin.y + dy), origin: origin,
                          count: 3, rowHeight: 48)
    }
    private func dismissed(_ dx: CGFloat) -> Bool {
        EdgePickerHit.dismisses(at: CGPoint(x: origin.x - dx, y: origin.y), origin: origin)
    }

    /// At the start point, or above it: nothing.
    func testStartAndAbovePickNothing() {
        XCTAssertNil(pick(30, 0))
        XCTAssertNil(pick(30, 10))
        XCTAssertNil(pick(30, -80))
    }

    /// Each step down picks the next row, past the bottom stays on the last.
    func testSlidingDownStepsThroughRows() {
        XCTAssertEqual(pick(30, 30), 0)
        XCTAssertEqual(pick(30, 80), 1)
        XCTAssertEqual(pick(30, 130), 2)
        XCTAssertEqual(pick(30, 400), 2)
    }

    /// Left and right drift don't matter while sliding down.
    func testSidewaysDriftKeepsRow() {
        XCTAssertEqual(pick(0, 80), 1)
        XCTAssertEqual(pick(-10, 80), 1)
        XCTAssertEqual(pick(100, 80), 1)
    }

    /// Swiping well to the left closes the menu; a normal pull in doesn't.
    func testFarLeftDismisses() {
        XCTAssertFalse(dismissed(40))
        XCTAssertFalse(dismissed(100))
        XCTAssertTrue(dismissed(160))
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
