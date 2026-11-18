#if MCUI_NEEDS_NPVM
import UIKit
import Combine

// UNREAD 0x1ce24774c
final class BackdropHostView: UIView {}

// UNREAD 0x1ce24b1a0
final class GradientView: UIView {}

// UNREAD 0x1ce24b21c
final class VideoOverlayView: UIView {}

extension MCUI.NowPlayingViewController {
    // 0x1ce24b0b4
    final class BackdropView: UIView {
        // 0x1cdeea710
        init(_ viewModel: MCUI.NPVM.NowPlayingViewModel) {
            subscriptions = []                                                   // 0x1cdeeac10
            materialBackgroundView = nil                                                  // 0x1cdeeac24
            self.viewModel = viewModel                                            // 0x1cdeeac38
            videoOverlayView = VideoOverlayView()                                   // 0x1cdeeac84
            let highContrast = UIView()                                             // 0x1cdeeaca0
            highContrast.backgroundColor = UIColor.systemBackground                 // 0x1cdeeacec
            highContrast.alpha = 0                                                  // 0x1cdeead00
            highContrastBackground = highContrast                                         // 0x1cdeeacb4
            let debug = UIView()                                                    // 0x1cdeead08
            debug.backgroundColor = UIColor.red                                     // 0x1cdeead40
            debug.isHidden = true                                                   // 0x1cdeead54
            debugOverlay = debug                                                // 0x1cdeead18
            let gradient = GradientView()                                           // 0x1cdeead70
            gradient.alpha = 0                                                      // 0x1cdeead84
            (gradient.layer as! CAGradientLayer).locations = [NSNumber(value: 0.5), NSNumber(value: 1.0)]  // 0x1cdeeae20
            gradientView = gradient                                             // 0x1cdeead7c
            super.init(frame: .zero)                                                // 0x1cdeeae3c
            // UNREAD 0x1cdeeae84
            // UNREAD 0x1cdeeaef4
            // UNREAD 0x1cdeeb9c8
            // UNREAD 0x1cdeebb84
            // UNREAD 0x1cdeedb34
        }

        var subscriptions: Set<AnyCancellable>                                     // 0x1ce24b0b4
        var materialBackgroundView: BackdropHostView?                              // 0x1ce24b0b4
        var videoOverlayView: VideoOverlayView                                     // 0x1ce24b0b4
        var debugOverlay: UIView                                                   // 0x1ce24b0b4
        var highContrastBackground: UIView                                         // 0x1ce24b0b4
        var gradientView: GradientView                                             // 0x1ce24b0b4
        weak var viewModel: MCUI.NPVM.NowPlayingViewModel?                         // 0x1ce24b0b4

        required init?(coder: NSCoder) {
            fatalError("UNREAD init(coder:) 0x1ce24b0b4")
        }
    }

    // 0x1ce18b42c
    func unread_1ce18b42c(_ backdrop: BackdropView) {
        backdrop.materialBackgroundView?.alpha = 0                             // 0x1ce18b454
        backdrop.gradientView.alpha = 0                              // 0x1ce18b468
        backdrop.highContrastBackground.alpha = 0                              // 0x1ce18b47c
        unread_1ce18b484(backdrop)                                       // 0x1ce18b484
        unread_1cdeeded0(false)                                          // 0x1ce18b4a0
    }

    // UNREAD 0x1ce18b484
    func unread_1ce18b484(_ backdrop: BackdropView) {
        fatalError("UNREAD 0x1ce18b484")
    }

    // UNREAD 0x1cdeeded0
    func unread_1cdeeded0(_ flag: Bool) {
        fatalError("UNREAD 0x1cdeeded0")
    }

    // UNREAD 0x1e6368b90
    var unreadField0xb90: UIView {
        fatalError("UNREAD 0x1e6368b90")
    }
}

#endif

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
import UIKit
import os

extension MCUI.NowPlayingViewController {
    func unread_1ce1b57ec(_ incoming: MCUI.ContentViewController) {
        let collapsed = collapsedVC!                                     // 0x1ce1b5814
        if collapsed.parent != nil {                                     // 0x1ce1b5824
            collapsed.willMove(toParent: nil)                            // 0x1ce1b5844
            collapsed.removeFromParent()                                 // 0x1ce1b5858
        }
        if let b = expandedVC {                                          // 0x1ce1b585c
            let src: MCUI.ContentViewController? = (incoming == b) ? expandedVC : b   // 0x1ce1b5878
            if let src {
                src.isActive = false                                     // 0x1ce1b58c4
                src.backdropView = nil                                   // 0x1ce1b58f8
                src.contentView = nil                                    // 0x1ce1b5910
            }
        }
        incoming.backdropView = backdropView                             // 0x1ce1b5964
        let view = collapsed.view                                        // 0x1ce1b5990
        incoming.contentView = view                                      // 0x1ce1b59a4
        if let b = expandedVC, incoming === b {                          // 0x1ce1b59ec
            incoming.addChild(collapsed)                                 // 0x1ce1b5a10
            collapsed.didMove(toParent: incoming)                        // 0x1ce1b5a2c
        }
        incoming.isActive = true                                         // 0x1ce1b5a68
    }

    func setSystemGlass() {
        let lifecycle = nowPlayingController.viewModel.lifecycle         // 0x1ce1b9c48
        let phase = lifecycle.transitionPhase                            // 0x1ce1b9cc4
        let collapsed = collapsedVC!                                     // 0x1ce1b9cd4
        let contrast = collapsed.traitCollection.accessibilityContrast.rawValue  // 0x1ce1b9cdc
        let dark = phase == .expanded && contrast != 1                   // 0x1ce1b9cf8
        // 0x1ce1b9d64
        let expanded = phase == .expanded                                // 0x1ce1b9d7c
        let highContrast = contrast == 1                                 // 0x1ce1b9d74
        MCUI.nowPlayingLogger.log(level: .default, "NowPlayingViewController setting system glass to dark=\(dark, privacy: .public) because expanded=\(expanded, privacy: .public) and highContrast=\(highContrast, privacy: .public)")  // 0x1ce1b9de4
        if dark {                                                        // 0x1ce1b9e40
            var overrides = collapsed.traitOverrides                     // 0x1ce1b9e58
            overrides.userInterfaceStyle = .dark                         // 0x1ce1b9e70
            collapsed.traitOverrides = overrides                         // 0x1ce1b9eb8
        } else {
            var overrides = collapsed.traitOverrides                     // 0x1ce1b9e98
            overrides.remove(UITraitUserInterfaceStyle.self)             // 0x1ce1b9eac
            collapsed.traitOverrides = overrides                         // 0x1ce1b9eb8
        }
    }

}
#endif
