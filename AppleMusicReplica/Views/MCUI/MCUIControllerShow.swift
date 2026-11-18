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

    // 0x1ce18b308
    func unread_1ce18b308(_ backdrop: BackdropView) {
        if let hostView = unread_1e790e9d0(backdrop) {                      // 0x1ce18b320..0x1ce18b32c
            hostView.alpha = 1                                              // 0x1ce18b330..0x1ce18b334
            unread_1ce18b338(hostView)                                      // 0x1ce18b338..0x1ce18b38c
        }
        unread_1e790e9c8(backdrop).alpha = 1                                // 0x1ce18b390..0x1ce18b3a0
        unread_1e790e9b0(backdrop).alpha = 1                                // 0x1ce18b3a4..0x1ce18b3b4
        unread_1e790ea60(unread_1e790e9d8(backdrop), true)                  // 0x1ce18b3b8..0x1ce18b3d0
        backdrop.videoOverlayView.fn_1cdeeded0(false)                       // 0x1ce18b3d4..0x1ce18b3e0
        unread_1cdeedb34(backdrop.traitCollection.accessibilityContrast)    // 0x1ce18b3e4..0x1ce18b408
    }

    // UNREAD 0x1e790e9d0
    func unread_1e790e9d0(_ backdrop: BackdropView) -> UIView? {
        preconditionFailure("UNREAD 0x1e790e9d0")
    }

    // UNREAD 0x1ce18b338
    func unread_1ce18b338(_ hostView: UIView) {
        preconditionFailure("UNREAD 0x1ce18b338")
    }

    // UNREAD 0x1e790e9c8
    func unread_1e790e9c8(_ backdrop: BackdropView) -> UIView {
        preconditionFailure("UNREAD 0x1e790e9c8")
    }

    // UNREAD 0x1e790e9b0
    func unread_1e790e9b0(_ backdrop: BackdropView) -> UIView {
        preconditionFailure("UNREAD 0x1e790e9b0")
    }

    // UNREAD 0x1e790e9d8
    func unread_1e790e9d8(_ backdrop: BackdropView) -> AnyObject {
        preconditionFailure("UNREAD 0x1e790e9d8")
    }

    // UNREAD 0x1e790ea60
    func unread_1e790ea60(_ object: AnyObject, _ value: Bool) {
        preconditionFailure("UNREAD 0x1e790ea60")
    }

    // UNREAD 0x1cdeedb34
    func unread_1cdeedb34(_ contrast: UIAccessibilityContrast) {
        preconditionFailure("UNREAD 0x1cdeedb34")
    }
}
#endif
