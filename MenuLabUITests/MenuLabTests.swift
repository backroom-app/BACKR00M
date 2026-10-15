import XCTest

/// Diagnostic suite for the blank-menu-slider investigation: opens the exact
/// production menu content in a plain Menu and in a contextMenu, screenshots
/// both, and reports which element types iOS actually hosts. Run with:
///   xcodebuild test -scheme AppleMusicReplica \
///     -destination 'platform=iOS Simulator,name=AMRMenuLab' \
///     -only-testing:MenuLabUITests/MenuLabTests
final class MenuLabTests: XCTestCase {
    private func dump(_ label: String, _ app: XCUIApplication) {
        let sliders = app.sliders
        let toggles = app.switches
        let buttons = app.buttons
        // swiftlint:disable:next no_print
        print(
            "[MENULAB:\(label)] sliders=\(sliders.count) switches=\(toggles.count) " +
            "buttons=\(buttons.count)"
        )
        for i in 0..<min(sliders.count, 5) {
            // swiftlint:disable:next no_print
            print("[MENULAB:\(label)] slider[\(i)] id=\(sliders.element(boundBy: i).identifier)")
        }
    }

    func testMenuSliders() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AMR-menu-lab"]
        app.launch()

        // The Menu label vends BOTH a Button and a StaticText with the
        // identifier — disambiguate to the Button or the tap throws.
        let open = app.buttons["menulab.menuButton"]
        XCTAssertTrue(open.waitForExistence(timeout: 60), "lab menu button never appeared")
        dump("before-open", app)
        open.tap()
        // Let the menu + its rows settle.
        sleep(2)
        dump("menu-open", app)
        XCTAttachment(screenshot: XCUIScreen.main.screenshot()).lifetime = .keepAlways
        attachment(lifetime: .keepAlways, name: "menu-open")
    }

    func testContextMenuSliders() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AMR-menu-lab"]
        app.launch()

        let target = app.descendants(matching: .any)["menulab.contextTarget"]
        XCTAssertTrue(target.waitForExistence(timeout: 60), "lab context target never appeared")
        target.press(forDuration: 1.2)
        sleep(2)
        dump("context-open", app)
        XCTAttachment(screenshot: XCUIScreen.main.screenshot()).lifetime = .keepAlways
        attachment(lifetime: .keepAlways, name: "context-open")
    }

    private func attachment(lifetime: XCTAttachment.Lifetime, name: String) {
        // Named hook so both tests attach deterministically even if the
        // one-liner above ever stops attaching.
        let shot = XCUIScreen.main.screenshot()
        let attach = XCTAttachment(screenshot: shot)
        attach.lifetime = lifetime
        attach.name = name
        add(attach)
    }
}
