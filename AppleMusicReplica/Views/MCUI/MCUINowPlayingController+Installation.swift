// 0x1ce0b84b0, 0x1ce0b850c, 0x1ce0b8c5c
import UIKit
import os
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

extension MCUI {

    // 0x1ce244290, 0x1ce2442ac, 0x1ce0b8534, 0x1ce0b8538

    struct NowPlayingStandaloneMiniPlayerConfiguration {}          // 0x1ce244290
    struct NowPlayingStandaloneFullWindowPlayerConfiguration {}    // 0x1ce2442ac

    // 0x1ce244274, 0x1ce0b8ab8, 0x1ce0b8ac8
    struct NowPlayingFullWindowPlayerConfiguration {   // 0x1ce2442c8
        var didUpdateSelectedHostedContent: ((NPVM.NowPlayingHostedContentID?, NPVM.NowPlayingHostedContentID?) -> Void)?
    }

    struct NowPlayingInstallationConfiguration {
        var fullWindowPlayerConfiguration: NowPlayingFullWindowPlayerConfiguration = NowPlayingFullWindowPlayerConfiguration()
        var lifecycle: Lifecycle

        // 0x1ce2442e4
        struct Lifecycle {
            var willShowFullWindowPlayer: ((Bool) -> Void)?
            var didShowFullWindowPlayer: ((Bool) -> Void)?
            var willHideFullWindowPlayer: ((Bool) -> Void)?
            var didHideFullWindowPlayer: ((Bool) -> Void)?
        }
    }

    // 0x1ce244300

#if MCUI_NEEDS_MCUI
#if MCUI_NEEDS_NPVM
    @MainActor class NowPlayingInstallation<Controller: NowPlayingController> {   // 0x1ce244300
        var nowPlayingViewController: NowPlayingViewController<Controller>   // 0x1ce0b8a78
        var delegateAdapter: DelegateAdapter<Controller>   // 0x1ce0b8ad0

        // 0x1ce0b8a54, 0x1cded4708
        // 0x1cdeef28c
        init(nowPlayingViewController: NowPlayingViewController<Controller>, configuration: NowPlayingInstallationConfiguration) {
            self.nowPlayingViewController = nowPlayingViewController                          // 0x1ce0b8a78
            self.delegateAdapter = DelegateAdapter<Controller>(configuration: configuration)   // 0x1cdedd834
            nowPlayingViewController.delegate = self.delegateAdapter   // 0x1cdeef28c, 0x1ee6b0f18
        }

        // 0x1ce24435c
        enum FullWindowPlayerState {
            case shown(ShownState)
            case notShown

            // 0x1ce244398
            struct ShownState {
                var fullWindowPlayerViewController: UIViewController   // 0x1ce0b853c, 0x1ce0b8544, 0x1ce0b8570
            }
        }

        // 0x1ce0b8a54, 0x1cded4708
        // 0x1cdedd834
        // 0x1cdeef28c, 0x1ee6b0f18
        // 0x1ce0b8af8
        // 0x1ce0b8444

        // 0x1ce0b8614
        var fn_1ce0b8614: NPVM.NowPlayingViewModel { nowPlayingViewController.nowPlayingController.viewModel }

        // 0x1ce0b8590
        var isMiniPlayerShown: Bool { fn_1ce0b8614.presentation.isMiniPlayerInstalled }

        // 0x1ce0b86b8
        var isFullWindowPlayerShown: Bool {
            if case .shown = fullWindowPlayerState { return true }
            return false
        }

        // 0x1ce0b86f8
        var fullWindowPlayerState: FullWindowPlayerState {
            if fn_1ce0b8614.presentation.playerStyle == .fullScreen {
                if let expanded = fn_1ce1c1960 {
                    return .shown(FullWindowPlayerState.ShownState(fullWindowPlayerViewController: expanded))
                }
                return .notShown
            }
            return .notShown
        }

        // 0x1ce1c1960
        var fn_1ce1c1960: ExpandedViewController? { nowPlayingViewController.expandedVC }

