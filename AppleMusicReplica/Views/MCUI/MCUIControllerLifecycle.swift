#if MCUI_NEEDS_NPVM
import os
import UIKit

extension MCUI.NowPlayingViewController {
    // 0x1ce1b4094
    func unread_1ce1b4094() {
        // 0x1ce1b40f8 - 0x1ce1b417c
        let logger = unread_1ce1b4630_logger()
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

    // UNREAD 0x1ce1b4630
    private func unread_1ce1b4630_logger() -> Logger {
        fatalError("UNREAD 0x1ce1b4630")
    }

    // UNREAD 0x1ce1b4340
    private func unread_1ce1b4340(_ window: UIWindow) {
        fatalError("UNREAD 0x1ce1b4340")
    }
}
#endif
