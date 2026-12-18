import UIKit
import os

@MainActor
final class MusicNPNowPlayingControlsAnimationData: @MainActor CustomStringConvertible {
    enum Kind {
        case regular
        case collapsed
    }

    final class Context {}

    let kind: Kind
    let snapshotContainerView: UIView
    let topViews: [UIView]
    let topContainerViewPositionAnimator: UIViewPropertyAnimator
    let firstPhaseOpacityAnimator: UIViewPropertyAnimator
    let secondPhaseOpacityAnimator: UIViewPropertyAnimator
    let artworkAnimator: UIViewPropertyAnimator
    let layoutAnimator: UIViewPropertyAnimator
    var secondPhaseStarted = false
    var isReversed = false
    var context = Context()
    var completionBlocks: [() -> Void] = []
    var totalComplete = 0

    init(kind: Kind, snapshotContainerView: UIView, topViews: [UIView], topContainerViewPositionAnimator: UIViewPropertyAnimator, firstPhaseOpacityAnimator: UIViewPropertyAnimator, secondPhaseOpacityAnimator: UIViewPropertyAnimator, artworkAnimator: UIViewPropertyAnimator, layoutAnimator: UIViewPropertyAnimator) {
        self.kind = kind
        self.snapshotContainerView = snapshotContainerView
        self.topViews = topViews
        self.topContainerViewPositionAnimator = topContainerViewPositionAnimator
        self.firstPhaseOpacityAnimator = firstPhaseOpacityAnimator
        self.secondPhaseOpacityAnimator = secondPhaseOpacityAnimator
        self.artworkAnimator = artworkAnimator
        self.layoutAnimator = layoutAnimator
    }

    // 0x10077f740
    var description: String {
        let name = kind == .regular ? "regular" : "collapsed"
        return "<NPQVC.AnimationData \(ObjectIdentifier(self)) kind=\(name)>"
    }

    // 0x10077f848
    func addCounters() {
        let log = MusicNPControlsModeAnimation.log
        topContainerViewPositionAnimator.addCompletion { [weak self] _ in
            guard let self else { return }
            log.log("\(self.description, privacy: .public) position completion")
            self.counterDidComplete()
        }
        firstPhaseOpacityAnimator.addCompletion { [weak self] _ in
            guard let self else { return }
            log.log("\(self.description, privacy: .public) first phase completion")
            self.counterDidComplete()
        }
        secondPhaseOpacityAnimator.addCompletion { [weak self] _ in
            guard let self else { return }
            log.log("\(self.description, privacy: .public) second phase completion")
            self.counterDidComplete()
        }
        artworkAnimator.addCompletion { [weak self] _ in
            guard let self else { return }
            log.log("\(self.description, privacy: .public) artwork completion")
            self.counterDidComplete()
        }
        layoutAnimator.addCompletion { [weak self] _ in
            guard let self else { return }
            log.log("\(self.description, privacy: .public) layout completion")
            self.counterDidComplete()
        }
    }

    // 0x10077fb14
    func counterDidComplete() {
        totalComplete += 1
        guard totalComplete == 5 else { return }
        let blocks = completionBlocks
        completionBlocks = []
        for block in blocks {
            block()
        }
    }

    // 0x100780964
    func counterDidComplete(context: Context) {
        guard self.context === context else { return }
        counterDidComplete()
    }

