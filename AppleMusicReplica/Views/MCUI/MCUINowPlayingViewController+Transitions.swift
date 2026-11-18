#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
import UIKit
import os

extension MCUI.NowPlayingViewController {
    func collapseToMiniBar(animated: Bool) {
        backdropView!.unread_1ce18b42c()                                  // 0x1ce1b975c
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
        let observed = model.unreadField0xa8                             // 0x1ce1ba464
        let snapshot = observed.unreadSnapshot260                        // 0x1ce1ba4d0
        if snapshot.unreadTagWord & 0xff00 != 0x500 {                    // 0x1ce1ba504
            return snapshot                                              // 0x1ce1ba550
        }
        let host: UIView
        if unread_1ce1b5df8().window == nil {                            // 0x1ce1ba514
            let view = view!                                             // 0x1ce1ba574
            host = (view.window as UIView?) ?? view                      // 0x1ce1ba58c
        } else {
            host = unreadField0xb90                                      // 0x1ce1ba538
        }
        let observedAgain = nowPlayingController.viewModel.unreadField0xa8   // 0x1ce1ba5b8
        return unread_1cdf3f7f4(host, observedAgain)                     // 0x1ce1ba5d8
    }
}
#endif