        // 0x1ce0b87cc, 0x1ce0b87dc, 0x1ce0b87ec
        // 0x1ce0b87cc
        // 0x1ce0b87dc
        // 0x1ce12a50c
        // 0x1ce0b89c4, 0x1ce0b87d4, 0x1ce0b87e4
        // func showFullWindowPlayer(animated: Bool) { <log>; transition(to: .fullScreen, animated: animated) }   // 0x1ce0b89e4
        // func hideFullWindowPlayer(animated: Bool) { <log>; transition(to: .mini, animated: animated) }         // 0x1ce0b89e4

        // 0x1ce0b8a30
#if MCUI_APPLE_INTERNAL
        func fn_1ce0b8a30() -> (any PPTTestHost)? { fn_1ce1b4efc(nowPlayingViewController) }

        // 0x1ce1b4efc, 0x1e790e898, 0x1ce217f38
        func fn_1ce1b4efc(_ viewController: NowPlayingViewController<Controller>) -> (any PPTTestHost)? {
            guard let uiHostingController = viewController.uiHostingController else { return nil }
            return uiHostingController as? any PPTTestHost
        }
#endif

        // 0x1ce0b8b40
        // 0x1ce0b8d08
        //        hideFullWindowPlayer(animated: false)                              // 0x1ce0b8d80
        // 0x1ce0b8e10
        // 0x1cdeee30c
        func showMiniPlayer(animated: Bool) {
            fn_1cdec53c4(animated, "NowPlayingInstallation: showMiniPlayer. animated: %{bool}d") { viewController, flag in
                viewController.install_1cdee1050(animated: flag)  // 0x1cdee1050
            }
        }

        func fn_1cdeee378(_ animated: Bool) {  // 0x1cdeee378
            // 0x1cdee0d48
            fn_1cdec53c4(animated, "NowPlayingInstallation: hideMiniPlayer. animated: %{bool}d") { viewController, flag in  // 0x1cdec53c4
                viewController.fn_1cdee0d48(animated: flag)  // 0x1cdee0d48
            }
        }
        // 0x1cdec53c4
        func fn_1cdec53c4(_ animated: Bool, _ format: StaticString, _ action: (NowPlayingViewController<Controller>, Bool) -> Void) {
            // 0x1cdec53f8
            MCUI.nowPlayingLogger.log("NowPlayingInstallation: hideMiniPlayer. animated: \(animated)")
            // 0x1cdec555c
            action(nowPlayingViewController, animated)
        }
        // 0x1ce0b8f08
        // 0x1ce1b5d44
        func fn_1ce1b5d44(_ viewController: NowPlayingViewController<Controller>) -> UIView? {
            if viewController.parent == nil { return nil }                 // 0x1ce1b5d58..0x1ce1b5d68
            viewController.willMove(toParent: nil)                         // 0x1ce1b5d70..0x1ce1b5d78
            viewController.view!.removeFromSuperview()                     // 0x1ce1b5d7c..0x1ce1b5d94
            viewController.removeFromParent()                              // 0x1ce1b5d9c..0x1ce1b5da0
            let hostedView = viewController.geometryTrackingView           // 0x1ce1b5da4
            hostedView.removeFromSuperview()                               // 0x1ce1b5dac
            return hostedView                                              // 0x1ce1b5db0
        }
        // 0x1ce0b9018
        // 0x1ce0b9058, 0x1ce0b9018
    }
#endif
#endif

#if MCUI_NEEDS_MCUI
    // 0x1ce2443f4
    // 0x1ee6b0f18
    class DelegateAdapter<Controller: NowPlayingController>: NowPlayingViewControllerDelegate {
        let configuration: NowPlayingInstallationConfiguration
        init(configuration: NowPlayingInstallationConfiguration) { self.configuration = configuration }

        // 0x1ce0b91a0
        func willTransition(from: MCUI.NPVM.PlayerStyle, to: MCUI.NPVM.PlayerStyle, animated: Bool) {
            // 0x1ce0b9300
            MCUI.nowPlayingLogger.log(level: .default, "NowPlayingInstallation: handling willTransition(from: \(String(describing: from), privacy: .public) to: \(String(describing: to), privacy: .public) animated: \(animated, privacy: .public)")   // 0x1ce0b9384
            if to == .fullScreen {                                                                  // 0x1ce0b93f4
                configuration.lifecycle.willShowFullWindowPlayer?(animated)                          // 0x1ce0b943c
            } else if from == .fullScreen {                                                         // 0x1ce0b9400
                configuration.lifecycle.willHideFullWindowPlayer?(animated)                          // 0x1ce0b9408
            }
        }

