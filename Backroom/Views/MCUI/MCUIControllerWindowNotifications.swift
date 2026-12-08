#if MCUI_NEEDS_NPVM
import UIKit

extension MCUI.NowPlayingViewController {
    // 0x1ce1b51a8
    func fn_1ce1b51a8(_ notification: Notification) {
        let object = notification.object as? UIWindowScene     // 0x1ce1b51fc
        let window = self.view.window                          // 0x1ce1b5268
        let windowScene = window?.windowScene                  // 0x1ce1b5280
        guard object === windowScene else { return }           // 0x1ce1b52b0
        let windowProperties = nowPlayingController.viewModel.windowProperties  // 0x1ce1b52f0
        if !windowProperties.isInteractivelyResizing {         // 0x1ce1b5328
            windowProperties.isInteractivelyResizing = true    // 0x1ce1b5344
        }
    }

    // 0x1ce1b5404
    func fn_1ce1b5404(_ notification: Notification) {
        let object = notification.object as? UIWindowScene     // 0x1ce1b5458..0x1ce1b54c4
        let window = self.view.window                          // 0x1ce1b54c8..0x1ce1b54e8
        let windowScene = window?.windowScene                  // 0x1ce1b54e8..0x1ce1b5504
        guard object === windowScene else { return }           // 0x1ce1b550c..0x1ce1b5548
        let windowProperties = nowPlayingController.viewModel.windowProperties  // 0x1ce1b5550..0x1ce1b5588
        windowProperties.isInteractivelyResizing = false       // 0x1ce1b5594..0x1ce1b563c
    }
}
#endif
