#if MCUI_NEEDS_NPVM
import UIKit
import SwiftUI

extension NowPlayingViewControllerDelegate {
    func unread_1ce1bc478(_ a: inout Bool, _ b: inout Bool, _ c: Bool) {
        preconditionFailure("UNREAD 0x1ce1bc478")
    }

    func unread_1ce1b983c(_ a: inout Bool, _ b: inout Bool, _ c: Bool) {
        preconditionFailure("UNREAD 0x1ce1b983c")
    }
}

extension MCUI.NowPlayingViewController {
    // 0x1ce1bc350
    func unread_1ce1bc350() {
        let container = collapsedVC!.miniPlayerContainer              // 0x1ce1bc35c..0x1ce1bc384
        container.hidesBackground = isMiniPlayerInstalled             // 0x1ce1bc38c..0x1ce1bc398
    }

    // 0x1ce1bc3c4
    func unread_1ce1bc3c4(reversed: Bool, ctx: UIViewControllerContextTransitioning) {
        if reversed {                                                 // 0x1ce1bc41c
            if let d = delegate {                                     // 0x1ce1bc42c..0x1ce1bc438
                var a = true                                          // 0x1ce1bc450
                var b = false                                         // 0x1ce1bc454
                d.unread_1ce1bc478(&a, &b, true)                      // 0x1ce1bc458..0x1ce1bc478
            }
            let lifecycle = nowPlayingController.viewModel.lifecycle  // 0x1ce1bc48c..0x1ce1bc4ac
            lifecycle.transitionPhase = .collapsing                   // 0x1ce1bc4b8..0x1ce1bc588
            if isMiniPlayerInstalled {                                // 0x1ce1bc594..0x1ce1bc59c
                let p = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                    .transitionSpringParametersHighSpeed(false)       // 0x1ce1bc5a0..0x1ce1bc5d8
                let a = Animation.spring(response: p._response * 0.8, dampingFraction: p._dampingRatio, blendDuration: 0)   // 0x1ce1bc5dc..0x1ce1bc61c
                withAnimation(a) {                                    // 0x1ce1bc644
                    nowPlayingController.viewModel.presentation.playerStyle = .mini   // 0x1ce1bc668
                }
            }
        } else {                                                      // 0x1ce1bc4dc
            if !ctx.isInteractive { unread_1ce1b9f0c() }              // 0x1ce1bc4e0..0x1ce1bc4ec
        }
    }

    // 0x1ce1b9694
    func collapseToMiniBar(animated: Bool) {
        unread_1ce18b42c(backdropView!)                                 // 0x1ce1b9744
        unread_1ce1b57ec(collapsedVC!)                                  // 0x1ce1b9764
        unread_1cdeec340(true)                                          // 0x1ce1b9788
        let presentation = nowPlayingController.viewModel.presentation  // 0x1ce1b9790
        presentation.playerStyle = .mini                                // 0x1ce1b97d8
        if let d = delegate {                                           // 0x1ce1b97e8
            var a = true                                                // 0x1ce1b9814
            var b = false                                               // 0x1ce1b9818
            d.unread_1ce1b983c(&a, &b, animated)                        // 0x1ce1b981c
        }
        let lifecycle = nowPlayingController.viewModel.lifecycle        // 0x1ce1b9848
        if lifecycle.transitionPhase == .collapsed {                    // 0x1ce1b9874
            lifecycle.unread_1ce18f6c8(.collapsed)                      // 0x1ce1b9884
        } else {
            lifecycle.transitionPhase = .collapsed                      // 0x1ce1b98b4
        }
        Task(priority: nil) { @MainActor [self] in                      // 0x1ce1b9928
            await unread_1ce1b9694_body()                               // 0x1ce217d10, 0x1ce217d08
        }
    }

    // 0x1ce1b61b0
    func unread_1ce1b61b0() {
        preconditionFailure("UNREAD 0x1ce1b61b0")
    }

    // 0x1ce217d10
    func unread_1ce1b9694_body() async {
        unread_1ce1b61b0()                                            // 0x1ce1b8190
    }
}
#endif
