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

        // 0x1ce18ac94
        func fn_1ce18ac94() {
            guard materialBackgroundView == nil else { return }                       // 0x1ce18acc0
            guard traitCollection.accessibilityContrast == .unspecified else { return }   // 0x1ce18ace4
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

extension MCUI.NowPlayingViewController {
    func fn_1ce1b57ec(_ incoming: MCUI.ContentViewController) {
        let collapsed = uiHostingController!                                     // 0x1ce1b5814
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
