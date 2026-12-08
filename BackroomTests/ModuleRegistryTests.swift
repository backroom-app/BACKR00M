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

    func testStreamLinkPastItsExpiryIsAskedForAgain() {
        let now = Date(timeIntervalSince1970: 1_795_680_770)
        var links = ModuleStreamLinks()
        links.keep(URL(string: "https://rr2---sn-a.googlevideo.com/videoplayback?expire=1795680769&itag=140")!, moduleID: "m", trackID: "old")
        links.keep(URL(string: "https://rr2---sn-a.googlevideo.com/videoplayback?expire=1795702370&itag=140")!, moduleID: "m", trackID: "new")
        links.keep(URL(string: "https://archive.org/download/a/b.mp3")!, moduleID: "m", trackID: "plain")
        XCTAssertNil(links.link(moduleID: "m", trackID: "old", at: now))
        XCTAssertNotNil(links.link(moduleID: "m", trackID: "new", at: now))
        XCTAssertNotNil(links.link(moduleID: "m", trackID: "plain", at: now))
    }

    func testStreamLinkThatFailedToPlayIsAskedForAgain() {
        let now = Date(timeIntervalSince1970: 1_795_680_770)
        let failed = URL(string: "https://example.com/a.m4a")!
        var links = ModuleStreamLinks()
        links.keep(failed, moduleID: "m", trackID: "a")
        links.keep(URL(string: "https://example.com/b.m4a")!, moduleID: "m", trackID: "b")
        _ = links.retire(failed)
        XCTAssertNil(links.link(moduleID: "m", trackID: "a", at: now))
        XCTAssertNotNil(links.link(moduleID: "m", trackID: "b", at: now))
    }
}
