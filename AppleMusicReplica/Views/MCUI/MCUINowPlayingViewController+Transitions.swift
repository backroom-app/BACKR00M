#if MCUI_NEEDS_NPVM
import UIKit
import Combine

// 0x1ce24b1a0
final class GradientView<A: MCUI.NowPlayingController>: UIView {
    // 0x1cdeec79c
    override class var layerClass: AnyClass { CAGradientLayer.self }

    // 0x1cdeec7d4
    var fn_1cdeec7d4: CAGradientLayer { layer as! CAGradientLayer }
}

final class VideoOverlayView: UIView {
    var isEnabled = false                                                       // 0x1e790ea60
    var isUnderneathVideo = false                                               // 0x1e790ea78
    var isHighContrast = false                                                  // 0x1e790ea68
    var isFullscreen = false                                                    // 0x1e790ea70

    // 0x1cdeeded0
    func fn_1cdeeded0(_ flag: Bool) {
        let duration: TimeInterval = flag ? 0.3 : 0                                 // 0x1cdeedf7c
        let target: CGFloat = (isEnabled && isUnderneathVideo && !isHighContrast && isFullscreen) ? 0.385 : 0   // 0x1cdeedf24..0x1cdeedf74
        UIView.animate(withDuration: duration, delay: 0, options: UIView.AnimationOptions(rawValue: 4), animations: { [weak self] in
            self?.alpha = target
        }, completion: nil)
    }
}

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
            let gradient = GradientView<Controller>()                                         // 0x1cdeead70
            gradient.alpha = 0                                                      // 0x1cdeead84
            (gradient.layer as! CAGradientLayer).locations = [NSNumber(value: 0.5), NSNumber(value: 1.0)]  // 0x1cdeeae20
            gradientView = gradient                                             // 0x1cdeead7c
            super.init(frame: .zero)                                                // 0x1cdeeae3c
            addSubview(highContrastBackground)                                   // 0x1cdeeae84
            addSubview(videoOverlayView)                                         // 0x1cdeeae98
            addSubview(debugOverlay)                                             // 0x1cdeeaea8
            addSubview(gradientView)                                             // 0x1cdeeaeb8
            viewModel.backdrop.$image                                            // 0x1cdeeaf08
                .receive(on: DispatchQueue.main, options: nil)                   // 0x1cdeeb004
                .sink { [weak self] image in self?.fn_1cdeebfac(image) }         // 0x1cdeeb0e8
                .store(in: &subscriptions)                                       // 0x1cdeeb134
            Publishers.CombineLatest(viewModel.presentation.playerStyleSubject, viewModel.artwork.displayedTreatmentSubject)  // 0x1cdeeb21c
                .receive(on: DispatchQueue.main, options: nil)                   // 0x1cdeeb2c0
                .sink { [weak self] value in self?.fn_1ce18b114(value.0, value.1) }  // 0x1cdeeb3c4
                .store(in: &subscriptions)                                       // 0x1cdeeb408
            viewModel.debug.$showRedBackdrop                                     // 0x1cdeeb460
                .receive(on: DispatchQueue.main, options: nil)                   // 0x1cdeeb500
                .sink { [weak self] flag in self?.fn_1cdeedbec(flag) }           // 0x1cdeeb5e0
                .store(in: &subscriptions)                                       // 0x1cdeeb62c
            viewModel.backdrop.$isPaused                                         // 0x1cdeeb668
                .receive(on: DispatchQueue.main, options: nil)                   // 0x1cdeeb6d0
                .sink { [weak self] flag in self?.fn_1cded25d4(flag) }           // 0x1cdeeb788
                .store(in: &subscriptions)                                       // 0x1cdeeb7cc
            let legibilityPipeline = viewModel.backdrop.$isLegibilityOverlayShown  // 0x1cdeeb808
                .receive(on: DispatchQueue.main, options: nil)                   // 0x1cdeeb868
                .scan((false as Bool?, nil as Bool?)) { BackdropView.fn_1cded27f8($0, $1) }  // 0x1cdeeb900
                .compactMap { BackdropView.fn_1cded2820($0) }                    // 0x1cdeeb988
            legibilityPipeline
                .sink { [weak self] value in BackdropView.fn_1cded282c(value, self) }  // 0x1cdeeb9c8
                .store(in: &subscriptions)                                       // 0x1cdeebae8
            // 0x1cdeebb84
            _ = registerForTraitChanges([UITraitAccessibilityContrast.self]) { (view: BackdropView, _: UITraitCollection) in
                view.fn_1ce18ac94()
                view.fn_1cdeedb34(view.traitCollection.accessibilityContrast)
            }
            // 0x1cdeebbc8
            fn_1cdeedb34(traitCollection.accessibilityContrast)
        }

        var subscriptions: Set<AnyCancellable>                                     // 0x1ce24b0b4
        var materialBackgroundView: MCUI.BackdropHostView?                              // 0x1ce24b0b4
        var videoOverlayView: VideoOverlayView                                     // 0x1ce24b0b4
        var debugOverlay: UIView                                                   // 0x1ce24b0b4
        var highContrastBackground: UIView                                         // 0x1ce24b0b4
        var gradientView: GradientView<Controller>                                           // 0x1ce24b0b4
        weak var viewModel: MCUI.NPVM.NowPlayingViewModel?                         // 0x1ce24b0b4

        // 0x1ce18d6c8
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented", file: "MediaCoreUI/NowPlayingBackdropView.swift", line: 223)
        }

        // 0x1cdee8db0
        override func layoutSubviews() {
            super.layoutSubviews()                                               // 0x1cdee8e14
            materialBackgroundView?.frame = bounds                               // 0x1cdee8e18..0x1cdee8e3c
            videoOverlayView.frame = bounds                                      // 0x1cdee8e44..0x1cdee8e5c
            highContrastBackground.frame = bounds                                // 0x1cdee8e60..0x1cdee8e78
            debugOverlay.frame = bounds                                          // 0x1cdee8e7c..0x1cdee8e94
            gradientView.frame = bounds                                          // 0x1cdee8e98..0x1cdee8eb0
#if DEBUG
            TouchLog.log("mcui backdrop layout bounds=\(bounds) host=\(materialBackgroundView?.frame ?? .null) inWindow=\(window != nil) superview=\(superview.map { String(describing: type(of: $0)) } ?? "nil") index=\(superview?.subviews.firstIndex(of: self) ?? -1) top=\(superview?.subviews.last.map { String(describing: type(of: $0)) } ?? "nil") hostHidden=\(materialBackgroundView?.isHidden ?? true) hostAlpha=\(materialBackgroundView?.alpha ?? -1)")
#endif
        }

        // 0x1ce18ac94
        func fn_1ce18ac94() {
            guard materialBackgroundView == nil else { return }                       // 0x1ce18acc0
#if DEBUG
            TouchLog.log("mcui backdrop host check contrast=\(traitCollection.accessibilityContrast.rawValue) inWindow=\(window != nil) image=\(viewModel?.backdrop.image != nil)")
#endif
            guard traitCollection.accessibilityContrast == .normal else { return }   // 0x1ce18ace4
            let image = viewModel!.backdrop.image                                     // 0x1ce18acf4
            let host = MCUI.BackdropHostView(image: image, allowsDisplayCompositing: false)   // 0x1ce18ad70
            let paused = viewModel!.backdrop.isPaused                                 // 0x1ce18adc4
            host.isPaused = paused                                                    // 0x1ce18adec
            if let contentView = host.contentView {                                   // 0x1ce18adfc
                contentView.isPaused = paused                                         // 0x1ce18ae08
                contentView.enableSetNeedsDisplay = host.isPaused                     // 0x1ce18ae18
            }
            materialBackgroundView = host                                             // 0x1ce18ae20
            host.backgroundColor = UIColor.black                                      // 0x1ce18ae6c
            let windowProperties = viewModel!.windowProperties                        // 0x1ce18ae88
            let layout = windowProperties.deviceMetrics!.layout!                      // 0x1ce18af14
            if layout == .compact || layout == .compactLandscape {                    // 0x1ce18af30
                let presentation = viewModel!.presentation                            // 0x1ce18af4c
                if presentation.playerStyle == .mini {                                // 0x1ce18afc4
                    host.alpha = 0                                                    // 0x1ce18afd4
                }
            }
            insertSubview(host, at: 0)                                                // 0x1ce18afe8
#if DEBUG
            TouchLog.log("mcui backdrop host created size=\(bounds.size) image=\(image != nil) alpha=\(host.alpha) subviews=\(subviews.map { String(describing: type(of: $0)) }) top=\(superview?.subviews.last.map { String(describing: type(of: $0)) } ?? "nil")")
#endif
        }

        // 0x1ce18b114
        func fn_1ce18b114(_ style: MCUI.NPVM.PlayerStyle, _ value: any MCUI.NPVM.NowPlayingArtworkTreatment) {
            let isTreatment = value is MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment   // 0x1cdfcca24
            videoOverlayView.isUnderneathVideo = isTreatment                                  // 0x1ce18b1f8
            videoOverlayView.fn_1cdeeded0(true)                                               // 0x1ce18b204
            let flag = style == .fullScreen                                                   // 0x1ce18b214
            videoOverlayView.isFullscreen = flag                                              // 0x1ce18b210
            videoOverlayView.fn_1cdeeded0(false)                                              // 0x1ce18b234
            var overrides = highContrastBackground.traitOverrides                             // 0x1ce18b2b4
            if isTreatment && flag {                                                          // 0x1ce18b260
                overrides.userInterfaceStyle = .dark                                          // 0x1ce18b290
            } else {
                overrides.remove(UITraitUserInterfaceStyle.self)                              // 0x1ce18b2d0
            }
            highContrastBackground.traitOverrides = overrides                                 // 0x1ce18b2dc
        }

        // 0x1cded25d4
        func fn_1cded25d4(_ flag: Bool) {
            guard let host = materialBackgroundView else { return }                           // 0x1cded2630
            host.isPaused = flag                                                              // 0x1cded2640
            guard let contentView = host.contentView else { return }                          // 0x1cded2650
            contentView.isPaused = flag                                                       // 0x1cded2660
            contentView.enableSetNeedsDisplay = host.isPaused                                 // 0x1cded2664
        }

        // 0x1cded27f8
        static func fn_1cded27f8(_ acc: (Bool?, Bool?), _ value: Bool) -> (Bool?, Bool?) {
            return (acc.1, value)                                                             // 0x1cded2800
        }

        // 0x1cded2820
        static func fn_1cded2820(_ value: (Bool?, Bool?)) -> (Bool?, Bool?)? {
            return value                                                                      // 0x1cded2820
        }

        // 0x1cded282c
        static func fn_1cded282c(_ value: (Bool?, Bool?), _ backdrop: BackdropView?) {
            guard value.0 == nil || value.0! != (value.1 == true) else { return }   // 0x1cded2864
            let duration: TimeInterval = value.0 == nil ? 0 : 0.2                   // 0x1cded289c
            let alphaA: CGFloat = value.1 == true ? 0.5 : 0.4                       // 0x1cded287c
            let alphaB: CGFloat = value.1 == true ? 0.1 : 0                         // 0x1cded288c
            UIView.animate(withDuration: duration, animations: { [weak backdrop] in
                backdrop?.fn_1cdeed2bc(alphaB, alphaA)                              // 0x1cdeebe60
            })
        }

        // 0x1cdeed2bc
        func fn_1cdeed2bc(_ alphaB: CGFloat, _ alphaA: CGFloat) {
            let layer = gradientView.layer as! CAGradientLayer                      // 0x1cdeec7d4
            // 0x1cdeed340
            layer.colors = [UIColor.black.withAlphaComponent(alphaB).cgColor, UIColor.black.withAlphaComponent(alphaA).cgColor]
        }

        // 0x1cdeebfac
        func fn_1cdeebfac(_ image: UIImage?) {
#if DEBUG
            TouchLog.log("mcui backdrop image arrived image=\(image != nil) size=\(image?.size ?? .zero) host=\(materialBackgroundView != nil)")
#endif
            guard let host = materialBackgroundView else { return }              // 0x1cdeec008
            host.image = image                                                   // 0x1cdeec01c
            host.updateImage()                                                   // 0x1cdeec028
        }

        // 0x1cdeedbec
        func fn_1cdeedbec(_ flag: Bool) {
            debugOverlay.isHidden = !flag                                        // 0x1cdeedc50
        }

        // 0x1ce18b034
        func fn_1ce18b034(_ width: CGFloat, _ height: CGFloat, _ c: Bool) {
            guard !c, let host = materialBackgroundView else { return }
            host.frame = CGRect(origin: host.frame.origin, size: CGSize(width: width, height: height))
            guard let contentView = host.contentView else { return }
            contentView.enableSetNeedsDisplay = false
            host.setNeedsLayout()
            host.layoutIfNeeded()
            contentView.draw()
        }

        // 0x1ce18b308
        func fn_1ce18b308() {
            if let hostView = materialBackgroundView {
                hostView.alpha = 1
                if let contentView = hostView.contentView {
                    contentView.isPaused = hostView.isPaused
                    contentView.enableSetNeedsDisplay = hostView.isPaused
                }
            }
            gradientView.alpha = 1
            highContrastBackground.alpha = 1
            videoOverlayView.isEnabled = true
            videoOverlayView.fn_1cdeeded0(false)
            fn_1cdeedb34(traitCollection.accessibilityContrast)
        }

        // 0x1ce18b42c
        func fn_1ce18b42c() {
            materialBackgroundView?.alpha = 0
            gradientView.alpha = 0
            highContrastBackground.alpha = 0
            fn_1ce18b484()
        }

        // 0x1ce18b484
        func fn_1ce18b484() {
            videoOverlayView.isEnabled = false
            videoOverlayView.fn_1cdeeded0(false)
            fn_1cdeedb34(traitCollection.accessibilityContrast)
        }

        // 0x1cdeedb34
        func fn_1cdeedb34(_ contrast: UIAccessibilityContrast) {
            gradientView.isHidden = contrast == .high
            materialBackgroundView?.isHidden = contrast == .high
            videoOverlayView.isHighContrast = contrast == .high
            videoOverlayView.fn_1cdeeded0(false)
            highContrastBackground.isHidden = contrast != .high
        }
    }

}

