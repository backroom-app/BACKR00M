// Literal port of MediaCoreUI/NowPlayingController+Installation.swift (iOS 27.0.1, 24A446). PARTIAL: see UNREAD markers.
// File-name string referenced at 0x1ce0b84b0, 0x1ce0b850c, 0x1ce0b8c5c.
// Code range of this file: 0x1ce0b8444 ... ~0x1ce0b9300+ (end not pinned; see UNREAD at the bottom).
// Depends on (other files): NowPlayingViewController (+ its DelegateAdapter), NowPlayingViewModel, NowPlayingController (protocol),
//   NowPlayingFullWindowPlayerConfiguration, PPTTestHost, MCUI.PlayerStyle / MCUI.Presentation (MCUIArtwork.swift).
import UIKit

extension MCUI {

    // MARK: - Configurations (descriptors 0x1ce244290 / 0x1ce2442ac, both field-less structs; inits are `ret` at 0x1ce0b8534 / 0x1ce0b8538)

    struct NowPlayingStandaloneMiniPlayerConfiguration {}          // 0x1ce244290
    struct NowPlayingStandaloneFullWindowPlayerConfiguration {}    // 0x1ce2442ac

    /// descriptor 0x1ce244274. Value size 0x50 (copied as 5x16 bytes at 0x1ce0b8ab8..0x1ce0b8ac8).
    struct NowPlayingInstallationConfiguration {
        // fullWindowPlayerConfiguration: NowPlayingFullWindowPlayerConfiguration   // needs NowPlayingFullWindowPlayerConfiguration (other file)
        var lifecycle: Lifecycle

        /// descriptor 0x1ce2442e4. Four optional closures taking Bool (mangled `ySbcSg`).
        struct Lifecycle {
            var willShowFullWindowPlayer: ((Bool) -> Void)?
            var didShowFullWindowPlayer: ((Bool) -> Void)?
            var willHideFullWindowPlayer: ((Bool) -> Void)?
            var didHideFullWindowPlayer: ((Bool) -> Void)?
        }
    }

    // MARK: - NowPlayingInstallation (class, descriptor 0x1ce244300; generic over <NowPlayingViewController>, size 0x20 = header + 2 fields)

    class NowPlayingInstallation<Controller> {   // generic parameter name is ours (not recorded); field types below: descriptor 0x1ce244300
        // Stored properties in field-descriptor order:
        // var nowPlayingViewController: NowPlayingViewController<Controller>   // +0x10  needs NowPlayingViewController (other file); init 0x1ce0b8a54 UNREAD
        // var delegateAdapter: DelegateAdapter<Controller>                     // +0x18  needs DelegateAdapter (other file)

        /// descriptor 0x1ce24435c. Case order = raw value: shown(0), notShown(1).
        enum FullWindowPlayerState {
            case shown(ShownState)
            case notShown

            /// descriptor 0x1ce244398.
            struct ShownState {
                var fullWindowPlayerViewController: UIViewController   // get 0x1ce0b853c (retain), set 0x1ce0b8544 (release old, store), modify 0x1ce0b8570
            }
        }

        // init(nowPlayingViewController:configuration:) 0x1ce0b8a54 (called from install(in:configuration:) at 0x1cded4708):
        //   stores vc at +0x10; builds DelegateAdapter via 0x1cdedd834; allocObject 0x60 and copies the 0x50-byte configuration into it
        //   (retained boxed copy, stored at +0x18); then 0x1cdeef28c(adapter, 0x1ee6b0f18 ...).  UNREAD 0x1cdedd834 / 0x1cdeef28c bodies.
        // 0x1ce0b8af8 : boxes the configuration (allocObject 0x60, copy 0x50 bytes).
        // 0x1ce0b8444 : outlined copy of the configuration via swift_cvw_initWithCopy.

        // isMiniPlayerShown getter, 0x1ce0b8590
        //   vm = 0x1ce0b8614(self)  -> dynamic witness call through the controller (x20+0x10 = viewController, witness slots +0x50/+0x58, key 0x6ae1)
        //   p = vm[+0x20]  (Presentation); Observation.registrar.access(p, keyPath 0x1ce207460); return p.isMiniPlayerInstalled (byte +0x11)
        // var isMiniPlayerShown: Bool   UNREAD 0x1ce0b8614 exact witness chain (needs NowPlayingViewController/NowPlayingViewModel, other files)

