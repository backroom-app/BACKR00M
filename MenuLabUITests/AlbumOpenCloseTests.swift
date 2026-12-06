import XCTest
import ObjectiveC

@MainActor
final class AlbumOpenCloseTests: XCTestCase {
    private struct Tile {
        let label: String
        let center: CGPoint
    }

    private struct Scan {
        var screen: CGRect = .zero
        var header: CGRect?
        var tiles: [Tile] = []
        var albumOpen = false
        var qualityPopup = false
        var qualityTip = false
        var valid = false
    }

    private let rounds = 5
    private let idle = IdleWaitSwitch()

    override func setUp() {
        continueAfterFailure = true
    }

    override func tearDown() {
        idle.restore()
    }

    func testCloseThenQuickReopen() throws {
        let app = XCUIApplication()
        app.launch()
        log("idle-wait switch methods=\(idle.probe())")

        for round in 0..<rounds {
            showLibraryRoot(app)
            let scan = scrollToRecentlyAdded(app)
            guard !scan.tiles.isEmpty else {
                XCTFail("round \(round): no album tiles under Recently Added")
                shot("round \(round) no tiles")
                break
            }
            let tile = scan.tiles[round % scan.tiles.count]
            let title = tile.label.replacingOccurrences(of: "\n", with: " ")

            idle.disable()
            let start = Date()
            tap(app, tile.center)
            let opened = waitUntil(app, timeout: 10) { $0.albumOpen }
            let openMs = opened ? Int(Date().timeIntervalSince(start) * 1000) : -1
            idle.restore()
            XCTAssertTrue(opened, "round \(round): album page never appeared for \(title)")
            guard opened else {
                shot("round \(round) open failed")
                log("round \(round) title=\(title) openMs=-1 open failed, close/reopen not run")
                continue
            }

            Thread.sleep(forTimeInterval: 1.5)
            dismissQualityTip(app)

            idle.disable()
            backSwipe(app)
            for tapIndex in 0..<3 {
                tap(app, tile.center)
                if tapIndex < 2 { Thread.sleep(forTimeInterval: 0.12) }
            }
            var popup = false
            let deadline = Date().addingTimeInterval(3)
            while Date() < deadline {
                if scanApp(app).qualityPopup { popup = true }
                Thread.sleep(forTimeInterval: 0.1)
            }
            var after = scanApp(app)
            var retries = 0
            while !after.valid && retries < 5 {
                Thread.sleep(forTimeInterval: 0.2)
                after = scanApp(app)
                retries += 1
            }
            XCTAssertTrue(after.valid, "round \(round): could not snapshot the app after the taps")
            popup = popup || after.qualityPopup
            let reopened = after.albumOpen
            idle.restore()

            shot("round \(round) after close+reopen taps")
            log("round \(round) title=\(title) openMs=\(openMs) reopened=\(reopened) popup=\(popup)")
            XCTAssertFalse(popup, "round \(round): quality popover opened during the close of \(title)")
            XCTAssertTrue(reopened, "round \(round): album did not reopen within 3 s after taps during the close of \(title)")

            if popup { tapOutside(app) }
            closeAlbumIfOpen(app)
            let closed = waitUntil(app, timeout: 1) { !$0.albumOpen }
            XCTAssertTrue(closed, "round \(round): back swipe never closed \(title), so the reopen check above proves nothing")
        }
    }

    private func showLibraryRoot(_ app: XCUIApplication) {
        let tab = app.tabBars.buttons["Library"]
        if tab.waitForExistence(timeout: 20) {
            tab.tap()
        } else {
            let button = app.buttons["Library"].firstMatch
            if button.waitForExistence(timeout: 5) { button.tap() }
        }
        closeAlbumIfOpen(app)
    }

    private func closeAlbumIfOpen(_ app: XCUIApplication) {
        var attempts = 0
        while scanApp(app).albumOpen && attempts < 3 {
            dismissQualityTip(app)
            backSwipe(app)
            _ = waitUntil(app, timeout: 5) { !$0.albumOpen }
            attempts += 1
        }
    }

    private func dismissQualityTip(_ app: XCUIApplication) {
        var attempts = 0
        while scanApp(app).qualityTip && attempts < 3 {
            tapOutside(app)
            _ = waitUntil(app, timeout: 2) { !$0.qualityTip }
            attempts += 1
        }
    }

