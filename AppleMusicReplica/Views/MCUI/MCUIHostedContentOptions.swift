import SwiftUI
import UIKit
import os

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce23e83c, 0x1ee6a5940
    struct NowPlayingHostedContentOption {
        let value: Value   // 0x1ce23e83c

        // 0x1ce23eaa4
        enum Value {
            case bottomGradientMask(height: CGFloat)   // 0x1ce23eaa4
        }

        // 0x1cdff7b20
        static func fadeOutBottom(height: CGFloat) -> MCUI.NowPlayingHostedContentOption {
            MCUI.NowPlayingHostedContentOption(value: .bottomGradientMask(height: height))   // 0x1cdff7b20
        }

        // 0x1cdff7b28
        static var fadeOutBottom: MCUI.NowPlayingHostedContentOption {
            MCUI.NowPlayingHostedContentOption(value: .bottomGradientMask(height: 64))   // 0x1cdff7b28
        }
    }

    // 0x1ce23ea50
    struct NowPlayingHostedContentResolvedOptions {
        let bottomFadeHeight: CGFloat?   // 0x1ce23ea50

        // 0x1cdffd0b8
        static func fn_1cdffd0b8(_ options: [MCUI.NowPlayingHostedContentOption]) -> MCUI.NowPlayingHostedContentResolvedOptions {
            var bottomFadeHeight: CGFloat? = nil   // 0x1cdffd3c0
            for value in options.map(\.value) {   // 0x1cdffd198, 0x1cdffd248
                switch value {   // 0x1cdffd248
                case .bottomGradientMask(let height):   // 0x1cdffd248
                    if height > 0 {   // 0x1cdffd24c
                        bottomFadeHeight = height   // 0x1cdffd238
                    } else {
                        MCUI.nowPlayingLogger.error("Hosted content received .fadeOutBottom option with invalid height \(height). This option will be ignored.")   // 0x1e79267a0, 0x1cdffd2a0, 0x1cdffd304
                    }
                }
            }
            return MCUI.NowPlayingHostedContentResolvedOptions(bottomFadeHeight: bottomFadeHeight)   // 0x1cdffd3c8
        }
    }
}
#endif

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI.ContentLookupItem where A == MCUI.NPVM.NowPlayingHostedContentID {
    // 0x1cdff79b4
    init(_ id: MCUI.NPVM.NowPlayingHostedContentID, hostedContent: () -> B) {
        self.id = id   // 0x1cdff79e8
        self.content = hostedContent()   // 0x1cdff7a1c
    }

    // 0x1cdff7a8c, 0x1cdff7a90
    @MainActor init<C: MCUI.NPVM.NowPlayingHostedViewController>(_ id: MCUI.NPVM.NowPlayingHostedContentID, options: MCUI.NowPlayingHostedContentOption..., viewController: @escaping (MCUI.NPVM.NowPlayingHostedContentSession) -> C) where B == MCUI.NowPlayingHostedViewControllerContainer<C> {
        self.id = id   // 0x1cdff7ac8
        self.content = MCUI.NowPlayingHostedViewControllerContainer(hostedContentID: id, options: MCUI.NowPlayingHostedContentResolvedOptions.fn_1cdffd0b8(options), viewController: viewController)   // 0x1cdff7ad8, 0x1cdff7b04, 0x1ce0bd1a4
    }

    // 0x1cdffe564
    @MainActor init<C: MCUI.NPVM.NowPlayingHostedViewController>(_ id: MCUI.NPVM.NowPlayingHostedContentID, options: [MCUI.NowPlayingHostedContentOption], viewController: @escaping (MCUI.NPVM.NowPlayingHostedContentSession) -> C) where B == MCUI.NowPlayingHostedViewControllerContainer<C> {
        self.id = id   // 0x1cdff7ac8
        self.content = MCUI.NowPlayingHostedViewControllerContainer(hostedContentID: id, options: MCUI.NowPlayingHostedContentResolvedOptions.fn_1cdffd0b8(options), viewController: viewController)   // 0x1cdff7ad8, 0x1cdff7b04, 0x1ce0bd1a4
    }
}
#endif
