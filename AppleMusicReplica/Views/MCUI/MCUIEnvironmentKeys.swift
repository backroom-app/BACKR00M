import SwiftUI

extension MCUI {
    // 0x1ce2497f4
    struct NowPlayingMiniPlayerWidthConstraintKey: EnvironmentKey {
        // 0x1cdeef348
        static var defaultValue: NowPlayingMiniPlayerAccessoryLayoutWidthConstraint {
            NowPlayingMiniPlayerAccessoryLayoutWidthConstraint(value: .unconstrained)
        }
    }
}

extension EnvironmentValues {
    // 0x1ce1f9a40
    var layout: MCUI.DeviceMetricsLayout? {
        mcuiDeviceMetrics.layout
    }

    // 0x1ce2497f4
    var nowPlayingMiniPlayerWidthConstraint: MCUI.NowPlayingMiniPlayerAccessoryLayoutWidthConstraint {
        get { self[MCUI.NowPlayingMiniPlayerWidthConstraintKey.self] }
        set { self[MCUI.NowPlayingMiniPlayerWidthConstraintKey.self] = newValue }
    }
}
