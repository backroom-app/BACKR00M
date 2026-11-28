import XCTest
@testable import Backroom

final class EdgePickerHitTests: XCTestCase {
    private let origin = CGPoint(x: 390, y: 400)
    private func row(_ x: CGFloat, _ y: CGFloat, current: Int? = nil) -> Int? {
        EdgePickerHit.row(at: CGPoint(x: x, y: y), origin: origin, panelTop: 328, rowHeight: 48,
                          count: 3, current: current, threshold: 24)
    }

    func testMiddleOfRowPicksIt() {
        XCTAssertEqual(row(330, 400), 1)
    }

    /// Thumb sliding down past the last row keeps it picked.
    func testBelowLastRowKeepsLastRow() {
        XCTAssertEqual(row(330, 472 + 60, current: 2), 2)
    }

    /// Thumb sliding up past the first row keeps it picked.
    func testAboveFirstRowKeepsFirstRow() {
        XCTAssertEqual(row(330, 328 - 60, current: 0), 0)
    }

    /// Thumb drifting a little back toward the edge keeps the pick.
    func testSmallDriftBackKeepsPick() {
        XCTAssertEqual(row(375, 450, current: 2), 2)
    }

    /// Far past the panel or right back at the edge: nothing.
    func testFarAwayOrAtEdgePicksNothing() {
        XCTAssertNil(row(330, 472 + 200, current: 2))
        XCTAssertNil(row(388, 400, current: 1))
    }
}
