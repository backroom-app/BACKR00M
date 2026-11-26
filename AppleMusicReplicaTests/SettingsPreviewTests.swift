import XCTest
@testable import Backroom

final class SettingsPreviewTests: XCTestCase {
    @MainActor
    func testPreviewNoticesAppSettingChange() {
        let key = "AMRTestPreviewWatchKey"
        FileDefaults.shared.set(1, forKey: key)
        let card = SGRSettingsPreview(cardHeight: 220.0, screenHeight: 280.0, background: .black)!
        let noticed = expectation(description: "preview noticed the change")
        var reported = false
        card.watchKeys([key] as NSArray, changed: { (_: Any) in
            guard !reported else { return }
            reported = true
            noticed.fulfill()
        } as (Any) -> Void)
        FileDefaults.shared.set(2, forKey: key)
        wait(for: [noticed], timeout: 2.0)
        FileDefaults.shared.removeObject(forKey: key)
    }
}

final class TermsAcceptanceTests: XCTestCase {
    func testFirstLaunchNeedsTermsAcceptance() {
        XCTAssertTrue(TermsAcceptance.needsAcceptance(acceptedVersion: 0))
    }

    func testAcceptedCurrentVersionIsRemembered() {
        XCTAssertFalse(TermsAcceptance.needsAcceptance(acceptedVersion: TermsAcceptance.currentVersion))
    }
}
