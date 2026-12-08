import XCTest
@testable import Backroom

final class PageSwipeCatchTests: XCTestCase {
    /// Swipe to page 2, then swipe again while it is still sliding in:
    /// the second swipe goes on to page 3, not back to page 2.
    func testQuickSecondSwipeGoesToTheNextPage() {
        var drag = PageSwipeDrag()
        drag.pageWidth = 400
        let t0 = Date()
        _ = drag.changed(-200, index: 0, count: 4, now: t0)
        XCTAssertEqual(drag.ended(velocity: -2000, index: 0, count: 4, now: t0).target, 1)

        // New touch 50 ms later, mid-slide.
        let t1 = t0.addingTimeInterval(0.05)
        let index = drag.catchLanding(now: t1) ?? 0
        XCTAssertEqual(index, 1)
        _ = drag.changed(-200, index: index, count: 4, now: t1)
        XCTAssertEqual(drag.ended(velocity: -2000, index: index, count: 4, now: t1).target, 2)
    }

    /// Catching a sliding page and swiping back returns to where it came from.
    func testCatchAndSwipeBackReturns() {
        var drag = PageSwipeDrag()
        drag.pageWidth = 400
        let t0 = Date()
        _ = drag.changed(-200, index: 0, count: 4, now: t0)
        _ = drag.ended(velocity: -2000, index: 0, count: 4, now: t0)
        let t1 = t0.addingTimeInterval(0.05)
        let index = drag.catchLanding(now: t1) ?? 0
        _ = drag.changed(300, index: index, count: 4, now: t1)
        XCTAssertEqual(drag.ended(velocity: 2000, index: index, count: 4, now: t1).target, 0)
    }

    /// No slide in progress: nothing to catch.
    func testNothingToCatchWhenStill() {
        var drag = PageSwipeDrag()
        XCTAssertNil(drag.catchLanding())
    }
}
