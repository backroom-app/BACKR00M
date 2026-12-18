import UIKit
import os

struct MusicNPNowPlayingViewControllerQueueModeData {
    var viewController: UIViewController
    var containerView: UIView
    var contentView: UIView
    var bottomBackdropView: MusicNPBackdropView
    var topBackdropHeightConstraint: NSLayoutConstraint
    var containerConstraints: [NSLayoutConstraint]
    var viewConstraints: [NSLayoutConstraint]
}

@MainActor
protocol MusicNPPresentQueueSource: AnyObject {
    func makeQueueViewController(for controller: MusicNPNowPlayingViewController, bottomContentInset: CGFloat) -> UIViewController
    func prepareForQueue(controller: MusicNPNowPlayingViewController)
    func motionBackgroundIsBlocked(controller: MusicNPNowPlayingViewController) -> Bool
    func refreshSquareMotion(controller: MusicNPNowPlayingViewController, layout: UInt32)
    func applyMode(controller: MusicNPNowPlayingViewController, previous: MusicNPNowPlayingViewController.Mode)
    func controlsContentViewDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func controlsPanelButtonsDidChange(controls: MusicNPMusicNowPlayingControlsViewController, includesLyrics: Bool)
    func controlsDidRemovePanelContent(controls: MusicNPMusicNowPlayingControlsViewController)
    func restoreArtworkAfterPanel(controller: MusicNPNowPlayingViewController)
    func lyricsBackgroundView(controller: MusicNPNowPlayingViewController) -> UIView?
    func updateMotionBackdropForPanel(controller: MusicNPNowPlayingViewController)
}

@MainActor
enum MusicNPPresentQueueHooks {
    static weak var source: MusicNPPresentQueueSource?
    static let opacityDelayTable: [TimeInterval] = [0, 0]
    static let panelPreferenceKey = MusicNPLyricsPanelHooks.panelKey
    static let log = Logger(subsystem: "com.apple.Music", category: "NowPlaying")
}

@MainActor
final class MusicNPNowPlayingViewControllerAnimationDescriptor {
    let animator: UIViewPropertyAnimator
    let setup: () -> Void
    let animation: () -> Void
    let delay: TimeInterval
    let reversedDelay: TimeInterval
    var isComplete = false

    init(animator: UIViewPropertyAnimator, setup: @escaping () -> Void, animation: @escaping () -> Void, delay: TimeInterval, reversedDelay: TimeInterval) {
        self.animator = animator
        self.setup = setup
        self.animation = animation
        self.delay = delay
        self.reversedDelay = reversedDelay
    }

    // 0x10077e398
    func start(completion: @escaping () -> Void) {
        isComplete = false
        animator.addCompletion { [self] _ in
            isComplete = true
            completion()
        }
        setup()
        animator.addAnimations(animation)
        animator.startAnimation(afterDelay: delay)
    }

    // 0x10077e4e0
    func startReversed(completion: @escaping () -> Void) {
        isComplete = false
        animator.addCompletion { [self] _ in
            isComplete = true
            completion()
        }
        animation()
        animator.addAnimations(setup)
        animator.startAnimation(afterDelay: reversedDelay)
    }
}

@MainActor
final class MusicNPNowPlayingViewControllerAnimationData: @MainActor CustomStringConvertible {
    var totalComplete = 0
    var completionBlocks: [() -> Void] = []
    let positionAnimationDescriptor: MusicNPNowPlayingViewControllerAnimationDescriptor
    let opacityAnimationDescriptor: MusicNPNowPlayingViewControllerAnimationDescriptor
    var isReversed = false
    var mode: MusicNPNowPlayingViewController.Mode?

    // 0x100780ca0
    init(positionAnimationDescriptor: MusicNPNowPlayingViewControllerAnimationDescriptor, opacityAnimationDescriptor: MusicNPNowPlayingViewControllerAnimationDescriptor) {
        self.positionAnimationDescriptor = positionAnimationDescriptor
        self.opacityAnimationDescriptor = opacityAnimationDescriptor
        positionAnimationDescriptor.start { [weak self] in self?.descriptorDidComplete() }
        opacityAnimationDescriptor.start { [weak self] in self?.descriptorDidComplete() }
    }

    func descriptorDidComplete() {
        totalComplete += 1
        if totalComplete == 2 {
            runCompletionBlocks()
        }
    }

    func runCompletionBlocks() {
        let blocks = completionBlocks
        completionBlocks = []
        for block in blocks {
            block()
        }
    }

