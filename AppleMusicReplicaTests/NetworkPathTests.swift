import XCTest
@testable import Backroom

final class NetworkPathTests: XCTestCase {
    func testWifiOnlyBlocksOnlyMeteredLinks() {
        XCTAssertTrue(NetworkPath.mayPreload(wifiOnly: false, metered: false))
        XCTAssertTrue(NetworkPath.mayPreload(wifiOnly: false, metered: true))
        XCTAssertTrue(NetworkPath.mayPreload(wifiOnly: true, metered: false))
        XCTAssertFalse(NetworkPath.mayPreload(wifiOnly: true, metered: true))
    }
}
