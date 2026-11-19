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

    // 0x1cdee7824
    func unread_1cdee7824() {
        let collapsed = collapsedVC!                                        // 0x1cdee782c..0x1cdee7830, 0x1cdee7900
        let windowProperties = collapsed.windowProperties                   // 0x1cdee7834..0x1cdee783c
        let size = windowProperties.miniPlayerContainerSize                 // 0x1cdee7840..0x1cdee78bc
        unread_1cdee78d8(CGRect(x: 0, y: 0, width: size.width, height: size.height)) // 0x1cdee78d0..0x1cdee78d8
    }

    // UNREAD 0x1cdee78d8
    func unread_1cdee78d8(_ frame: CGRect) {
        preconditionFailure("UNREAD 0x1cdee78d8")
    }

}
#endif
