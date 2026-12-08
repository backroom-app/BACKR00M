import XCTest
@testable import Backroom

final class NetworkPathTests: XCTestCase {
    func testWifiOnlyBlocksOnlyMeteredLinks() {
        XCTAssertTrue(PlaybackRules.mayPreload(wifiOnly: false, metered: false, lowData: nil))
        XCTAssertTrue(PlaybackRules.mayPreload(wifiOnly: false, metered: true, lowData: nil))
        XCTAssertTrue(PlaybackRules.mayPreload(wifiOnly: true, metered: false, lowData: nil))
        XCTAssertFalse(PlaybackRules.mayPreload(wifiOnly: true, metered: true, lowData: nil))
    }

    func testUnknownLinkCountsAsMetered() {
        XCTAssertFalse(PlaybackRules.mayPreload(wifiOnly: true, metered: nil, lowData: nil))
        XCTAssertTrue(PlaybackRules.mayPreload(wifiOnly: false, metered: nil, lowData: nil))
    }

    func testLowDataModeCountsAsMeteredOnlyWithWifiOnly() {
        XCTAssertFalse(PlaybackRules.mayPreload(wifiOnly: true, metered: false, lowData: true))
        XCTAssertTrue(PlaybackRules.mayPreload(wifiOnly: false, metered: false, lowData: true))
        XCTAssertTrue(PlaybackRules.mayPreload(wifiOnly: true, metered: false, lowData: false))
    }
}