#endif

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
import UIKit
import os
import SwiftUI
#if MCUI_APPLE_INTERNAL
import SwiftUIPrivate
#endif

extension MCUI.NowPlayingViewController {
    func fn_1ce1b57ec(_ incoming: MCUI.ContentViewController) {
        let collapsed = uiHostingController!                                     // 0x1ce1b5814
        if collapsed.parent != nil {                                     // 0x1ce1b5824
            collapsed.willMove(toParent: nil)                            // 0x1ce1b5844
            collapsed.removeFromParent()                                 // 0x1ce1b5858
        }
        if let b = expandedVC {                                          // 0x1ce1b585c
            let src: MCUI.ContentViewController? = (incoming == b) ? collapsedVC : b   // 0x1ce1b5878, 0x1ce1b58a4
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

    // 0x1ce1c1e00
    func fn_1ce1c1e00(_ presented: UIViewController) -> AnimationController {
        let animator = fn_1ce1ba788()                                    // 0x1ce1c1e20
        if let tabController = fn_1cdeeddac() {                          // 0x1ce1c1e28
            if isMiniPlayerInstalled {                                   // 0x1ce1c1e34
                fn_1ce1bac2c(animator, tabController)                    // 0x1ce1c1e44
                return animator
            }
        }
        if let content = presented as? MCUI.ContentViewController {      // 0x1cdeee0bc, 0x1ce1c1e60
            fn_1ce1b57ec(content)                                        // 0x1ce1c1e6c
            fn_1ce1bad04()                                               // 0x1ce1c1e70
            backdropView!.frame = content.view.bounds                    // 0x1e790e8a0, 0x1ce1c1e90..0x1ce1c1ed0
        }
        return animator
    }

    // 0x1ce1c1efc
    func fn_1ce1c1efc() -> AnimationController {
        let animator = fn_1ce1ba788()                                    // 0x1ce1c1f64
        animator.isReversed = true                                       // 0x1ce1c1f78
        if let tabController = fn_1cdeeddac(), isMiniPlayerInstalled {   // 0x1ce1c1f7c, 0x1ce1c1f88
            fn_1ce1bac2c(animator, tabController)                        // 0x1ce1c1f9c
            animator.addNoninteractiveCompletion { [weak self] _ in      // 0x1ce1c1fc0, 0x1ce1c205c
                self?.fn_1ce1ba970()                                     // 0x1ce1c2c5c
            }
            return animator
        }
        UIView.performWithoutAnimation {                                 // 0x1ce1c2150
            self.fn_1ce1bad04()                                          // 0x1ce1c2c38
        }
        let frame = hostingViewController!.view.frame                    // 0x1e790ea88, 0x1ce1c21bc
        let height = hostingViewController!.view.frame.height            // 0x1ce1c2204, 0x1ce1c222c
        animator.sourceFrame = CGRect(x: frame.origin.x, y: frame.origin.y + height, width: frame.size.width, height: frame.size.height)   // 0x1ce1c2230, 0x1ce1c2244
        return animator
    }

    // 0x1ce1ba788
    func fn_1ce1ba788() -> AnimationController {
        AnimationController(nowPlayingVC: self)                          // 0x1ce1bca54, 0x1ce1ba7f4
    }

    // 0x1cdeeddac
    func fn_1cdeeddac() -> UITabBarController? {
        hostingViewController as? UITabBarController                     // 0x1e790ea88, 0x1cdeedde8
    }

    // 0x1ce1bac2c
    func fn_1ce1bac2c(_ animator: AnimationController, _ tabController: UITabBarController) {
        let view = tabController.view!                                   // 0x1ce1bac54
        let frame = collapsedVC!.miniPlayerContainer.frame               // 0x1ce1bac84
        animator.sourceFrame = view.convert(frame, from: collapsedVC!.miniPlayerContainer)   // 0x1ce1baca0, 0x1ce1bacf4
    }

    // 0x1ce1ba970
    func fn_1ce1ba970() {
        guard let collapsed = collapsedVC else { return }                // 0x1ce1ba9b4
        collapsed.miniPlayerContainer.hidesBackground = false            // 0x1ce1ba9ec..0x1ce1baa7c
#if DEBUG && MCUI_LIVE
        logGlassState("end")
        logHostingPlacement("close end")
#endif
    }

    // 0x1ce1bad04
    func fn_1ce1bad04() {
#if MCUI_APPLE_INTERNAL
        let hostingView = _UIHostingView(rootView: MCUI.MiniPlayerSnapshotView<Controller>(controller: nowPlayingController, routeObserver: routeObserver, __presentation: LazyState(wrappedValue: MCUI.NPVM.Presentation())))   // 0x1ce177a14, 0x1ce1765d0, 0x1ce175194, 0x1ce1bae20
        let collapsed = collapsedVC!                                     // 0x1ce1bae2c
        collapsed.contentView = hostingView                              // 0x1ce1bae44, 0x1ce1bae78
        miniPlayerSnapshotView = hostingView                             // 0x1e790eaa0, 0x1ce1bae8c
#endif
    }

    // 0x1ce1c1d00
    func fn_1ce1c1d00(_ coordinator: (any UIViewControllerTransitionCoordinator)?) {
        guard let coordinator, !coordinator.isAnimated else { return }   // 0x1ce1c1d4c, 0x1ce1c1d58
        if let to = coordinator.viewController(forKey: .to) as? MCUI.ContentViewController {   // 0x1ce1c1d70, 0x1ce1c1d94
            fn_1ce1b57ec(to)                                             // 0x1ce1c1d9c
        }
        nowPlayingController.viewModel.presentation.playerStyle = .fullScreen   // 0x1ce1c1db0..0x1ce1c1de4
    }

    // 0x1ce1b74d0
    func fn_1ce1b74d0(_ presentationController: UIPresentationController) {
        guard let sheet = presentationController as? UISheetPresentationController else { return }   // 0x1ce1b7548
        guard let coordinator = sheet.presentedViewController.transitionCoordinator else { return }   // 0x1ce1b7550, 0x1ce1b7560
        let lifecycle = nowPlayingController.viewModel.lifecycle                 // 0x1ce1b759c, 0x1ce1b75a4
        if lifecycle.transitionPhase == .dismissingInteractively {               // 0x1ce1b75b4
            lifecycle.fn_1ce18f6c8(.dismissingInteractively)                     // 0x1ce1b75c4
        } else {
            lifecycle.transitionPhase = .dismissingInteractively                 // 0x1ce1b7664
        }
        coordinator.notifyWhenInteractionChanges { [self] context in             // 0x1ce1b7704
            fn_1ce1b782c(context)                                                // 0x1ce1c2924
        }
        coordinator.animate(alongsideTransition: { _ in                          // 0x1cdecfed8
        }, completion: { [nowPlayingController, self] context in                 // 0x1ce1b77f0
            fn_1ce1b7cf4(context, nowPlayingController)                          // 0x1ce1c2944
        })
    }

    // 0x1ce1b782c
    func fn_1ce1b782c(_ context: any UIViewControllerTransitionCoordinatorContext) {
        if context.isInteractive { return }                                      // 0x1ce1b7890
        let cancelled = context.isCancelled                                      // 0x1ce1b789c
        let lifecycle = nowPlayingController.viewModel.lifecycle                 // 0x1ce1b78c4, 0x1ce1b78cc
        if cancelled {
            if lifecycle.transitionPhase == .expandingAfterCancelledDismissal {  // 0x1ce1b78e0
                lifecycle.fn_1ce18f6c8(.expandingAfterCancelledDismissal)        // 0x1ce1b78f0
            } else {
                lifecycle.transitionPhase = .expandingAfterCancelledDismissal    // 0x1ce1b79ac
            }
            UIView.performWithoutAnimation {                                     // 0x1ce1b7a90
                self.fn_1ce1b9f0c()                                              // 0x1ce1c2a00
            }
            dismissalCancellationAnimator?.stopAnimation(true)                   // 0x1e790e7b0, 0x1ce1b7adc
            let animator = UIViewPropertyAnimator()                              // 0x1ce1b7aec
            animator.addAnimations {                                             // 0x1ce1b7b80
                self.fn_1ce1ba13c(true)                                          // 0x1ce1c2a24
            }
            animator.startAnimation()                                            // 0x1ce1b7b90
            dismissalCancellationAnimator = animator                             // 0x1ce1b7b9c
        } else {
            if lifecycle.transitionPhase == .collapsing {                        // 0x1ce1b78fc
                lifecycle.fn_1ce18f6c8(.collapsing)                              // 0x1ce1b790c
            } else {
                lifecycle.transitionPhase = .collapsing                          // 0x1ce1b7c3c
            }
            if isMiniPlayerInstalled {                                           // 0x1ce1b7c4c
                let expanded = expandedVC!                                       // 0x1ce1b7c5c
                let style = collapsedVC!.miniPlayerContainer.traitCollection.userInterfaceStyle   // 0x1ce1b7c6c..0x1ce1b7ca4
                expanded.fn_1ce1b6a6c(style, 1)                                  // 0x1ce1b7cc0
            }
        }
    }

    // 0x1ce1b7cf4
    func fn_1ce1b7cf4(_ context: any UIViewControllerTransitionCoordinatorContext, _ controller: Controller) {
        if context.isCancelled {                                                 // 0x1ce1b7dac
            let lifecycle = controller.viewModel.lifecycle                       // 0x1ce1b7dc8, 0x1ce1b7dd0
            if lifecycle.transitionPhase == .expanded {                          // 0x1ce1b7de8
                lifecycle.fn_1ce18f6c8(.expanded)                                // 0x1ce1b7df8
            } else {
                lifecycle.transitionPhase = .expanded                            // 0x1ce1b7e90
            }
            let expanded = expandedVC!                                           // 0x1ce1b7ea4
            expanded.fn_1ce1bf778().removeFromSuperview()                        // 0x1ce1b7eb4, 0x1ce1b7ebc
            if let sheet = expanded.sheetPresentationController { sheet._setNonLargeBackground(nil) }   // 0x1ce1b7ee0
            if let sheet = expanded.sheetPresentationController { sheet._setLargeBackground(nil) }      // 0x1ce1b7f04
            fn_1ce1b9b08()                                                       // 0x1ce1b7f14
            Task { @MainActor [self] in                                          // 0x1ce1b809c, 0x1ce1b80f8
                self.fn_1ce1b61b0()                                              // 0x1ce1b81c0
            }
        }
        dismissalCancellationAnimator = nil                                      // 0x1ce1b80cc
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
