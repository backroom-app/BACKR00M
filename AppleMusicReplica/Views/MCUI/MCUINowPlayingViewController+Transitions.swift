#if MCUI_NEEDS_NPVM
import UIKit

extension MCUI.NowPlayingViewController {
    // 0x1ce24b0b4
    final class BackdropView: UIView {}

    // UNREAD 0x1ce18b42c
    func unread_1ce18b42c(_ backdrop: BackdropView) {
        fatalError("UNREAD 0x1ce18b42c")
    }

    // UNREAD 0x1e790e888
    var unreadField0x888: MCUI.ContentViewController? {
        fatalError("UNREAD 0x1e790e888")
    }

    // UNREAD 0x1e6368b90
    var unreadField0xb90: UIView {
        fatalError("UNREAD 0x1e6368b90")
    }
}

// UNREAD 0x1ce1b57ec
func unread_1ce1b57ec_vt78(_ controller: MCUI.ContentViewController, _ flag: Bool) -> MCUI.ContentViewController {
    fatalError("UNREAD 0x1ce1b57ec")
}

// UNREAD 0x1ce1b57ec
func unread_1ce1b57ec_vtA0(_ controller: MCUI.ContentViewController, _ old: UIView?) {
    fatalError("UNREAD 0x1ce1b57ec")
}

// UNREAD 0x1ce1bdf84
func unread_1ce1bdf84(_ value: UIView?, on controller: MCUI.ContentViewController) {
    fatalError("UNREAD 0x1ce1bdf84")
}
#endif

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
import UIKit
import os

struct NowPlayingPresentationSnapshot {
    var f00: Double
    var f08: Double
    var tagWord: UInt64
    var f18: Double
    var f20: Double
    var f28: Double
    var f30: Double
    var f38: UInt8
}

extension MCUI.NPVM.WindowProperties {
    // UNREAD 0x260
    var unreadSnapshot260: NowPlayingPresentationSnapshot {
        fatalError("UNREAD 0x260")
    }
}

// UNREAD 0x1cdf3f7f4
func unread_1cdf3f7f4(_ host: UIView, _ windowProperties: MCUI.NPVM.WindowProperties) -> NowPlayingPresentationSnapshot {
    fatalError("UNREAD 0x1cdf3f7f4")
}

extension MCUI.NowPlayingViewController {
    func collapseToMiniBar(animated: Bool) {
        unread_1ce18b42c(backdropView!)                                  // 0x1ce1b975c
        unread_1ce1b57ec(expandedVC!)                                    // 0x1ce1b9780
        unread_1cdeec340(true)                                           // 0x1ce1b978c
        let viewModel = nowPlayingController.viewModel                   // 0x1ce1b97c4
        let presentation = viewModel.presentation                        // 0x1ce1b97cc
        presentation.playerStyle = .mini                                 // 0x1ce1b97e0
        // UNREAD 0x1ce1b97f8
        let lifecycle = nowPlayingController.viewModel.lifecycle         // 0x1ce1b9854
        if lifecycle.transitionPhase == .collapsed {                     // 0x1ce1b9874
            lifecycle.unread_1ce18f6c8(.collapsed)                       // 0x1ce1b9884
        } else {
            lifecycle.transitionPhase = .collapsed                       // 0x1ce1b98b4
        }
        // UNREAD 0x1ce1b9a40
        Task { @MainActor in                                             // 0x1ce1b9abc
            // UNREAD 0x1ce217d08
        }
        // UNREAD 0x1ce1b9ad8
    }

    func unread_1ce1b57ec(_ incoming: MCUI.ContentViewController) {
        let collapsed = collapsedVC!                                     // 0x1ce1b5814
        if collapsed.parent != nil {                                     // 0x1ce1b5824
            collapsed.willMove(toParent: nil)                            // 0x1ce1b5844
            collapsed.removeFromParent()                                 // 0x1ce1b5858
        }
        if let b = unreadField0x888 {                                    // 0x1ce1b585c
            let src: MCUI.ContentViewController? = (incoming == b) ? expandedVC : b   // 0x1ce1b5878
            if let src {
                let r = unread_1ce1b57ec_vt78(src, false)                // 0x1ce1b58c4
                unread_1ce1bdf84(nil, on: r)                             // 0x1ce1b58f8
                let old = r.contentView                                  // 0x1ce1b5908
                r.contentView = nil                                      // 0x1ce1b5910
                unread_1ce1b57ec_vtA0(r, old)                            // 0x1ce1b5940
            }
        }
        unread_1ce1bdf84(backdropView, on: incoming)                     // 0x1ce1b5964
        let view = collapsed.view                                        // 0x1ce1b5990
        let old = incoming.contentView                                   // 0x1ce1b599c
        incoming.contentView = view                                      // 0x1ce1b59a4
        unread_1ce1b57ec_vtA0(incoming, old)                             // 0x1ce1b59c0
        if let b = unreadField0x888, incoming === b {                    // 0x1ce1b59ec
            incoming.addChild(collapsed)                                 // 0x1ce1b5a10
            collapsed.didMove(toParent: incoming)                        // 0x1ce1b5a2c
        }
        _ = unread_1ce1b57ec_vt78(incoming, true)                        // 0x1ce1b5a68
    }

    func setSystemGlass() {
        let lifecycle = nowPlayingController.viewModel.lifecycle         // 0x1ce1b9c48
        let phase = lifecycle.transitionPhase                            // 0x1ce1b9cc4
        let collapsed = collapsedVC!                                     // 0x1ce1b9cd4
        let contrast = collapsed.traitCollection.accessibilityContrast.rawValue  // 0x1ce1b9cdc
        let dark = phase == .expanded && contrast != 1                   // 0x1ce1b9cf8
        // UNREAD 0x1ce1b9d64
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

    func nowPlayingPresentationState() -> NowPlayingPresentationSnapshot {
        let model = nowPlayingController.viewModel                       // 0x1ce1ba45c
        let observed = model.windowProperties                            // 0x1ce1ba464
        let snapshot = observed.unreadSnapshot260                        // 0x1ce1ba4d0
        if snapshot.tagWord & 0xff00 != 0x500 {                          // 0x1ce1ba504
            return snapshot                                              // 0x1ce1ba550
        }
        let host: UIView
        if unread_1ce1b5df8().window == nil {                            // 0x1ce1ba514
            let view = view!                                             // 0x1ce1ba574
            host = (view.window as UIView?) ?? view                      // 0x1ce1ba58c
        } else {
            host = unreadField0xb90                                      // 0x1ce1ba538
        }
        let observedAgain = nowPlayingController.viewModel.windowProperties   // 0x1ce1ba5b8
        return unread_1cdf3f7f4(host, observedAgain)                     // 0x1ce1ba5d8
    }
}
#endif
