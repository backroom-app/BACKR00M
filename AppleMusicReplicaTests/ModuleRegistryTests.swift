import XCTest
@testable import Backroom

@MainActor
final class ModuleRegistryTests: XCTestCase {
    func testRemovingAModuleForgetsItsSwitch() {
        let id = "test-forget-\(UUID().uuidString)"
        ModuleRoles.setOn(false, moduleID: id, role: .streaming)
        ModuleRegistry.shared.uninstall(moduleID: id)
        XCTAssertTrue(ModuleRoles.isOn(id, .streaming))
    }

    func testMissingModuleAddressSaysSo() {
        XCTAssertEqual(ModuleMoves.downloadProblem(status: 404), "That address answered with error 404.")
        XCTAssertNil(ModuleMoves.downloadProblem(status: 200))
    }

    func testModuleAddressRules() {
        XCTAssertNotNil(ModuleMoves.admit(" HTTPS://example.com/a.js "))
        XCTAssertNil(ModuleMoves.admit("http://example.com/a.js"))
        XCTAssertNil(ModuleMoves.admit("file:///a.js"))
        XCTAssertEqual(ModuleMoves.admit("https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js")?.absoluteString,
                       ModuleMoves.youtubeMusicDirect)
    }

    func testYouTubeShapedIDs() {
        XCTAssertTrue(ModuleRegistry.isYouTubeShaped("youtube-music-direct"))
        XCTAssertTrue(ModuleRegistry.isYouTubeShaped("YTM-instant"))
        XCTAssertFalse(ModuleRegistry.isYouTubeShaped("tidal"))
    }
}
