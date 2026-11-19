import SwiftUI
import Combine
import Observation
import UIKit

#if MCUI_NEEDS_NPVM
extension MCUI.NPVM.WindowProperties {
    // 0x1cdeb17a4
    func fn_1cdeb17a4(_ view: UIView) {
        // 0x1cdeb18d4
        let insets = view.safeAreaInsets
        // 0x1cdeb1908
        let isRightToLeft = UIApplication.shared.userInterfaceLayoutDirection == .rightToLeft
        // 0x1cdeb1924
        let newInsets = EdgeInsets(
            top: insets.top,
            leading: isRightToLeft ? insets.right : insets.left,
            bottom: insets.bottom,
            trailing: isRightToLeft ? insets.left : insets.right
        )
        // 0x1cdeb1940
        if safeAreaInsets == newInsets {
            // 0x1cdeb1948
            fn_1cdfefc94(safeAreaInsets)
        } else {
            // 0x1cdeb1968
            safeAreaInsets = newInsets
        }
        // 0x1cdeb1a00
        let scale: CGFloat
        if let window = view.window {
            scale = window.screen.scale
        } else {
            scale = view.traitCollection.displayScale
        }
        // 0x1cdeb1a5c
        if displayScale != scale {
            displayScale = scale
        }
        // 0x1cdeb1b00
        let metrics = port1cdf3f7f4(selfView: view, windowProperties: self)
        // 0x1cdeb1b1c
        let old = deviceMetrics
        if let old {
            // 0x1cdeb1bd8
            if MCUI.NPVM.DeviceMetrics.fn_1cdeb2058(old, metrics) { return }
        }
        // 0x1cdeb1c34
        let newSize = metrics.size
        if let old {
            // 0x1cdeb1c94
            var sizeChanged = true
            if old.size == nil && newSize == nil {
                sizeChanged = false
            } else if let oldSize = old.size, let newSize {
                // 0x1cdeb1cb8
                sizeChanged = oldSize.width != newSize.width || oldSize.height != newSize.height
            }
            // 0x1cdeb1ce4
            if sizeChanged && isViewTransitioning {
                // 0x1cdeb1d18
                if UIApplication.shared.applicationState == .active {
                    // 0x1cdeb1e24
                    DispatchQueue.main.async {
                        self.fn_1cdff2574(metrics)
                    }
                    return
                }
            }
        }
        // 0x1cdeb1d3c
        fn_1cdff2574(metrics)
    }

    // 0x1cdff2574
    func fn_1cdff2574(_ metrics: MCUI.NPVM.DeviceMetrics?) {
        // 0x1cdff25b0
        let old = deviceMetrics
        // 0x1cdff25d8
        if MCUI.NPVM.DeviceMetrics.fn_1cdeb2140(old, metrics) {
            // 0x1cdff2600
            deviceMetrics = metrics
        } else {
            // 0x1cdff2678
            fn_1cdeb21f0(old)
        }
    }
}
#endif
