import UIKit

@MainActor
protocol MusicNPBackgroundSource: AnyObject {
    var showsMotionBackground: Bool { get }
    var lyricsOptionNineEnabled: Bool { get }
    func setLyricsCompositingFilterPlusL(_ on: Bool)
    func setLyricsBackgroundPaused(_ paused: Bool)
    func refreshBackgroundView()
    var sceneIsForegroundActive: Bool { get }
    var controlsMotionBackgroundGate: Bool { get }
    var motionArtworkIsSupported: Bool { get }
    var splaweArtworkHasContent: Bool { get }
    var thermalPressureIsBelowTwenty: Bool { get }
    var vocalsAreTrulyActive: Bool { get }
    var syncedLyricsWantsFullScreen: Bool { get }
    var lyricsFullScreenBlocked: Bool { get }
    var lyricsFullScreenTimerFlag: Bool { get }
    func lyricsFullScreenTimerFired()
}

@MainActor
enum MusicNPBackgroundHooks {
    static weak var source: MusicNPBackgroundSource?
}

struct MusicNPMotionBackgroundTrait: UITraitDefinition {
    static let defaultValue = false
}

struct MusicNPLayoutTypeTrait: UITraitDefinition {
    static let defaultValue: UInt8 = 0
}

enum MusicNPBackgroundLayout {
    // 0x10069e5e4
    static func classify(width: Double, height: Double) -> UInt8 {
        if width < 852.0 || 600.0 < height || width / height < 2.0 {
            if 1.25 <= width / height {
                return height < 669.0 ? 1 : 3
            }
            if width <= height && width > 600.0 {
                return height < 1000.0 ? 0 : 2
            }
            return 0
        }
        return 1
    }
}

extension MusicNPNowPlayingViewController {
    // 0x10069e5e4
    func updateBackground(height: Double, animated: Bool) {
        let source = MusicNPBackgroundHooks.source
        let contrast = traitCollection.accessibilityContrast
        let motion = source?.showsMotionBackground ?? false
        if case .lyrics = mode, !(source?.lyricsOptionNineEnabled ?? false) {
            source?.setLyricsCompositingFilterPlusL(!motion)
        }
        lyricsBackgroundView?.isPaused = motion
        let screenTraits = view.window?.screen.traitCollection ?? UITraitCollection.current
        let screenStyle = screenTraits.userInterfaceStyle
        overrideUserInterfaceStyle = contrast == .normal ? .unspecified : .dark
        animatedBackgroundView.overrideUserInterfaceStyle = screenStyle
        source?.refreshBackgroundView()
        let style: UIUserInterfaceStyle = contrast == .normal ? traitCollection.userInterfaceStyle : .dark
        let resolved = UIColor.systemBackground.resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
        view.backgroundColor = resolved
        let width = Double(view.bounds.width)
        let previous = layoutType
        let newType = MusicNPBackgroundLayout.classify(width: width, height: height)
        layoutType = MusicNPLayoutType(rawValue: newType) ?? previous
        applyLayoutTypeChange(from: previous)
        let animator = UIViewPropertyAnimator(
            duration: 0.3,
            controlPoint1: CGPoint(x: 0.42, y: 0),
            controlPoint2: CGPoint(x: 0.58, y: 1.0),
            animations: nil)
        let background = animatedBackgroundView
        if !animated {
            background.alpha = motion ? 0 : 1
        } else {
            animator.addAnimations { background.alpha = motion ? 0 : 1 }
        }
        for child in children {
            if !animated {
                child.traitOverrides[MusicNPMotionBackgroundTrait.self] = !motion
            } else {
                animator.addAnimations {
                    child.traitOverrides[MusicNPMotionBackgroundTrait.self] = !motion
                }
            }
            child.traitOverrides[MusicNPLayoutTypeTrait.self] = layoutType.rawValue
            child.traitOverrides.horizontalSizeClass = .compact
        }
        if let state = morphingMotionArtworkContainer?.state {
            let shrink: Double = layoutType.rawValue == 1 ? 0.95 : 0.73
            if state.shrinkFactor != shrink { state.shrinkFactor = shrink }
        }
        if !animated {
            traitOverrides[MusicNPMotionBackgroundTrait.self] = !motion
        } else {
            animator.addAnimations { [self] in
                traitOverrides[MusicNPMotionBackgroundTrait.self] = !motion
            }
            animator.startAnimation()
        }
        view.setNeedsLayout()
    }

    var lyricsBackgroundView: MusicNPLyricsBackgroundView? { // guess
        (animatedBackgroundView as UIView) as? MusicNPLyricsBackgroundView // guess
    }

    // 0x1006aff30
    func updateBackgroundArtwork() {
        let image = controlsViewController?.artworkView?.artworkView.currentImage
        TouchLog.log("np background image \(image.map { "\($0.size)" } ?? "nil") view \(lyricsBackgroundView == nil ? "nil" : "ok") renderer \(lyricsBackgroundView?.renderer == nil ? "nil" : "ok")")
        lyricsBackgroundView?.setImage(
            image,
            animated: true,
            duration: shouldShowSmartTransition ? 3.0 : 0,
            skipsDuration: !shouldShowSmartTransition)
    }

    // 0x10069f494
    func updateBackdropPause(animated: Bool) {
        if view.window?.windowScene?.activationState == .background {
            Self.logger.log("Pausing backdrop animation: scene is not foreground")
            lyricsBackgroundView?.isPaused = true
            return
        }
        guard let source = MusicNPBackgroundHooks.source else { return }
        var showingMotionArt = false
        if !source.controlsMotionBackgroundGate {
            if source.motionArtworkIsSupported, let state = morphingMotionArtworkContainer?.state,
               state.showsPlainMotion == false {
                showingMotionArt = true
            }
        } else if source.splaweArtworkHasContent {
            showingMotionArt = true
        }
        if showingMotionArt && !animated {
            lyricsBackgroundView?.isPaused = true
            Self.logger.log("Pausing backdrop animation: showing motion art")
            return
        }
        let paused = !source.thermalPressureIsBelowTwenty && source.vocalsAreTrulyActive
        lyricsBackgroundView?.isPaused = paused
        if !paused {
            Self.logger.log("Resuming backdrop animation")
        } else {
            Self.logger.log("Pausing backdrop animation: vocals are active or thermal pressure is high")
        }
    }

    // 0x10069dcec
    func startLyricsFullScreenTimer(interval: TimeInterval) {
        guard let source = MusicNPBackgroundHooks.source else { return }
        if layoutType.rawValue == 3 { return }
        if case .lyrics = mode, source.syncedLyricsWantsFullScreen { return }
        if lyricsFullScreenTimer != nil { return }
        guard let controls = controlsViewController else { return }
        if controls.isPresentingRoutePicker { return }
        if controls.isPresentingSharePlayTogetherSessionManagement { return }
        guard case .lyrics = mode else { return }
        if source.lyricsFullScreenBlocked { return }
        if !source.lyricsFullScreenTimerFlag && !shouldIgnoreFullscreenTimer {
            nonisolated(unsafe) weak let weakSource = source
            lyricsFullScreenTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { _ in
                MainActor.assumeIsolated { weakSource?.lyricsFullScreenTimerFired() }
            }
        }
    }
}
