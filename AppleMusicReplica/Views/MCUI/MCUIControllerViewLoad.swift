#if MCUI_NEEDS_NPVM
import UIKit

extension MCUI.NowPlayingViewController {
    // 0x1ce1b6060
    func unread_1ce1b6060(_ window: UIWindow?) {
        // 0x1ce1b6078
        guard let window else { return }
        // 0x1ce1b6080
        let host = geometryTrackingView
        // 0x1ce1b6088
        if let hostWindow = host.window, hostWindow === window { return }
        // 0x1ce1b60ac
        let overlay = geometryTrackingView
        // 0x1ce1b60c0
        overlay.removeFromSuperview()
        // 0x1ce1b60c8
        overlay.frame = window.bounds
        // 0x1ce1b60dc
        window.addSubview(overlay)
    }

    // 0x1cdeea6d4
    func unread_1cdeea6d4(_ viewModel: MCUI.NPVM.NowPlayingViewModel) -> BackdropView {
        BackdropView(viewModel)
    }
}
#endif