    // 0x10077bb44
    func reverse(controls: MusicNPMusicNowPlayingControlsViewController, artworkAnimations: @escaping () -> Void, completion: @escaping () -> Void) {
        let log = MusicNPControlsModeAnimation.log
        log.log("Reversing \(self.description, privacy: .public), tCVPA=\(self.topContainerViewPositionAnimator.state.rawValue, privacy: .public) fPOA=\(self.firstPhaseOpacityAnimator.state.rawValue) sPOA=\(self.secondPhaseOpacityAnimator.state.rawValue, privacy: .public) aA=\(self.artworkAnimator.state.rawValue, privacy: .public)")
        let context = Context()
        self.context = context
        let isReversed = self.isReversed
        if isReversed {
            log.log("reverse path 1 - isReversed")
            if secondPhaseOpacityAnimator.state == .active {
                log.log("reverse path 1 - reversing second phase")
                secondPhaseOpacityAnimator.stopAnimation(false)
                secondPhaseOpacityAnimator.finishAnimation(at: .current)
                secondPhaseOpacityAnimator.addAnimations {
                    let views: [UIView?] = [controls.titlesStackView, controls.attributionView, controls.reactionButton, controls.favoriteSystemButton, controls.contextSystemButton]
                    for view in views { view?.alpha = 1 }
                }
                secondPhaseOpacityAnimator.startAnimation()
            } else {
                firstPhaseOpacityAnimator.addCompletion { _ in
                    guard self.context === context else { return }
                    log.log("reverse path 1 - completion")
                    self.snapshotContainerView.alpha = 0
                    let views: [UIView?] = [controls.titlesStackView, controls.attributionView, controls.reactionButton, controls.favoriteSystemButton, controls.contextSystemButton]
                    for view in views { view?.alpha = 0 }
                    if self.secondPhaseOpacityAnimator.state == .stopped {
                        self.secondPhaseOpacityAnimator.finishAnimation(at: .current)
                    }
                    self.secondPhaseOpacityAnimator.addAnimations {
                        let views: [UIView?] = [controls.titlesStackView, controls.attributionView, controls.reactionButton, controls.favoriteSystemButton, controls.contextSystemButton]
                        for view in views { view?.alpha = 1 }
                    }
                    self.secondPhaseOpacityAnimator.startAnimation()
                }
                if firstPhaseOpacityAnimator.state == .active {
                    secondPhaseOpacityAnimator.stopAnimation(false)
                } else {
                    snapshotContainerView.alpha = 1
                }
                firstPhaseOpacityAnimator.addAnimations {
                    self.snapshotContainerView.alpha = 0
                }
                firstPhaseOpacityAnimator.startAnimation()
            }
        } else if secondPhaseStarted {
            log.log("reverse path 2 - secondPhaseStarted")
            if secondPhaseOpacityAnimator.state == .active {
                log.log("reverse path 2 - secondPhaseStarted - active")
                secondPhaseOpacityAnimator.stopAnimation(false)
                secondPhaseOpacityAnimator.finishAnimation(at: .current)
            } else if secondPhaseOpacityAnimator.state == .stopped {
                log.log("reverse path 2 - secondPhaseStarted - stopped")
                secondPhaseOpacityAnimator.finishAnimation(at: .current)
            }
            secondPhaseOpacityAnimator.addAnimations {
                let views: [UIView?] = [controls.titlesStackView, controls.attributionView, controls.reactionButton, controls.favoriteSystemButton, controls.contextSystemButton]
                for view in views { view?.alpha = isReversed ? 1 : 0 }
            }
            secondPhaseOpacityAnimator.addCompletion { _ in
                guard self.context === context else { return }
                log.log("reverse path 2 - secondPhaseStarted - completion isReversed=\(isReversed, privacy: .public)")
                if self.firstPhaseOpacityAnimator.state == .active {
                    log.log("reverse path 2 - secondPhaseStarted - completion stopping first phase")
                    self.firstPhaseOpacityAnimator.stopAnimation(false)
                    self.firstPhaseOpacityAnimator.finishAnimation(at: .current)
                }
                self.snapshotContainerView.alpha = isReversed ? 1 : 0
                self.firstPhaseOpacityAnimator.addAnimations {
                    self.snapshotContainerView.alpha = isReversed ? 0 : 1
                }
                self.firstPhaseOpacityAnimator.startAnimation()
            }
            secondPhaseOpacityAnimator.startAnimation()
        } else {
            log.log("reverse path 3")
            firstPhaseOpacityAnimator.addCompletion { _ in
                self.counterDidComplete(context: context)
            }
            if firstPhaseOpacityAnimator.state == .active {
                firstPhaseOpacityAnimator.isReversed = !firstPhaseOpacityAnimator.isReversed
            } else {
                snapshotContainerView.alpha = 0
                firstPhaseOpacityAnimator.addAnimations {
                    self.snapshotContainerView.alpha = isReversed ? 0 : 1
                }
                firstPhaseOpacityAnimator.startAnimation()
            }
        }
        topContainerViewPositionAnimator.isReversed = !topContainerViewPositionAnimator.isReversed
        artworkAnimator.addAnimations(artworkAnimations)
        if artworkAnimator.state == .inactive {
            artworkAnimator.startAnimation()
        }
        controls.updateTopViewsTransform()
        layoutAnimator.stopAnimation(false)
        layoutAnimator.finishAnimation(at: .current)
        layoutAnimator.addAnimations {
            controls.view.setNeedsLayout()
            controls.view.layoutIfNeeded()
        }
        layoutAnimator.startAnimation()
        self.isReversed.toggle()
        secondPhaseStarted = true
        completionBlocks.append {
            guard self.context === context else { return }
            log.log("reverse \(self.description) completion")
            completion()
        }
    }
}

