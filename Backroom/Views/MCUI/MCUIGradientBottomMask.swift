import SwiftUI

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce244580
    struct GradientBottomMask: View {
        @Environment(\.mcuiDeviceMetrics) var deviceMetrics: MCUI.NPVM.DeviceMetrics
        @EnvironmentObject var debug: MCUI.NPVM.Debug   // 0x1ce0bb2b4, 0x1d0148f60

        // 0x1ce0bb30c
        var body: some View { fn_1ce0baf3c() }

        // 0x1ce0baf3c
        func fn_1ce0baf3c() -> some View {
            let leading: CGFloat   // 0x1cdec2854
            switch deviceMetrics.layout {
            case nil:
                leading = 0   // 0x1ce0bb19c
            case .compact?, .regular?:
                leading = deviceMetrics.layoutMargins.leading   // 0x1ce0bb1a8
            case .compactLandscape?, .regularExtended?:
                leading = 16   // 0x1ce0bb1b8
            }
            let trailing: CGFloat   // 0x1cdec2854
            switch deviceMetrics.layout {
            case .compactLandscape?, .regularExtended?:
                trailing = 0   // 0x1ce0bb21c
            default:
                trailing = deviceMetrics.layoutMargins.trailing - 16   // 0x1ce0bb22c
            }
            return MCUI.NowPlayingContrastSensitiveBackdrop()   // 0x1ce207c80
                .overlay(debug.showGradientMasks ? Color.red : nil, alignment: .center)   // 0x1ce0bb038, 0x1d014bda0, 0x1d014c730
                .mask(alignment: .top) {   // 0x1d014c710
                    LinearGradient(gradient: Gradient(colors: [Color.clear, Color.black]), startPoint: .top, endPoint: .bottom)   // 0x1d014be10, 0x1d014bdf0, 0x1d014c960, 0x1d014c970, 0x1d014c590, 0x1d0148760
                }
                .frame(height: 64, alignment: .center)   // 0x1d014c730, 0x1d01483e0
                .padding(.leading, leading - 16)   // 0x1d014a7a0, 0x1d0147f80
                .padding(.trailing, trailing)   // 0x1d014a7c0, 0x1d0147f80
                .allowsHitTesting(false)   // 0x1ce0bb270
        }
    }
}
#endif
