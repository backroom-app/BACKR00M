import SwiftUI
import Combine
import Observation

extension MCUI.NPVM.WindowProperties {
    // 0x1cdfefc94
    func fn_1cdfefc94(_ insets: EdgeInsets) {
        // 0x1cdfefdd8
        if safeAreaInsets == insets { return }
        // 0x1cdfefe9c
        MCUI.nowPlayingLogger.log(level: .default, "Updated safe area insets: \(String(describing: self.safeAreaInsets), privacy: .public)")
    }
}

extension MCUI.NPVM.DeviceMetrics {
    // 0x1cdeb2058
    static func fn_1cdeb2058(_ a: MCUI.NPVM.DeviceMetrics, _ b: MCUI.NPVM.DeviceMetrics) -> Bool {
        // 0x1cdeb2090
        if let sa = a.size {
            // 0x1cdeb20a4
            guard let sb = b.size else { return false }
            // 0x1cdeb20ac
            if sa.width != sb.width || sa.height != sb.height { return false }
        } else if b.size != nil {
            // 0x1cdeb20a0
            return false
        }
        // 0x1cdeb20d4
        if a.layout != b.layout { return false }
        // 0x1cdeb20fc
        if a.layoutMargins != b.layoutMargins { return false }
        // 0x1cdeb2104
        return a.sizeClass == b.sizeClass
    }

    // 0x1cdeb2140
    static func fn_1cdeb2140(_ lhs: MCUI.NPVM.DeviceMetrics?, _ rhs: MCUI.NPVM.DeviceMetrics?) -> Bool {
        // 0x1cdeb2148
        switch (lhs, rhs) {
        case (nil, nil):
            // 0x1cdeb21e4
            return false
        case let (l?, r?):
            // 0x1cdeb21d0
            return !fn_1cdeb2058(l, r)
        default:
            // 0x1cdeb2164
            return true
        }
    }
}

extension MCUI {
    // 0x1cdeed258
    static func fn_1cdeed258(_ action: @escaping () -> Void) {
        // 0x1cdeed274
        action()
    }
}