@MainActor
enum MusicNPControlsModeAnimation {
    static let log = Logger(subsystem: "com.apple.Music", category: "NowPlaying")

    enum TopView {
        case topContainer
        case artwork
    }
}

extension MusicNPMusicNowPlayingControlsViewController {
    var modeAnimationData: MusicNPNowPlayingControlsAnimationData? {
        animationData as? MusicNPNowPlayingControlsAnimationData
    }

    // 0x1001b4ef8
    func setModeAnimationData(_ data: MusicNPNowPlayingControlsAnimationData?) {
        animationData = data
        guard needsTopViewsUpdate, let contentView, contentView.superview != nil else { return }
        moveTopViews(into: contentView, [.topContainer, .artwork])
        needsTopViewsUpdate = false
        updateTopViewsTransform()
    }

    // 0x1001b4fe0
    func setMode(_ newMode: UInt8, animated: Bool) {
        if mode == newMode { return }
        if animated && UIAccessibility.isReduceMotionEnabled {
            UIView.transition(with: view, duration: 0.3, options: .transitionCrossDissolve, animations: { [self] in
                UIView.performWithoutAnimation { setMode(newMode, animated: false) }
            }, completion: nil)
            return
        }
        let animates = animated && view.window?.windowScene?.activationState != .background
        let old = mode
        mode = newMode
        modeDidSet(old)
        let oldOffset = artworkTopOffset
        artworkTopOffset = 0
        if oldOffset != 0 {
            updateTopViewsTransform()
        }
        var views: [UIView] = [timeControl]
        if let volumeSlider { views.append(volumeSlider) }
        views.append(playingItemAudioTraitButton)
        if let leftButton { views.append(leftButton) }
        if let playPauseStopButton { views.append(playPauseStopButton) }
        if let rightButton { views.append(rightButton) }
        if let smartTransitionIndicatorView { views.append(smartTransitionIndicatorView) }
        if let singIndicatorView { views.append(singIndicatorView) }
        var fadedSplitViews = false
        enum Step {
            case fromSplit
            case fromCollapsed
            case fromRegular
            case collapse
            case regular
            case animateOnlyIfFaded
            case animate
            case reset
            case resetKeepingHidden
        }
        var step: Step
        if old == 3 {
            moveTopViews(into: view, [.topContainer, .artwork])
            if animated {
                let animator = UIViewPropertyAnimator(duration: 0.18, controlPoint1: CGPoint(x: 0.42, y: 0), controlPoint2: CGPoint(x: 0.58, y: 1.0), animations: nil)
                animator.addAnimations { for item in views { item.alpha = 1 } }
                animator.startAnimation()
            } else {
                for item in views { item.alpha = 1 }
            }
            fadedSplitViews = true
            step = .fromSplit
        } else if newMode == 3 {
            if animated {
                let animator = UIViewPropertyAnimator(duration: 0.18, controlPoint1: CGPoint(x: 0.42, y: 0), controlPoint2: CGPoint(x: 0.58, y: 1.0), animations: nil)
                animator.addAnimations { for item in views { item.alpha = 0 } }
                animator.startAnimation()
            } else {
                for item in views { item.alpha = 0 }
            }
            fadedSplitViews = true
            step = old < 2 ? .fromRegular : .fromCollapsed
        } else {
            step = old > 1 ? .fromCollapsed : .fromRegular
        }
        switch step {
        case .fromSplit:
            switch newMode {
            case 1:
                if areControlsHidden { setControlsHidden(true, animated: false, force: true) }
                step = .collapse
            case 0:
                if !shouldUseCollapsedModeInCompactExtended {
                    if areControlsHidden { setControlsHidden(false, animated: true) }
                    step = .animate
                } else {
                    step = .regular
                }
            case 2:
                step = .collapse
            case 3:
                step = .animateOnlyIfFaded
            default:
                step = .reset
            }
        case .fromCollapsed:
            if old == 2 {
                switch newMode {
                case 1:
                    moveTopViews(into: view, [.topContainer, .artwork])
                    setCollapsedMode(animated: false) {}
                    step = .animateOnlyIfFaded
                case 0:
                    step = .regular
                default:
                    step = .resetKeepingHidden
                }
            } else {
                switch newMode {
                case 1:
                    setCollapsedMode(animated: false) {}
                    step = .animateOnlyIfFaded
                case 0:
                    step = .animate
                case 2:
                    if let contentView { moveTopViews(into: contentView, [.topContainer, .artwork]) }
                    setCollapsedMode(animated: false) {}
                    step = .animateOnlyIfFaded
                case 3:
                    step = .animate
                default:
                    step = .animateOnlyIfFaded
                }
            }
        case .fromRegular:
            if old == 1 {
                switch newMode {
                case 2:
                    setCollapsedMode(animated: false) {}
                    step = .animateOnlyIfFaded
                case 0:
                    step = .regular
                default:
                    step = .resetKeepingHidden
                }
            } else if newMode == 1 {
                if areControlsHidden { setControlsHidden(true, animated: false, force: true) }
                step = .collapse
            } else if newMode == 2 || (newMode == 3 && shouldUseCollapsedModeInCompactExtended) {
                step = .collapse
            } else {
                step = .animate
            }
        default:
            break
        }
        switch step {
        case .collapse:
            setCollapsedMode(animated: animates) {}
            step = .animateOnlyIfFaded
        case .regular:
            setRegularMode(previousArtworkTopOffset: oldOffset, animated: animates) {}
            step = .animateOnlyIfFaded
        case .reset:
            setArtworkRegular()
            setTitlesRegular()
            setTraitsRegular()
            moveTopViews(into: view, [.topContainer, .artwork])
            setControlsHidden(false, animated: false)
            view.setNeedsLayout()
            view.layoutIfNeeded()
            step = .animate
        case .resetKeepingHidden:
            if newMode != 3 {
                setArtworkRegular()
                setTitlesRegular()
                setTraitsRegular()
                moveTopViews(into: view, [.topContainer, .artwork])
                setControlsHidden(false, animated: false)
                view.setNeedsLayout()
                view.layoutIfNeeded()
                step = .animate
            } else {
                let hidden = areControlsHidden
                setArtworkRegular()
                setTitlesRegular()
                setTraitsRegular()
                moveTopViews(into: view, [.topContainer, .artwork])
                setControlsHidden(false, animated: false)
                view.setNeedsLayout()
                view.layoutIfNeeded()
                if hidden { setControlsHidden(true, animated: false, force: true) }
                step = .animateOnlyIfFaded
                fadedSplitViews = false
            }
        default:
            break
        }
        let runsLayoutAnimation = step == .animate ? animates : (animates && fadedSplitViews)
        if runsLayoutAnimation {
            let spring = UISpringTimingParameters(mass: 1, stiffness: 450, damping: 45, initialVelocity: .zero)
            let animator = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
            animator.addAnimations { [weak self] in
                guard let self else { return }
                view.setNeedsLayout()
                view.layoutIfNeeded()
            }
            animator.startAnimation()
        } else {
            view.setNeedsLayout()
            view.layoutIfNeeded()
        }
    }