        // 0x1ce0b9498
        func didTransition(from: MCUI.NPVM.PlayerStyle, to: MCUI.NPVM.PlayerStyle, animated: Bool) {
            MCUI.nowPlayingLogger.log(level: .default, "NowPlayingInstallation: handling didTransition(from: \(String(describing: from), privacy: .public) to: \(String(describing: to), privacy: .public) animated: \(animated, privacy: .public)")   // 0x1ce0b967c
            if to == .fullScreen {                                                                  // 0x1ce0b96ec
                configuration.lifecycle.didShowFullWindowPlayer?(animated)                           // 0x1ce0b9734
            } else if from == .fullScreen {                                                         // 0x1ce0b96f8
                configuration.lifecycle.didHideFullWindowPlayer?(animated)                           // 0x1ce0b9700
            }
        }

        // 0x1ce0b9790
        func didUpdateSelectedContent(from: MCUI.NPVM.NowPlayingHostedContentID?, to: MCUI.NPVM.NowPlayingHostedContentID?) {
            MCUI.nowPlayingLogger.log(level: .default, "NowPlayingInstallation: handling didUpdateSelectedContent(from: \(String(describing: from), privacy: .public) to: \(String(describing: to), privacy: .public)")   // 0x1ce0b99a0
            configuration.fullWindowPlayerConfiguration.didUpdateSelectedHostedContent?(from, to)   // 0x1ce0b9a6c
        }
    }
#endif
}

#if MCUI_NEEDS_MCUI
#if MCUI_NEEDS_NPVM
extension MCUI.NowPlayingController {
    // 0x1cded4664
    func install(in tabBarController: UITabBarController, configuration: MCUI.NowPlayingInstallationConfiguration) -> MCUI.NowPlayingInstallation<Self> {
        // 0x1ce1b3adc, 0x1cded46c8
        let viewController = MCUI.NowPlayingViewController(nowPlayingController: self)   // 0x1cded4738, 0x1cded4854
        // 0x1ce1b3d9c
        // 0x1cdead640
        let alreadyHosted = viewController.hostingViewController.map { $0 == tabBarController } ?? false   // 0x1ce1b3dc4..0x1ce1b3e08
        if !alreadyHosted {
            viewController.hostingViewController = tabBarController   // 0x1ce1b3e0c, 0x1ce1b3e24
            viewController.fn_1cdeec340(true)                                       // 0x1ce1b3e28
            tabBarController.tabBar.backgroundColor = UIColor.clear   // 0x1ce1b3e38, 0x1ce1b3e70
            tabBarController.tabBar._setBackgroundView(UIView())   // 0x1ce1b3e7c, 0x1ce1b3eac
            tabBarController.addChild(viewController)   // 0x1ce1b3eb8, 0x1ce1b3ec0
            if let tabBarView = tabBarController.view, let viewControllerView = viewController.view {   // 0x1ce1b3ec4, 0x1ce1b3edc
                tabBarView.addSubview(viewControllerView)                                 // 0x1ce1b3ef0..0x1ce1b3efc
                viewController.didMove(toParent: tabBarController)                        // 0x1ce1b3f08..0x1ce1b3f10
                // 0x1ce1b3f14, 0x1ce1b3f60
                if let probeView = viewController.view, probeView.responds(to: Selector("_accessibilitySetSortPriority:")) {
                    probeView._accessibilitySetSortPriority(-1)
                }
            }
        }
        return MCUI.NowPlayingInstallation(nowPlayingViewController: viewController, configuration: configuration)   // 0x1ce0b8a54
    }
}
#endif
#endif

extension MCUI /* NowPlayingController */ {
    // 0x1ce0b847c
    // 0x1ce0b84d8
    // 0x1cded4664
}

// 0x1ce0b90e8