    // 0x10077eab4
    func advance() {
        isReversed.toggle()
        let first = step(positionAnimationDescriptor, idle: "Position: starting", reversed: "Position: reversing")
        let second = step(opacityAnimationDescriptor, idle: "Opacity: starting", reversed: "Opacity: reversing")
        MusicNPPresentQueueHooks.log.log("\(self.description, privacy: .public) \(first, privacy: .public) \(second, privacy: .public)")
    }

    private func step(_ descriptor: MusicNPNowPlayingViewControllerAnimationDescriptor, idle: String, reversed: String) -> String {
        guard descriptor.animator.state == .inactive else {
            descriptor.animator.isReversed = !descriptor.animator.isReversed
            return reversed
        }
        guard descriptor.isComplete else {
            return "inactive but not complete"
        }
        totalComplete -= 1
        if totalComplete == 2 {
            runCompletionBlocks()
        }
        if isReversed {
            descriptor.startReversed { [weak self] in self?.descriptorDidComplete() }
            return idle + " reversed"
        }
        descriptor.start { [weak self] in self?.descriptorDidComplete() }
        return idle
    }

    // 0x10077e670
    var description: String {
        let name: String
        switch mode {
        case .none: name = "nil"
        case .queue?: name = "queue"
        case .lyrics?: name = "lyrics"
        case .regular?: name = "regular"
        }
        return "<NPQVC.AnimationData \(ObjectIdentifier(self)) mode=\(name)>"
    }
}

extension MusicNPNowPlayingViewController {
    // 0x1006aafc8
    func savedPanelPreference() -> UInt8 {
        guard let value = FileDefaults.shared.object(forKey: MusicNPPresentQueueHooks.panelPreferenceKey) as? Int else { return 0 }
        if value == 2 { return 2 }
        return value == 1 ? 1 : 0
    }

    // 0x10069fd10
    func animationDataDidChange() {
        guard let animationData else {
            MusicNPPresentQueueHooks.log.log("Setting animationData to nil")
            return
        }
        animationData.completionBlocks.append { [weak self, weak animationData] in
            guard let self, let animationData, self.animationData === animationData else { return }
            self.animationData = nil
        }
        MusicNPPresentQueueHooks.log.log("Setting new animationData \(animationData.description, privacy: .public)")
    }