    // 0x1001baf88
    func modeDidSet(_ oldValue: UInt8) {
        if mode == oldValue { return }
        splaweArtworkView.state.variant = mode
        if mode == 3 {
            allowsMotion = !shouldUseCollapsedModeInCompactExtended
        } else {
            allowsMotion = mode & 0xfb == 0
        }
    }

    // 0x1001b6284
    func makeTopSnapshot() -> (container: UIView, originals: [UIView]) {
        var titlesFrame = titlesStackView.frame
        if let superview = titlesStackView.superview, superview != mainContainerView {
            titlesFrame = superview.convert(titlesFrame, to: mainContainerView)
        }
        let container = UIView(frame: CGRect(x: titlesFrame.minX, y: titlesFrame.minY, width: view.frame.width, height: titlesFrame.height))
        mainContainerView.addSubview(container)
        var originals: [UIView] = []
        let items: [UIView?] = [titlesStackView, attributionView, reactionButton, favoriteSystemButton, contextSystemButton]
        for case let item? in items {
            if currentLayoutType == .compactExtended && shouldUseCollapsedModeInCompactExtended {
                guard item === titlesStackView || item === attributionView else { continue }
            }
            guard let snapshot = item.snapshotView(afterScreenUpdates: false), let superview = item.superview else { continue }
            snapshot.frame = superview.convert(item.frame, to: container)
            container.addSubview(snapshot)
            originals.append(item)
        }
        return (container, originals)
    }

