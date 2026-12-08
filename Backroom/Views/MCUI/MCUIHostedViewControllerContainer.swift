import SwiftUI
import UIKit

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce244764
    struct NowPlayingHostedViewControllerContainer<A: MCUI.NPVM.NowPlayingHostedViewController>: View {
        let hostedContentID: MCUI.NPVM.NowPlayingHostedContentID
        let options: MCUI.NowPlayingHostedContentResolvedOptions
        let viewController: (MCUI.NPVM.NowPlayingHostedContentSession) -> A

        // 0x1ce0becac
        var body: some View {
            MCUI.NowPlayingHostedViewControllerRepresentable(hostedContentID: hostedContentID, options: options, makeViewController: viewController)   // 0x1ce0bf734, 0x1ce0bed2c
                .clipShape(MCUI.HostedContentClipShape(), style: FillStyle())   // 0x1ce0bed7c, 0x1d014bae0
                .overlay(alignment: .bottom) {   // 0x1d014c720, 0x1ce0bf7f4, 0x1d014b9d0
                    fn_1ce0bef14()   // 0x1ce0bf7fc
                }
        }

        // 0x1ce0bef14
        @ViewBuilder func fn_1ce0bef14() -> some View {
            if let bottomFadeHeight = options.bottomFadeHeight {   // 0x1ce0bef3c, 0x1ce0bef40, 0x1ce0bef84
                MCUI.NowPlayingContrastSensitiveBackdrop()   // 0x1ce208698, 0x1d0140140
                    .mask(alignment: .center) {   // 0x1d014c730
                        LinearGradient(gradient: Gradient(colors: [Color.clear, Color.black]), startPoint: .top, endPoint: .bottom)   // 0x1ce0befe4, 0x1d014be10, 0x1d014bdf0, 0x1d014c960, 0x1d014c970, 0x1d014c590, 0x1d0148760
                    }
                    .frame(height: bottomFadeHeight, alignment: .center)   // 0x1d014c730, 0x1d01483e0
                    .padding(.horizontal, -32)   // 0x1d014a760, 0x1ce0bf0d0, 0x1d0147f80
                    .offset(CGSize(width: 0, height: 2))   // 0x1ce0bf130, 0x1ce205e50
                    .allowsHitTesting(false)   // 0x1ce0bf158
            }
        }
    }

    // 0x1ce2447dc
    struct HostedContentClipShape: Shape {
        // 0x1ce0bf1bc
        func path(in rect: CGRect) -> Path {
            Path(roundedRect: rect.insetBy(dx: -32, dy: 0), cornerRadius: 0, style: .continuous)   // 0x1ce0bf26c, 0x1d014e640, 0x1e01083b0, 0x1d0169810
        }
    }
}
#endif
