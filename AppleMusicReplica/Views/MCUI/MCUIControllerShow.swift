#if MCUI_NEEDS_NPVM
import UIKit

extension MCUI.NowPlayingViewController {
    // 0x1cdee76c8
    func unread_1cdee76c8(_ show: Bool) {
        guard let backdrop = backdropView else { return }                   // 0x1cdee76f8
        if show {
            UIView.performWithoutAnimation {                                // 0x1cdee7700..0x1cdee77e0
                backdrop.frame = expandedVC!.view.bounds                    // 0x1ce1c2754, 0x1ce1ba30c
            }
        } else {
            unread_1cdee7824()                                              // 0x1cdee7824
        }
    }

    // UNREAD 0x1cdee7824
    func unread_1cdee7824() {
        preconditionFailure("UNREAD 0x1cdee7824")
    }

    // UNREAD 0x1ce18b308
    func unread_1ce18b308(_ backdrop: BackdropView) {
        preconditionFailure("UNREAD 0x1ce18b308")
    }
}
#endif