    // 0x1001b72a4
    func setTitlesCollapsed() {
        let insets = NSDirectionalEdgeInsets(top: specs[8], leading: specs[9], bottom: specs[10], trailing: specs[11])
        titlesStackView.titleAttributes.marquee.fadeInsets = insets
        titlesStackView.subtitleAttributes.marquee.fadeInsets = insets
        reactionButton?.isHidden = true
    }

    // 0x1001b66b0
    func setTitlesRegular() {
        let insets = NSDirectionalEdgeInsets(top: specs[4], leading: specs[5], bottom: specs[6], trailing: specs[7])
        titlesStackView.titleAttributes.marquee.fadeInsets = insets
        titlesStackView.subtitleAttributes.marquee.fadeInsets = insets
    }

    // 0x1001b7488
    func setArtworkCollapsed() {
        guard let artworkView else { return }
        let old = artworkView.mode.rawValue
        artworkView.mode = MusicNPNowPlayingContentViewMode(rawValue: 0x8000)
        if old == 0x8000 { return }
        artworkView.updateCornerConfiguration() // 0x10004716c
        refreshArtworkMode(artworkView)
    }

    // 0x1001b698c
    func setArtworkRegular() {
        let playing: UInt16 = nowPlaying?.isPlaying == true ? 1 : 0 // guess: state == 2 is PlaybackCoordinator.isPlaying
        let video = playingItemHasVideo()
        guard let artworkView else { return }
        let old = artworkView.mode.rawValue
        artworkView.mode = MusicNPNowPlayingContentViewMode(rawValue: (video ? 0x100 : 0) | playing | 0x4000)
        if old & 0xc000 == 0x4000 && (playing ^ old) & 1 == 0 && (old & 0x100 != 0) == video { return }
        artworkView.updateCornerConfiguration() // 0x10004716c
        refreshArtworkMode(artworkView)
    }