    // 0x1006ab080
    func presentQueue(size: CGSize, animated: Bool, persistsPreference: Bool) {
        if case .queue = mode { return }
        let source = MusicNPPresentQueueHooks.source
        if animated && UIAccessibility.isReduceMotionEnabled {
            guard let controls = controlsViewController else { return }
            UIView.transition(with: controls.view, duration: 0.3, options: .transitionCrossDissolve, animations: { [self] in
                presentQueue(size: view.bounds.size, animated: false, persistsPreference: persistsPreference)
            }, completion: nil)
            return
        }
        let preference = savedPanelPreference()
        let layout = UInt32(truncatingIfNeeded: 0x4020302 >> (UInt32(layoutType.rawValue & 3) << 3))
        if let animationData, case .queue(let reversing)? = animationData.mode {
            MusicNPPresentQueueHooks.log.log("presentQueue reversing \(animationData.description, privacy: .public)")
            let previous = mode
            mode = .queue(reversing)
            source?.applyMode(controller: self, previous: previous)
            guard let controls = controlsViewController else { return }
            controls.setMode(UInt8(truncatingIfNeeded: layout), animated: animated)
            animationData.completionBlocks.append { [weak self] in self?.installReversedQueue() }
            animationData.advance()
            if persistsPreference {
                FileDefaults.shared.set(Int(preference), forKey: MusicNPPresentQueueHooks.panelPreferenceKey)
            }
            return
        }
        MusicNPPresentQueueHooks.log.log("presentQueue not reversing \(String(describing: self.animationData), privacy: .public)")
        guard let controls = controlsViewController else { return }
        let width = Double(size.width)
        let height = Double(size.height)
        var insets = NSDirectionalEdgeInsets.zero
        if !((852.0 <= width && height <= 600.0 && 2.0 <= width / height) || width / height < 1.25 || height < 669.0) {
            insets = NSDirectionalEdgeInsets(top: 0.0, leading: 8.0, bottom: 0.0, trailing: 42.0)
        }
        controls.backdropView.isHidden = false
        source?.prepareForQueue(controller: self)
        let containerView = MusicNPCustomMarginView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.clipsToBounds = true
        containerView.layer.allowsGroupOpacity = false
        containerView.preservesSuperviewLayoutMargins = true
        guard let queueViewController = source?.makeQueueViewController(for: self, bottomContentInset: 64.0) else { return }
        let queueView: UIView = queueViewController.view
        queueView.preservesSuperviewLayoutMargins = true
        queueView.translatesAutoresizingMaskIntoConstraints = false
        controls.addChild(queueViewController)
        queueViewController.didMove(toParent: controls)
        controls.view.insertSubview(containerView, aboveSubview: controls.backdropView)
        containerView.addSubview(queueView)
        if layoutType != .compactExtended {
            source?.refreshSquareMotion(controller: self, layout: layout)
        }
        controls.setMode(UInt8(truncatingIfNeeded: layout), animated: animated)
        let contentView = MusicNPPassthroughView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentView.layer.allowsGroupBlending = false
        containerView.addSubview(contentView)
        let bottomBackdropView = MusicNPBackdropView()
        bottomBackdropView.gradientMaskType = .bottom
        bottomBackdropView.translatesAutoresizingMaskIntoConstraints = false
        bottomBackdropView.isEnabled = !(source?.motionBackgroundIsBlocked(controller: self) ?? false)
        containerView.addSubview(bottomBackdropView)
        let topBackdropView = MusicNPBackdropView()
        topBackdropView.gradientMaskType = .top
        topBackdropView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(topBackdropView)
        let topBackdropHeightConstraint = topBackdropView.heightAnchor.constraint(equalToConstant: 0)
        let frameView: UIView = controls.view
        let containerConstraints = [
            containerView.topAnchor.constraint(equalTo: controls.contentLayoutGuide.topAnchor), // 0x1006ab080 guess
            containerView.leadingAnchor.constraint(equalTo: frameView.leadingAnchor, constant: -insets.leading),
            containerView.trailingAnchor.constraint(equalTo: frameView.trailingAnchor, constant: insets.trailing),
            containerView.bottomAnchor.constraint(equalTo: controls.contentLayoutGuide.bottomAnchor), // 0x1006ab080 guess
        ]
        let insetsAreZero = insets == .zero
        let viewConstraints = [
            queueView.topAnchor.constraint(equalTo: containerView.topAnchor),
            queueView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: insetsAreZero ? 0 : insets.leading),
            queueView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: insetsAreZero ? 0 : -insets.trailing),
            queueView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
        ]
        let data = MusicNPNowPlayingViewControllerQueueModeData(
            viewController: queueViewController,
            containerView: containerView,
            contentView: contentView,
            bottomBackdropView: bottomBackdropView,
            topBackdropHeightConstraint: topBackdropHeightConstraint,
            containerConstraints: containerConstraints,
            viewConstraints: viewConstraints)
        let previous = mode
        mode = .queue(data)
        source?.applyMode(controller: self, previous: previous)
        if case .queue(let target) = layoutModeTarget { applyQueueLayoutConstants(target) } // 0x1006b19a8
        let backdropConstraints = [
            bottomBackdropView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            bottomBackdropView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            bottomBackdropView.heightAnchor.constraint(equalToConstant: 0),
            bottomBackdropView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            topBackdropView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            topBackdropView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            topBackdropView.topAnchor.constraint(equalTo: containerView.topAnchor),
            topBackdropHeightConstraint,
            contentView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: containerView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
        ]
        NSLayoutConstraint.activate(containerConstraints)
        NSLayoutConstraint.activate(viewConstraints)
        NSLayoutConstraint.activate(backdropConstraints)
        view.setNeedsLayout()
        if !animated {
            controls.contentView = contentView
            controls.updateTopViewsIfNeeded() // 0x1001b4204
            source?.controlsContentViewDidChange(controls: controls)
            view.layoutIfNeeded()
        } else {
            let animationData = queueAnimationData(for: queueView, from: previous)
            animationData.mode = .queue(data)
            animationData.completionBlocks.append { [weak self, weak animationData] in
                guard let animationData else { return }
                self?.presentQueueCompletion(animationData, containerView: containerView, contentView: contentView)
            }
            self.animationData = animationData
            animationDataDidChange()
        }
        if controls.queueButton?.isSelected != true {
            controls.queueButton?.isSelected = true
            controls.lyricsButton?.isSelected = false
            source?.controlsPanelButtonsDidChange(controls: controls, includesLyrics: true)
        }
        if persistsPreference {
            FileDefaults.shared.set(Int(preference), forKey: MusicNPPresentQueueHooks.panelPreferenceKey)
        }
    }

    // 0x1006b85bc
    func queueAnimationData(for view: UIView, from previous: MusicNPNowPlayingViewController.Mode) -> MusicNPNowPlayingViewControllerAnimationData {
        var toRegular = false
        if case .regular = previous { toRegular = true }
        let opacityAnimator = UIViewPropertyAnimator(
            duration: toRegular ? 0.3 : 0.18,
            controlPoint1: CGPoint(x: 0.42, y: 0),
            controlPoint2: CGPoint(x: 0.58, y: 1.0),
            animations: nil)
        let spring = UISpringTimingParameters(mass: 1.0, stiffness: 450, damping: 45, initialVelocity: .zero)
        let positionAnimator = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        let transform: CGAffineTransform
        if toRegular && layoutType != .regularExtended, let controls = controlsViewController {
            let height = controls.contentLayoutGuide.layoutFrame.height
            transform = CGAffineTransform(translationX: 0, y: height).scaledBy(x: 0.95, y: 0.95)
        } else {
            transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }
        let position = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: positionAnimator,
            setup: { view.transform = transform },
            animation: { view.transform = .identity },
            delay: toRegular ? 0 : 0.07,
            reversedDelay: 0)
        let opacity = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: opacityAnimator,
            setup: { view.alpha = 0 },
            animation: { view.alpha = 1.0 },
            delay: MusicNPPresentQueueHooks.opacityDelayTable[toRegular ? 0 : 1],
            reversedDelay: 0)
        return MusicNPNowPlayingViewControllerAnimationData(positionAnimationDescriptor: position, opacityAnimationDescriptor: opacity)
    }

    // 0x1006ba280
    func installReversedQueue() {
        guard case .queue(let data) = mode, let controls = controlsViewController else { return }
        controls.contentView = data.contentView
        controls.updateTopViewsIfNeeded() // 0x1001b4204
        MusicNPPresentQueueHooks.source?.controlsContentViewDidChange(controls: controls)
        data.containerView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate(data.containerConstraints)
    }

    // 0x1006ba3f8
    func presentQueueCompletion(_ animationData: MusicNPNowPlayingViewControllerAnimationData, containerView: UIView, contentView: UIView) {
        guard let current = self.animationData, current === animationData, case .queue = mode else {
            MusicNPPresentQueueHooks.log.log("presentQueue completion, removing from superview")
            containerView.removeFromSuperview()
            return
        }
        MusicNPPresentQueueHooks.log.log("presentQueue completion")
        guard let controls = controlsViewController else { return }
        controls.contentView = contentView
        controls.updateTopViewsIfNeeded() // 0x1001b4204
        MusicNPPresentQueueHooks.source?.controlsContentViewDidChange(controls: controls)
    }

    // 0x1006b6480
    func placeQueueContainerBelowControls(_ data: MusicNPNowPlayingViewControllerQueueModeData) {
        guard let controls = controlsViewController else { return }
        let frame = data.containerView.frame
        data.containerView.translatesAutoresizingMaskIntoConstraints = true
        data.containerView.frame = frame
        controls.view.insertSubview(data.containerView, aboveSubview: controls.backdropView)
        NSLayoutConstraint.deactivate(data.containerConstraints)
    }

    // 0x1006b74a0
    func dismissQueue(_ data: MusicNPNowPlayingViewControllerQueueModeData, animated: Bool) {
        let source = MusicNPPresentQueueHooks.source
        if animated && UIAccessibility.isReduceMotionEnabled {
            guard let controls = controlsViewController else { return }
            UIView.transition(with: controls.view, duration: 0.3, options: .transitionCrossDissolve, animations: { [self] in
                dismissQueue(data, animated: false)
            }, completion: nil)
            return
        }
        data.viewController.beginAppearanceTransition(false, animated: animated)
        if let animationData, case .queue? = animationData.mode {
            MusicNPPresentQueueHooks.log.log("dismissQueue reversing")
            animationData.completionBlocks.append { [weak self] in self?.dismissQueueCompletion(data) }
            animationData.advance()
            return
        }
        let queueView: UIView = data.viewController.view
        guard let animationData = dismissAnimationData(for: queueView, animated: animated) else {
            tearDownQueue(data, fromCompletion: false)
            return
        }
        MusicNPPresentQueueHooks.log.log("dismissQueue")
        if let controls = controlsViewController {
            controls.view.insertSubview(data.containerView, aboveSubview: controls.backdropView)
        }
        animationData.mode = .queue(data)
        animationData.completionBlocks.append { [weak self] in self?.dismissQueueCompletion(data) }
        self.animationData = animationData
        animationDataDidChange()
    }

    // 0x1006b8f0c
    func dismissAnimationData(for view: UIView, animated: Bool) -> MusicNPNowPlayingViewControllerAnimationData? {
        guard animated else {
            view.removeFromSuperview()
            if let controls = controlsViewController {
                MusicNPPresentQueueHooks.source?.controlsDidRemovePanelContent(controls: controls)
            }
            return nil
        }
        let opacityAnimator = UIViewPropertyAnimator(
            duration: 0.18,
            controlPoint1: CGPoint(x: 0.42, y: 0),
            controlPoint2: CGPoint(x: 0.58, y: 1.0),
            animations: nil)
        let positionAnimator: UIViewPropertyAnimator
        let transform: CGAffineTransform
        if case .regular = mode, layoutType != .regularExtended, let controls = controlsViewController {
            let spring = UISpringTimingParameters(mass: 1.0, stiffness: 450, damping: 45, initialVelocity: .zero)
            positionAnimator = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
            let height = controls.contentLayoutGuide.layoutFrame.height
            transform = CGAffineTransform(translationX: 0, y: height).scaledBy(x: 0.9, y: 0.9)
        } else {
            positionAnimator = UIViewPropertyAnimator(
                duration: 0.3,
                controlPoint1: CGPoint(x: 0.33, y: 0),
                controlPoint2: CGPoint(x: 0.2, y: 1.0),
                animations: nil)
            transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }
        let position = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: positionAnimator,
            setup: { view.transform = .identity },
            animation: { view.transform = transform },
            delay: 0,
            reversedDelay: 0)
        let opacity = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: opacityAnimator,
            setup: { view.alpha = 1.0 },
            animation: { view.alpha = 0 },
            delay: 0,
            reversedDelay: 0.1)
        let data = MusicNPNowPlayingViewControllerAnimationData(positionAnimationDescriptor: position, opacityAnimationDescriptor: opacity)
        data.completionBlocks.append { [weak self, weak view, weak data] in
            guard let self, let view else { return }
            var isContentViewGone = true
            switch mode {
            case .queue(let current):
                if current.viewController.view === view { isContentViewGone = false } else { view.removeFromSuperview() }
            case .lyrics(let current):
                if current.viewController.view === view { isContentViewGone = false } else { view.removeFromSuperview() }
            case .regular:
                view.removeFromSuperview()
            }
            if isContentViewGone, let controls = controlsViewController {
                MusicNPPresentQueueHooks.source?.controlsDidRemovePanelContent(controls: controls)
            }
            MusicNPPresentQueueHooks.log.log("dismiss \(data?.description ?? "nil", privacy: .public) completion isContentViewGone=\(isContentViewGone, privacy: .public)")
        }
        return data
    }

    func dismissQueueCompletion(_ data: MusicNPNowPlayingViewControllerQueueModeData) {
        if case .queue = mode { return }
        tearDownQueue(data, fromCompletion: true)
    }

    // 0x1006ba78c 0x1006b74a0
    func tearDownQueue(_ data: MusicNPNowPlayingViewControllerQueueModeData, fromCompletion: Bool) {
        let source = MusicNPPresentQueueHooks.source
        data.containerView.removeFromSuperview()
        data.viewController.removeFromParent()
        guard let controls = controlsViewController else { return }
        source?.controlsDidRemovePanelContent(controls: controls)
        if !fromCompletion {
            showMorphingMotionView(animated: true, true)
        } else if layoutType.rawValue != 1 {
            if !morphingMotionArtworkContainerIsVisible { showMorphingMotionView(animated: false, false) }
        }
        source?.restoreArtworkAfterPanel(controller: self)
        source?.lyricsBackgroundView(controller: self)?.isHidden = false
        data.viewController.endAppearanceTransition()
        view.layoutIfNeeded()
    }
}

extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001b4204
    func updateTopViewsIfNeeded() {
        guard let contentView else { return }
        guard mode == 2 || currentLayoutType.rawValue == 1 else { return }
        if animationData == nil {
            if mode == 3 && !shouldUseCollapsedModeInCompactExtended {
                moveTopViews(into: contentView, [.artwork])
            }
            moveTopViews(into: contentView, [.topContainer, .artwork])
            updateTopViewsTransform()
            return
        }
        needsTopViewsUpdate = true
    }
}
