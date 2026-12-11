import AppKit
import SwiftUI

@MainActor
final class LibraryPins: ObservableObject {
    static let shared = LibraryPins()
    @Published private(set) var pins: [LibraryPin] = []
    var answers: [Bool] = []
    var canPin: Bool { true }

    func isPinned(_ pin: LibraryPin) -> Bool {
        let pinned = pins.contains(pin)
        answers.append(pinned)
        return pinned
    }

    func pin(_ pin: LibraryPin) { pins = LibraryPinList.pinning(pin, in: pins) }
    func unpin(_ pin: LibraryPin) { pins = LibraryPinList.unpinning(pin, in: pins) }
}

extension Label where Title == Text, Icon == Image {
    init(_ titleKey: LocalizedStringKey, menuIcon name: String) {
        self.init(titleKey, systemImage: name)
    }
}

struct Menu: View {
    let pin = LibraryPin(kind: .album, key: "a")

    var body: some View {
        VStack {
            PinMenuItem(pin: pin, spot: .pin)
            PinMenuItem(pin: pin, spot: .unpin)
        }
    }
}

@main
struct PinMenuTest {
    @MainActor static func main() {
        _ = NSApplication.shared
        let pins = LibraryPins.shared
        let host = NSHostingView(rootView: Menu())
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 200),
                              styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = host
        func settle() {
            for _ in 0..<5 {
                host.layoutSubtreeIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            }
        }
        var failed = false
        func check(_ expected: Bool, after change: () -> Void, _ what: String) {
            change()
            settle()
            let ok = pins.answers.count >= 2 && pins.answers.suffix(2).allSatisfy { $0 == expected }
            print(ok ? "ok   \(what)" : "FAIL \(what) (menu re-read the pin state \(pins.answers.count) times: \(pins.answers))")
            if !ok { failed = true }
            pins.answers = []
        }
        let pin = LibraryPin(kind: .album, key: "a")
        check(false, after: {}, "an unpinned album's menu offers Pin")
        check(true, after: { pins.pin(pin) }, "after pinning, the menu offers Unpin")
        check(false, after: { pins.unpin(pin) }, "after unpinning, the menu offers Pin again")
        exit(failed ? 1 : 0)
    }
}
