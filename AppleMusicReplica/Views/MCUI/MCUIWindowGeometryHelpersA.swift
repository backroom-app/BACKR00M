import SwiftUI
import Combine
import Observation

extension MCUI.NPVM.DeviceMetrics {
    // 0x1cdeb2690
    func fn_1cdeb2690() -> String {
        if size == nil && layout == nil && sizeClass == nil {
            return "[DeviceMetrics] uninitialized"
        }
        let measured = size ?? .zero
        let layoutName: String
        switch layout {
        case .compact?:
            layoutName = "compact"
        case .compactLandscape?:
            layoutName = "compactLandscape"
        case .regular?:
            layoutName = "regular"
        case .regularExtended?, nil:
            layoutName = "regularExtended"
        }
        return "[DeviceMetrics] size=<w: \(measured.width); h: \(measured.height)>, sizeClass=\(String(describing: sizeClass)), layout=\(layoutName), margins=\(String(describing: layoutMargins))"
    }
}

extension MCUI.NPVM.WindowProperties {
    // 0x1cdeb21f0
    func fn_1cdeb21f0(_ oldValue: MCUI.NPVM.DeviceMetrics?) {
        switch (oldValue, deviceMetrics) {
        case (nil, nil):
            return
        case let (old?, new?):
            if MCUI.NPVM.DeviceMetrics.fn_1cdeb2058(old, new) { return }
        default:
            break
        }
        MCUI.nowPlayingLogger.log(level: .default, "Updated device metrics: \(self.deviceMetrics!.fn_1cdeb2690(), privacy: .public)")
        deviceMetricsPublisher.send(deviceMetrics)
    }
}