    private func scrollToRecentlyAdded(_ app: XCUIApplication) -> Scan {
        var scan = scanApp(app)
        var attempts = 0
        while attempts < 8 {
            if let header = scan.header, header.minY < scan.screen.height * 0.45, header.minY > 0 { break }
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            let to = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
            if let header = scan.header, header.minY <= 0 {
                from.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
            } else {
                from.press(forDuration: 0.05, thenDragTo: to)
            }
            Thread.sleep(forTimeInterval: 0.8)
            scan = scanApp(app)
            attempts += 1
        }
        return scan
    }

    private func scanApp(_ app: XCUIApplication) -> Scan {
        var scan = Scan()
        let root: XCUIElementSnapshot
        do {
            root = try app.snapshot()
        } catch {
            log("snapshot failed: \(error.localizedDescription)")
            return scan
        }
        scan.valid = true
        scan.screen = root.frame
        var buttons: [XCUIElementSnapshot] = []
        var stack: [XCUIElementSnapshot] = [root]
        while let node = stack.popLast() {
            let label = node.label
            switch node.elementType {
            case .staticText:
                if label == "Recently Added" { scan.header = node.frame }
                if label.contains(" kHz") { scan.qualityPopup = true }
                if label == "Tap to see audio quality of all songs" { scan.qualityTip = true }
            case .button:
                buttons.append(node)
                let width = node.frame.width
                if label.contains("Play"), width >= 100, width <= 220, node.frame.height <= 64,
                   node.frame.intersects(root.frame) {
                    scan.albumOpen = true
                }
            default:
                break
            }
            stack.append(contentsOf: node.children)
        }
        if let header = scan.header, !scan.albumOpen {
            let nextSection = buttons
                .filter { $0.label.hasPrefix("See All") && $0.frame.minY > header.maxY + 20 }
                .map { $0.frame.minY }
                .min()
            let bottomLimit = min(root.frame.maxY - 140, nextSection ?? root.frame.maxY)
            scan.tiles = buttons
                .filter { node in
                    let frame = node.frame
                    return frame.minY >= header.maxY && frame.maxY <= bottomLimit
                        && frame.width >= 60 && frame.width <= 240
                        && frame.height >= frame.width * 0.9
                }
                .sorted { lhs, rhs in
                    abs(lhs.frame.minY - rhs.frame.minY) > 4
                        ? lhs.frame.minY < rhs.frame.minY
                        : lhs.frame.minX < rhs.frame.minX
                }
                .map { Tile(label: $0.label, center: CGPoint(x: $0.frame.midX, y: $0.frame.minY + $0.frame.width / 2)) }
        }
        return scan
    }

    private func waitUntil(_ app: XCUIApplication, timeout: TimeInterval, _ condition: (Scan) -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            let scan = scanApp(app)
            if scan.valid && condition(scan) { return true }
            Thread.sleep(forTimeInterval: 0.03)
        } while Date() < deadline
        return false
    }

    private func tap(_ app: XCUIApplication, _ point: CGPoint) {
        app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: point.x, dy: point.y))
            .tap()
    }

    private func tapOutside(_ app: XCUIApplication) {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.03)).tap()
    }

    private func backSwipe(_ app: XCUIApplication) {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
            .press(forDuration: 0.05,
                   thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)),
                   withVelocity: .fast,
                   thenHoldForDuration: 0)
    }

    private func shot(_ name: String) {
        let attach = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attach.name = name
        attach.lifetime = .keepAlways
        add(attach)
    }

    private func log(_ text: String) {
        print("[ALBUMTEST] \(text)")
    }
}

private final class IdleWaitSwitch {
    private let selectors = [
        "waitForQuiescenceIncludingAnimationsIdle:",
        "waitForQuiescenceIncludingAnimationsIdle:isPreEvent:"
    ]
    private var saved: [(Method, IMP)] = []

    func probe() -> [String] {
        guard let cls = NSClassFromString("XCUIApplicationProcess") else { return [] }
        return selectors.filter { class_getInstanceMethod(cls, NSSelectorFromString($0)) != nil }
    }

    func disable() {
        guard saved.isEmpty, let cls = NSClassFromString("XCUIApplicationProcess") else { return }
        let one: @convention(block) (AnyObject, Bool) -> Void = { _, _ in }
        let two: @convention(block) (AnyObject, Bool, Bool) -> Void = { _, _, _ in }
        replace(cls, selectors[0], imp_implementationWithBlock(one))
        replace(cls, selectors[1], imp_implementationWithBlock(two))
    }

    func restore() {
        for (method, original) in saved { method_setImplementation(method, original) }
        saved.removeAll()
    }

    private func replace(_ cls: AnyClass, _ name: String, _ imp: IMP) {
        guard let method = class_getInstanceMethod(cls, NSSelectorFromString(name)) else { return }
        saved.append((method, method_setImplementation(method, imp)))
    }
}
