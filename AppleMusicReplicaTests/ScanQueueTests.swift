import XCTest
@testable import Backroom

final class ScanQueueTests: XCTestCase {
    func testForcedRequestDuringAScanRunsOneMoreScan() {
        var queue = ScanQueue()
        XCTAssertTrue(queue.request(forced: true))
        XCTAssertFalse(queue.request(forced: true))
        XCTAssertFalse(queue.request(forced: true))
        XCTAssertTrue(queue.finish())
        XCTAssertTrue(queue.isRunning)
        XCTAssertFalse(queue.finish())
        XCTAssertFalse(queue.isRunning)
    }

    func testUnforcedRequestDuringAScanAddsNoScan() {
        var queue = ScanQueue()
        XCTAssertTrue(queue.request(forced: false))
        XCTAssertFalse(queue.request(forced: false))
        XCTAssertFalse(queue.finish())
        XCTAssertTrue(queue.request(forced: true))
    }
}