        // isFullWindowPlayerShown getter, 0x1ce0b86b8
        //   = (fullWindowPlayerState getter returns non-nil VC) -> release -> return nonNil
        // var isFullWindowPlayerShown: Bool   needs fullWindowPlayerState (below)

        // fullWindowPlayerState getter, 0x1ce0b86f8
        //   p = 0x1ce0b8614(self)[+0x20]; access keyPath 0x1ce207488; if p.playerStyle (byte +0x12) == 1 (fullScreen),
        //   result = 0x1ce1c1960(viewController) retained, nil -> notShown; else notShown.
        // UNREAD 0x1ce1c1960 (other file: NowPlayingViewController full-window VC accessor)

        // showFullWindowPlayer(animated:) 0x1ce0b87cc, hideFullWindowPlayer(animated:) 0x1ce0b87dc share body 0x1ce0b87ec:
        //   Logger (default log type): "NowPlayingInstallation: showFullWindowPlayer. animated: %{bool}d" (0x1ce0b87cc)
        //                              "NowPlayingInstallation: hideFullWindowPlayer. animated: %{bool}d" (0x1ce0b87dc)
        //   then viewController.transition(to: <style>, animated:)  (NowPlayingController.transition(to:animated:) 0x1ce12a50c)
        //   style byte stored at 0x1ce0b89c4 = x21 (show passes 1 = .fullScreen, hide passes 0 = .mini; w2 set at 0x1ce0b87d4 / 0x1ce0b87e4)
        // func showFullWindowPlayer(animated: Bool) { <log>; transition(to: .fullScreen, animated: animated) }   // 0x1ce0b89e4
        // func hideFullWindowPlayer(animated: Bool) { <log>; transition(to: .mini, animated: animated) }         // 0x1ce0b89e4
        //   needs NowPlayingController.transition(to:animated:) (other file); Logger plumbing UNREAD

        // pptTestHost getter, 0x1ce0b8a30: tail-calls 0x1ce1b4efc(viewController)   UNREAD (PPTTestHost, other file)

        // deinit, 0x1ce0b8b40 (@MainActor isolated: swift_task_isCurrentExecutor, else reportUnexpectedExecutor(file, 0x33, line 0x17f))
        //   1. if isFullWindowPlayerShown: log "NowPlayingInstallation: deinit. hiding full window player as it's currently shown." (0x1ce0b8d08)
        //        hideFullWindowPlayer(animated: false)                              // 0x1ce0b8d80
        //   2. if isMiniPlayerShown:   log "NowPlayingInstallation: deinit. hiding mini player as it's currently shown." (0x1ce0b8e10)
        //        0x1cdeee378(false)  // hide mini player, UNREAD body
        //   3. log "NowPlayingInstallation: deinit. Uninstalling NowPlayingViewController from its parent" (0x1ce0b8f08)
        //        0x1ce1b5d44(viewController)  // uninstall from parent, UNREAD body
        //   4. release viewController (+0x10), release delegateAdapter (+0x18)
        // __isolated_deallocating_deinit 0x1ce0b9018: deinit; swift_deallocClassInstance(size 0x20, align 7)
        // __deallocating_deinit 0x1ce0b9058: swift_task_deinitOnExecutor(self, 0x1ce0b9018, MainActor.shared.unownedExecutor)
    }
}

// MARK: - NowPlayingController extension (protocol defined elsewhere). Both bodies are assertionFailure on this platform (iOS).
extension MCUI /* NowPlayingController */ {
    // 0x1ce0b847c: makeMiniPlayer(configuration:) -> UIView
    //   _assertionFailure("Fatal error", "makeMiniPlayer(configuration:) is not available on this platform.", file, line 0x41 (65), flags 2)
    // 0x1ce0b84d8: makeFullWindowPlayer(configuration:) -> UIView
    //   _assertionFailure("Fatal error", "makeFullWindowPlayer(configuration:) is not available on this platform.", file, line 0x47 (71), flags 2)
    // install(in: UITabBarController, configuration:) -> NowPlayingInstallation<Self>  is at 0x1cded4664 (another file); see report.
}

// UNREAD 0x1ce0b90e8..: configuration destroy (releases 5 closure pairs), 0x1ce0b9170 dealloc of boxed config, 0x1ce0b91a0.. a Logger function (end of file not pinned).
