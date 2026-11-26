import XCTest
@testable import Backroom

final class CancellationTests: XCTestCase {
    func testCancelledWebRequestIsACancellation() {
        XCTAssertTrue(URLError(.cancelled).isCancellation)
        XCTAssertTrue(CancellationError().isCancellation)
    }

    func testOtherFailuresAreNotCancellations() {
        XCTAssertFalse(URLError(.notConnectedToInternet).isCancellation)
        XCTAssertFalse(URLError(.timedOut).isCancellation)
    }
}