    // 0x1001baa34
    func playingItemHasVideo() -> Bool {
        guard let item = (controlsSetupSource as? MusicNPPlayingItemChangeSource)?.nowPlaying(controls: self)?.tracklist?.playingItem as? MusicNPControlsItem else { return false }
        return item.track.isMusicVideo
    }

    // 0x1001b698c
    func refreshArtworkMode(_ artworkView: MusicNPNowPlayingContentView) {
        let mode = artworkView.mode.rawValue
        let kind = mode >> 14
        if kind == 0 || (kind == 2 && mode == 0x8000) {
            if artworkView.traitCollection.userInterfaceIdiom != .pad || MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) == true {
                artworkView.squareMotionContainerView?.removeFromSuperview()
                artworkView.artworkView.isHidden = false
            }
        }
        artworkView.setNeedsLayout()
    }

    // 0x1001b6cc8
    func setTraitsRegular() {
        guard currentLayoutType != .compactExtended else { return }
        playingItemAudioTraitButton.isHidden = false
        timeControl.alpha = 1
        playingItemAudioTraitButton.alpha = 1
        singIndicatorView?.isHidden = false
    }

    // 0x1001cacb8
    func moveTopViews(into container: UIView, _ topViews: [MusicNPControlsModeAnimation.TopView]) {
        if parent?.isBeingDismissed == true { return }
        if titlesStackView.superview != container && topViews.contains(.topContainer) {
            let items: [UIView?] = [titlesStackView, attributionView, reactionButton, favoriteSystemButton, contextSystemButton]
            for case let item? in items {
                if let superview = item.superview {
                    item.musicNP_untransformedFrame = superview.convert(item.musicNP_untransformedFrame, to: container)
                }
                container.addSubview(item)
            }
        }
        guard let artworkView else { return }
        if let superview = artworkView.superview, superview == container { return }
        guard topViews.contains(.artwork) else { return }
        if let superview = artworkView.superview {
            artworkView.musicNP_untransformedFrame = superview.convert(artworkView.musicNP_untransformedFrame, to: container)
        }
        if container == view {
            if MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) != true {
                view.insertSubview(artworkView, belowSubview: mainContainerView)
                return
            }
            artworkContainer.addSubview(artworkView)
            return
        }
        container.addSubview(artworkView)
    }

    // 0x1001b75c0
    func topContainerPositionAnimations(container: UIView, offset: CGFloat, originals: [UIView]) -> () -> Void {
        { [weak self] in
            guard let self else { return }
            if !shouldUseCollapsedModeInCompactExtended {
                container.transform = CGAffineTransform(translationX: 0, y: offset)
            }
            for item in originals { item.transform = .identity }
        }
    }

    // 0x1001b76d8
    func enableTitleMarquee() {
        titlesStackView.titleAttributes.marquee.isEnabled = true
        titlesStackView.subtitleAttributes.marquee.isEnabled = true
    }

    func prepareTopSnapshot(_ container: UIView) {
        if traitCollection[MusicNPMotionBackgroundTrait.self] { // 0x1001cb244
            container.layer.compositingFilter = "plusL"
            container.layer.allowsGroupBlending = false
            container.layer.allowsGroupOpacity = false
        }
        mainContainerView.insertSubview(container, at: 0)
    }

    func applyPendingTopFrames(originals: [UIView]) -> CGFloat {
        frozenViews.formUnion(originals)
        let pending = controlsLayoutFrames(specs: specs)
        pendingLayoutFrames = pending
        let offset = pending.titlesStackViewFrame.minY - titlesStackView.frame.minY
        for item in originals {
            if item === titlesStackView {
                item.musicNP_untransformedFrame = pending.titlesStackViewFrame
                item.layoutIfNeeded()
            } else if item === attributionView {
                item.musicNP_untransformedFrame = pending.attributionViewFrame
            } else if item === reactionButton {
                item.musicNP_untransformedFrame = pending.reactionButtonFrame
            } else if item === favoriteSystemButton {
                item.musicNP_untransformedFrame = pending.favoriteSystemButtonFrame
            } else if item === contextSystemButton {
                item.musicNP_untransformedFrame = pending.contextSystemButtonFrame
            }
        }
        return offset
    }

    // 0x1001cb244
    func setCollapsedMode(animated: Bool, completion: @escaping () -> Void) {
        let log = MusicNPControlsModeAnimation.log
        guard animated else {
            setTitlesCollapsed()
            setArtworkCollapsed()
            view.setNeedsLayout()
            view.layoutIfNeeded()
            return
        }
        if let data = modeAnimationData {
            data.reverse(controls: self, artworkAnimations: { [weak self] in self?.setArtworkCollapsed() }, completion: { [weak self] in
                self?.setTitlesCollapsed()
                completion()
            })
            return
        }
        let (container, originals) = makeTopSnapshot()
        prepareTopSnapshot(container)
        setTitlesCollapsed()
        let offset = applyPendingTopFrames(originals: originals)
        if !shouldUseCollapsedModeInCompactExtended {
            titlesStackView.titleAttributes.marquee.isEnabled = false
            titlesStackView.subtitleAttributes.marquee.isEnabled = false
            for item in originals {
                item.transform = CGAffineTransform(translationX: 0, y: -offset)
            }
        }
        let positionSpring = UISpringTimingParameters(mass: 1, stiffness: 350, damping: 40, initialVelocity: .zero)
        let position = UIViewPropertyAnimator(duration: 0, timingParameters: positionSpring)
        position.addAnimations(topContainerPositionAnimations(container: container, offset: offset, originals: originals))
        position.addCompletion { [weak self] finalPosition in
            guard finalPosition == .end else { return }
            self?.enableTitleMarquee()
        }
        for item in originals { item.alpha = 0 }
        let secondPhase = UIViewPropertyAnimator(duration: 0.18, controlPoint1: CGPoint(x: 0.42, y: 0), controlPoint2: CGPoint(x: 0.58, y: 1.0), animations: nil)
        secondPhase.addAnimations { for item in originals { item.alpha = 1 } }
        let firstPhase = UIViewPropertyAnimator(duration: 0.18, controlPoint1: CGPoint(x: 0.42, y: 0), controlPoint2: CGPoint(x: 0.58, y: 1.0), animations: nil)
        firstPhase.addAnimations { container.alpha = 0 }
        let spring = UISpringTimingParameters(mass: 1, stiffness: 450, damping: 45, initialVelocity: .zero)
        let artwork = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        artwork.addAnimations { [weak self] in self?.setArtworkCollapsed() }
        let layout = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        layout.addAnimations { [weak self] in
            guard let self else { return }
            view.setNeedsLayout()
            view.layoutIfNeeded()
        }
        let data = MusicNPNowPlayingControlsAnimationData(kind: .collapsed, snapshotContainerView: container, topViews: originals, topContainerViewPositionAnimator: position, firstPhaseOpacityAnimator: firstPhase, secondPhaseOpacityAnimator: secondPhase, artworkAnimator: artwork, layoutAnimator: layout)
        data.addCounters()
        data.completionBlocks.append { [weak self] in
            guard let self else { return }
            log.log("Completion initial setCollapsedMode")
            frozenViews.subtract(originals)
            setModeAnimationData(nil)
            container.removeFromSuperview()
            enableTitleMarquee()
            completion()
        }
        setModeAnimationData(data)
        let context = data.context
        firstPhase.addCompletion { [weak data] _ in
            guard let data, data.context === context else { return }
            data.secondPhaseStarted = true
            data.secondPhaseOpacityAnimator.startAnimation()
        }
        position.startAnimation()
        firstPhase.startAnimation()
        artwork.startAnimation()
        layout.startAnimation()
    }

    // 0x1001cd204
    func setRegularMode(previousArtworkTopOffset: CGFloat, animated: Bool, completion: @escaping () -> Void) {
        let log = MusicNPControlsModeAnimation.log
        guard animated else {
            setArtworkRegular()
            setTitlesRegular()
            setTraitsRegular()
            moveTopViews(into: view, [.topContainer, .artwork])
            setControlsHidden(false, animated: false)
            view.setNeedsLayout()
            view.layoutIfNeeded()
            return
        }
        if let data = modeAnimationData {
            data.reverse(controls: self, artworkAnimations: { [weak self] in self?.setArtworkRegular() }, completion: { [weak self] in
                self?.setTitlesRegular()
                completion()
            })
            return
        }
        let (container, originals) = makeTopSnapshot()
        prepareTopSnapshot(container)
        moveTopViews(into: view, [.topContainer, .artwork])
        titlesStackView.titleAttributes.marquee.isEnabled = false
        titlesStackView.subtitleAttributes.marquee.isEnabled = false
        setTitlesRegular()
        container.isHidden = previousArtworkTopOffset != 0
        let offset = applyPendingTopFrames(originals: originals)
        if !shouldUseCollapsedModeInCompactExtended {
            let index = Int(min(currentLayoutType.rawValue, 3))
            let lower = -specs[15] - Self.DAT_1010f7c00[index]
            let upper = contentLayoutGuidePlaceholderView.frame.height
            let clamped = min(max(previousArtworkTopOffset, lower), upper)
            for item in originals {
                item.transform = CGAffineTransform(translationX: 0, y: -offset - clamped).concatenating(item.transform)
            }
        }
        let spring = UISpringTimingParameters(mass: 1, stiffness: 450, damping: 45, initialVelocity: .zero)
        let layout = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        layout.addAnimations { [weak self] in
            guard let self else { return }
            view.setNeedsLayout()
            view.layoutIfNeeded()
        }
        let artwork = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        artwork.addAnimations { [weak self] in self?.setArtworkRegular() }
        let position = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        position.addAnimations(topContainerPositionAnimations(container: container, offset: offset, originals: originals))
        for item in originals { item.alpha = 0 }
        let secondPhase = UIViewPropertyAnimator(duration: 0.18, controlPoint1: CGPoint(x: 0.42, y: 0), controlPoint2: CGPoint(x: 0.58, y: 1.0), animations: nil)
        secondPhase.addAnimations { for item in originals { item.alpha = 1 } }
        let firstPhase = UIViewPropertyAnimator(duration: 0.1, controlPoint1: CGPoint(x: 0.42, y: 0), controlPoint2: CGPoint(x: 0.58, y: 1.0), animations: nil)
        firstPhase.addAnimations { [weak self] in
            container.alpha = 0
            self?.setTraitsRegular()
        }
        setControlsHidden(false, animated: true)
        let data = MusicNPNowPlayingControlsAnimationData(kind: .regular, snapshotContainerView: container, topViews: originals, topContainerViewPositionAnimator: position, firstPhaseOpacityAnimator: firstPhase, secondPhaseOpacityAnimator: secondPhase, artworkAnimator: artwork, layoutAnimator: layout)
        data.addCounters()
        data.completionBlocks.append { [weak self] in
            guard let self else { return }
            log.log("Completion initial setRegularMode")
            frozenViews.subtract(originals)
            moveTopViews(into: view, [.topContainer, .artwork])
            container.removeFromSuperview()
            enableTitleMarquee()
            completion()
            setModeAnimationData(nil)
        }
        setModeAnimationData(data)
        let context = data.context
        firstPhase.addCompletion { [weak data] _ in
            guard let data, data.context === context else { return }
            data.secondPhaseStarted = true
            data.secondPhaseOpacityAnimator.startAnimation()
        }
        layout.startAnimation()
        artwork.startAnimation()
        position.startAnimation()
        firstPhase.startAnimation()
    }
}
