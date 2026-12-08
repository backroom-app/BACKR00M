#if MCUI_NEEDS_NPVM
import UIKit
import SwiftUI

extension MCUI.NowPlayingViewController {
    // 0x1ce1bc350
    func fn_1ce1bc350() {
        let container = collapsedVC!.miniPlayerContainer              // 0x1ce1bc35c..0x1ce1bc384
        container.hidesBackground = isMiniPlayerInstalled             // 0x1ce1bc38c..0x1ce1bc398
#if DEBUG && MCUI_LIVE
        logGlassState("start")
        logHostingPlacement("transition start phase=\(nowPlayingController.viewModel.lifecycle.transitionPhase)")
#endif
    }

#if DEBUG && MCUI_LIVE
    func logHostingPlacement(_ stage: String) {
        let hosting = uiHostingController?.view
        let window = hosting?.window ?? collapsedVC?.miniPlayerContainer.window
        let container = collapsedVC?.miniPlayerContainer
        let hostingFrame = hosting.map { $0.convert($0.bounds, to: window) } ?? .null
        let containerFrame = container.map { $0.convert($0.bounds, to: window) } ?? .null
        let superviewName = hosting?.superview.map { "\(type(of: $0))" } ?? "nil"
        TouchLog.log("mcui hosting \(stage) superview=\(superviewName) frameInWindow=\(hostingFrame) frame=\(hosting?.frame ?? .null) transform=\(hosting?.transform ?? .identity) miniContainerInWindow=\(containerFrame) miniContainerHasContent=\(container?.contentView != nil) collapsedContent=\(collapsedVC?.contentView != nil) expandedContent=\(expandedVC?.contentView != nil) window=\(window?.bounds.size ?? .zero) hostingSafe=\(hosting?.safeAreaInsets ?? .zero) expandedSafe=\(expandedVC?.viewIfLoaded?.safeAreaInsets ?? .zero) expandedInWindow=\(expandedVC?.viewIfLoaded.map { $0.convert($0.bounds, to: window) } ?? .null) grabberTopPadding=\(expandedVC?.windowProperties.grabberTopPadding ?? -1) sheetGrabberTopSpacing=\(expandedVC?.sheetPresentationController?._grabberTopSpacing ?? -1) presentedViewInWindow=\(expandedVC?.sheetPresentationController?.presentedView.map { $0.convert($0.bounds, to: window) } ?? .null) containerSafe=\(expandedVC?.sheetPresentationController?.containerView?.safeAreaInsets ?? .zero) windowSafe=\(window?.safeAreaInsets ?? .zero)")
    }

    func logGlassState(_ stage: String) {
        guard let collapsed = collapsedVC else { return }
        let container = collapsed.miniPlayerContainer
        var chain: [String] = []
        var view = container.superview
        while let current = view, !(current is UIWindow) {
            if current._background() != nil {
                chain.append("\(type(of: current)) alpha=\(current.alpha) hidden=\(current.isHidden)")
            }
            view = current.superview
        }
        let companion = expandedVC?.fn_1ce1bf778()
        TouchLog.log("mcui glass \(stage) phase=\(nowPlayingController.viewModel.lifecycle.transitionPhase) installed=\(isMiniPlayerInstalled) hides=\(container.hidesBackground) containerBackground=\(container._background() != nil) stashed=\(container.stashedBackground != nil) containerAlpha=\(container.alpha) containerHidden=\(container.isHidden) ancestorsWithBackground=\(chain) companionInView=\(companion?.superview != nil) companionBackground=\(companion?._background() != nil) companionAlpha=\(companion?.alpha ?? -1) expandedPresented=\(expandedVC?.presentingViewController != nil)")
    }
#endif

    // 0x1ce1bc3c4
    func fn_1ce1bc3c4(reversed: Bool, ctx: UIViewControllerContextTransitioning) {
        if reversed {                                                 // 0x1ce1bc41c
            if let d = delegate {                                     // 0x1ce1bc42c..0x1ce1bc438
                d.willTransition(from: .fullScreen, to: .mini, animated: true)   // 0x1ce1bc450..0x1ce1bc478
            }
            let lifecycle = nowPlayingController.viewModel.lifecycle  // 0x1ce1bc48c..0x1ce1bc4ac
            if lifecycle.transitionPhase == .collapsing {             // 0x1ce1bc4b8
                lifecycle.fn_1ce18f6c8(.collapsing)                   // 0x1ce1bc4cc
            } else {
                lifecycle.transitionPhase = .collapsing               // 0x1ce1bc588
            }
            if isMiniPlayerInstalled {                                // 0x1ce1bc594..0x1ce1bc59c
                let p = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                    .transitionSpringParametersHighSpeed(false)       // 0x1ce1bc5a0..0x1ce1bc5d8
                let a = Animation.spring(response: p._response * 0.8, dampingFraction: p._dampingRatio, blendDuration: 0)   // 0x1ce1bc5dc..0x1ce1bc61c
                withAnimation(a) {                                    // 0x1ce1bc644
                    nowPlayingController.viewModel.presentation.playerStyle = .mini   // 0x1ce1bc668
                }
            }
        } else {                                                      // 0x1ce1bc4dc
            if !ctx.isInteractive { fn_1ce1b9f0c() }              // 0x1ce1bc4e0..0x1ce1bc4ec
        }
    }

    // 0x1ce1b9694
    func collapseToMiniBar(animated: Bool) {
        backdropView!.fn_1ce18b42c()                                    // 0x1ce1b9744
        fn_1ce1b57ec(collapsedVC!)                                  // 0x1ce1b9764
        fn_1cdeec340(true)                                        // 0x1ce1b9788
        let presentation = nowPlayingController.viewModel.presentation  // 0x1ce1b9790
        presentation.playerStyle = .mini                                // 0x1ce1b97d8
        if let d = delegate {                                           // 0x1ce1b97e8
            d.didTransition(from: .fullScreen, to: .mini, animated: animated)   // 0x1ce1b9814..0x1ce1b983c
        }
        let lifecycle = nowPlayingController.viewModel.lifecycle        // 0x1ce1b9848
        if lifecycle.transitionPhase == .collapsed {                    // 0x1ce1b9874
            lifecycle.fn_1ce18f6c8(.collapsed)                      // 0x1ce1b9884
        } else {
            lifecycle.transitionPhase = .collapsed                      // 0x1ce1b98b4
        }
        Task(priority: nil) { @MainActor [self] in                      // 0x1ce1b9928
            await fn_1ce1b8190()                               // 0x1ce217d10, 0x1ce217d08
        }
    }

    // 0x1ce1b61b0
    func fn_1ce1b61b0() {
        guard let change = deferredMiniPlayerChange else { return }   // 0x1ce1b61c0
        deferredMiniPlayerChange = nil                                // 0x1ce1b61d0
        switch change.kind {
        case .uninstallation:                                         // 0x1ce1b61d8
            fn_1cdee0d48(animated: change.animated)            // 0x1ce1b61e0
        case .installation:
            install_1cdee1050(animated: change.animated)              // 0x1ce1b61e4
        }
    }

    // 0x1ce217d10
    func fn_1ce1b8190() async {
        fn_1ce1b61b0()                                            // 0x1ce1b8190
    }
}
#endif
