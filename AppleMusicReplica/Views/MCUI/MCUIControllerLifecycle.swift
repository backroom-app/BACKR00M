#if MCUI_NEEDS_NPVM
import os
import UIKit

extension MCUI.NowPlayingViewController {
    // 0x1ce1b4094
    func unread_1ce1b4094() {
        // 0x1ce1b4630
        let logger = unread_1cdeb13fc()
        // 0x1ce1b42d0 - 0x1ce1b42e0
        guard let hostingController = hostingViewController else {
            logNoWindow(logger)
            return
        }
        // 0x1ce1b42e8 - 0x1ce1b42fc
        let view = hostingController.view!
        // 0x1ce1b4300 - 0x1ce1b4318
        guard let window = view.window else {
            logNoWindow(logger)
            return
        }
        // 0x1ce1b431c - 0x1ce1b4374
        unread_1ce1b4340(window)
    }

    // 0x1ce1b4620 - 0x1ce1b46cc
    private func logNoWindow(_ logger: Logger) {
        logger.error("Unable set up AX invert colors suppression because no window was found.")
    }

    // UNREAD 0x1cdeb13fc
    private func unread_1cdeb13fc() -> Logger {
        fatalError("UNREAD 0x1cdeb13fc")
    }

    // 0x1ce1b4340
    private func unread_1ce1b4340(_ window: UIWindow) {
        // 0x1ce1b4340 - 0x1ce1b4374
        let lifecycle = nowPlayingController.viewModel.lifecycle
        // 0x1ce1b4374 - 0x1ce1b4404
        let phaseIsBelowFour = Observations { lifecycle.transitionPhase.rawValue < 4 }
        // 0x1ce1b4404 - 0x1ce1b4840
        unread_1ce217e58(phaseIsBelowFour)
        // 0x1ce1b4840 - 0x1ce1b48b4
        unread_1ce074d08()
        // 0x1ce1b48b8 - 0x1ce1b48d0
        unread_1ce1c14b4()
        // 0x1ce1b48d8 - 0x1ce1b4920
        let traits: [any UITraitDefinition.Type] = [UITraitUserInterfaceStyle.self, UITraitAccessibilityContrast.self]
        // 0x1ce1b4924 - 0x1ce1b498c
        _ = window.registerForTraitChanges(traits) { (view: UIWindow, _: UITraitCollection) in
            // 0x1ce1c2e9c - 0x1ce1c08f8
            unread_1ce1c0948(view.traitCollection)
        }
        // 0x1ce1b4994 - 0x1ce1b49d0
        unread_1ce1c0948(window.traitCollection)
        // 0x1ce1b49d4 - 0x1ce1b4a08
        unread_1ce1b49d4()
        // 0x1ce1b4a0c - 0x1ce1b4aa8
        unread_1ce1b4a0c()
        // 0x1ce1b4ab8 - 0x1ce1b4d58
        unread_1ce1b4ab8()
        // 0x1ce1b4d58 - 0x1ce1b4e24
        unread_1ce1b4d58()
    }

    // UNREAD 0x1ce217e58
    private func unread_1ce217e58(_ phaseIsBelowFour: Observations<Bool, Never>) {
        fatalError("UNREAD 0x1ce217e58")
    }

    // UNREAD 0x1ce074d08
    private func unread_1ce074d08() {
        fatalError("UNREAD 0x1ce074d08")
    }

    // UNREAD 0x1ce1c14b4
    private func unread_1ce1c14b4() {
        fatalError("UNREAD 0x1ce1c14b4")
    }

    // UNREAD 0x1ce1c0948
    private func unread_1ce1c0948(_ traitCollection: UITraitCollection) {
        fatalError("UNREAD 0x1ce1c0948")
    }

    // UNREAD 0x1ce1b49d4
    private func unread_1ce1b49d4() {
        fatalError("UNREAD 0x1ce1b49d4")
    }

    // UNREAD 0x1ce1b4a0c
    private func unread_1ce1b4a0c() {
        fatalError("UNREAD 0x1ce1b4a0c")
    }

    // UNREAD 0x1ce1b4ab8
    private func unread_1ce1b4ab8() {
        fatalError("UNREAD 0x1ce1b4ab8")
    }

    // UNREAD 0x1ce1b4d58
    private func unread_1ce1b4d58() {
        fatalError("UNREAD 0x1ce1b4d58")
    }
}
#endif
