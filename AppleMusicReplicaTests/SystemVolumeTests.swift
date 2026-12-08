import XCTest
@testable import Backroom

@MainActor
final class SystemVolumeTests: XCTestCase {
    func testPlayerVolumeFollowsSliderAvailability() {
        XCTAssertEqual(SystemVolume.playerVolume(for: 0.4, systemSlider: true), 1)
        XCTAssertEqual(SystemVolume.playerVolume(for: 0.4, systemSlider: false), 0.4)
    }
}
