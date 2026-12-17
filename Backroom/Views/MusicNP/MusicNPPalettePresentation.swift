import UIKit

@MainActor protocol MusicNPPalettePresentationSource: AnyObject {
    func applySheetFlags(_ sheet: UISheetPresentationController)
}

@MainActor final class MusicNPPalettePresentationDefaultSource: MusicNPPalettePresentationSource {
    static let shared = MusicNPPalettePresentationDefaultSource()

    func applySheetFlags(_ sheet: UISheetPresentationController) {
        for key in ["wantsFullScreen", "allowsInteractiveDismissWhenFullScreen", "shouldDismissWhenTappedOutside"] {
            let selector = NSSelectorFromString("_set" + key.prefix(1).uppercased() + key.dropFirst() + ":")
            if sheet.responds(to: selector) { sheet.setValue(true, forKey: key) }
        }
    }
}

@MainActor class MusicNPSheetAnimationController: NSObject, UIViewControllerAnimatedTransitioning {
    var isReversed = false
    var isInInitialLayout = true
    weak var sourceView: UIView?
    weak var transitionContext: (any UIViewControllerContextTransitioning)?
    var forwardView: UIView?
    var propertyAnimator: UIViewPropertyAnimator?
    var allNoninteractiveAnimations: [() -> Void] = []
    var allNoninteractiveCompletions: [(UIViewAnimatingPosition) -> Void] = []
    var defaultSourceFrameProvider: (() -> CGRect)?
    var attachmentPoint: CGPoint = .zero
    var sourceFrame: CGRect = .null
    var forwardViewFullFrame: CGRect = .null
    var interactiveFrame: CGRect = .null

    var isForward: Bool { !isReversed }

    static let springDampingRatio = 1.0
    static let springResponse = 0.3441442326
    static let defaultTransitionDuration = 0.4

    // 0x1850a6678
    static var transitionTimingCurve: UISpringTimingParameters {
        let stiffness = pow(2 * .pi / springResponse, 2)
        let damping = 4 * .pi * springDampingRatio / springResponse
        return UISpringTimingParameters(mass: 1, stiffness: stiffness, damping: damping, initialVelocity: .zero)
    }

    // 0x18559112c
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval {
        Self.defaultTransitionDuration
    }

    // 0x1855919d4
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        interruptibleAnimator(using: transitionContext).startAnimation()
    }

    func animationEnded(_ transitionCompleted: Bool) {}

    func addNoninteractiveAnimations(_ animations: @escaping () -> Void) {
        allNoninteractiveAnimations.append(animations)
    }

    func addNoninteractiveCompletion(_ completion: @escaping (UIViewAnimatingPosition) -> Void) {
        allNoninteractiveCompletions.append(completion)
    }

    // 0x185591130
    func interruptibleAnimator(using transitionContext: any UIViewControllerContextTransitioning) -> any UIViewImplicitlyAnimating {
        if let propertyAnimator { return propertyAnimator }
        let animator = UIViewPropertyAnimator(duration: transitionDuration(using: transitionContext), timingParameters: Self.transitionTimingCurve)
        propertyAnimator = animator
        self.transitionContext = transitionContext
        let toView = transitionContext.view(forKey: .to)
        let fromView = transitionContext.view(forKey: .from)
        forwardView = isForward ? toView : fromView
        guard let fromViewController = transitionContext.viewController(forKey: .from),
              let toViewController = transitionContext.viewController(forKey: .to) else { return animator }
        let finalFrame = transitionContext.finalFrame(for: toViewController)
        let initialFrame = transitionContext.initialFrame(for: fromViewController)
        forwardViewFullFrame = isForward ? finalFrame : initialFrame
        if let sourceView {
            if sourceFrame.isNull { sourceFrame = sourceView.bounds }
            let presented = isForward ? toViewController : fromViewController
            if let presentationController = presented.presentationController,
               let presentedView = presentationController.presentedView, presentedView.window != nil {
                let converted = sourceView.convert(sourceFrame, to: presentedView)
                let origin = presentationController.frameOfPresentedViewInContainerView.origin
                sourceFrame = converted.offsetBy(dx: origin.x, dy: origin.y)
            } else {
                sourceFrame = sourceView.convert(sourceFrame, to: transitionContext.containerView)
            }
        }
        if sourceFrame.isNull {
            sourceFrame = defaultSourceFrameProvider?() ?? forwardViewFullFrame
        }
        guard forwardView != nil else { return animator }
        if let toView {
            toView.frame = finalFrame
            transitionContext.containerView.addSubview(toView)
        }
        UIView.performWithoutAnimation {
            self.layoutTransitionViews()
            self.forwardView?.layoutIfNeeded()
        }
        isInInitialLayout = false
        if transitionContext.isInteractive {
            animator.addAnimations {
                let container = transitionContext.containerView
                container.backgroundColor = container.backgroundColor ?? .clear
                self.layoutTransitionViews()
            }
        } else {
            animator.addAnimations { [weak self] in
                guard let self else { return }
                self.layoutTransitionViews()
                self.runNoninteractiveAnimationsIfPossible()
                self.forwardView?.layoutIfNeeded()
            }
        }
        animator.addCompletion { _ in
            transitionContext.completeTransition(!transitionContext.transitionWasCancelled)
        }
        return animator
    }

    // 0x185591a14
    func layoutTransitionViews() {
        guard let transitionContext, let forwardView else { return }
        let interactiveIsNull = interactiveFrame.isNull
        var frame = interactiveIsNull ? forwardViewFullFrame : interactiveFrame
        let isInteractive = transitionContext.isInteractive
        let atSource = transitionContext.transitionWasCancelled ? true : isInInitialLayout
        let useSource = isForward ? (!isInteractive && atSource) : !(isInteractive || atSource)
        if useSource && interactiveIsNull { frame = sourceFrame }
        forwardView.frame = frame
    }

    // 0x185591b94
    func runNoninteractiveAnimationsIfPossible() {
        for animations in allNoninteractiveAnimations { animations() }
        guard let propertyAnimator else { return }
        for completion in allNoninteractiveCompletions { propertyAnimator.addCompletion(completion) }
    }
}

@MainActor final class MusicNPPresentationDonationItem {
    let identifier: String
    let view: UIView

    init(identifier: String, view: UIView) {
        self.identifier = identifier
        self.view = view
    }
}

@MainActor protocol MusicNPPalettePresentationTransitioning: AnyObject {
    func prepareForPalettePresentationTransition(donationItems: [MusicNPPresentationDonationItem], animationController: MusicNPPalettePresentationAnimationController) // guess
    func addPalettePresentationTransitionAnimations(animationController: MusicNPPalettePresentationAnimationController) // guess
}

@MainActor final class MusicNPPalettePresentationAnimationController: MusicNPSheetAnimationController {
    weak var interaction: MusicNPPalettePresentation?
    var completionBlocks: [(Bool) -> Void] = []
    var isPrepared = false
    let basicAnimator = UIViewPropertyAnimator(duration: 0.5, timingParameters: UICubicTimingParameters())
    let easingAnimator: UIViewPropertyAnimator? = {
        guard let parameters = MusicNPCubicSpring.timingParameters(mass: 3, stiffness: 500, damping: 1000) else { return nil }
        MusicNPCubicSpring.setSpringCubicTimingParameters(UICubicTimingParameters(controlPoint1: CGPoint(x: 0.1878, y: 0.0023), controlPoint2: CGPoint(x: 0.5399, y: 0.9629)), on: parameters)
        return MusicNPCubicSpring.animator(duration: 0, timingParameters: parameters)
    }()
    weak var bottomPlayerView: UIView?

    // 0x1005d2220
    init(interaction: MusicNPPalettePresentation?, bottomPlayerView: UIView?) {
        self.interaction = interaction
        self.bottomPlayerView = bottomPlayerView
        super.init()
    }

    // 0x1005d1a7c
    override func interruptibleAnimator(using transitionContext: any UIViewControllerContextTransitioning) -> any UIViewImplicitlyAnimating {
        if !isPrepared { prepare(transitionContext) }
        return super.interruptibleAnimator(using: transitionContext)
    }

    // 0x1005d066c
    func prepare(_ transitionContext: any UIViewControllerContextTransitioning) {
        guard let forward = transitionContext.view(forKey: isReversed ? .from : .to),
              let bottomPlayerView = MusicNPSession.shared.bottomPlayerViewController?.view else { return }
        var moved = false
        addNoninteractiveAnimations { [weak self, weak transitionContext] in
            guard let self, let transitionContext else { return }
            UIView.performWithoutAnimation {
                if !moved {
                    MusicNPSession.shared.freezeBottomPlayer()
                    forward.addSubview(bottomPlayerView)
                    var frame = bottomPlayerView.frame
                    let scale = forward.traitCollection.displayScale
                    let x = forward.bounds.midX - frame.width * 0.5
                    frame.origin.x = scale > 0 ? (x * scale).rounded() / scale : x.rounded()
                    bottomPlayerView.frame = frame
                    bottomPlayerView.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleBottomMargin]
                    moved = true
                }
                if !self.isPrepared {
                    self.prepareAnimations(transitionContext, forwardView: forward, bottomPlayerView: bottomPlayerView)
                }
            }
            for transitioner in [transitionContext.viewController(forKey: .from), transitionContext.viewController(forKey: .to)].compactMap({ $0 as? MusicNPPalettePresentationTransitioning }) {
                transitioner.addPalettePresentationTransitionAnimations(animationController: self)
            }
            self.basicAnimator.startAnimation()
            self.easingAnimator?.startAnimation()
        }
        addNoninteractiveCompletion { _ in
            forward.isUserInteractionEnabled = true
        }
        _ = super.interruptibleAnimator(using: transitionContext)
        if !transitionContext.isInteractive {
            prepareAnimations(transitionContext, forwardView: forward, bottomPlayerView: bottomPlayerView)
        }
    }

    // 0x1005d1c54
    func prepareAnimations(_ transitionContext: any UIViewControllerContextTransitioning, forwardView: UIView, bottomPlayerView: UIView) {
        guard !isPrepared else { return }
        for transitioner in [transitionContext.viewController(forKey: .from), transitionContext.viewController(forKey: .to)].compactMap({ $0 as? MusicNPPalettePresentationTransitioning }) {
            transitioner.prepareForPalettePresentationTransition(donationItems: [], animationController: self)
        }
        forwardView.isUserInteractionEnabled = false
        if !isReversed {
            let animator = basicAnimator
            animator.addAnimations {
                UIView.animateKeyframes(withDuration: animator.duration, delay: 0, options: []) {
                    UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) {
                        bottomPlayerView.alpha = 0
                    }
                }
            }
        } else {
            bottomPlayerView.alpha = 0
            basicAnimator.addAnimations {
                bottomPlayerView.alpha = 1
            }
        }
        completionBlocks.append { _ in
            MusicNPSession.shared.restoreBottomPlayer(bottomPlayerView)
            bottomPlayerView.alpha = 1
        }
        isPrepared = true
    }

    // 0x1005d1c00
    override func animationEnded(_ transitionCompleted: Bool) {
        let blocks = completionBlocks
        completionBlocks = []
        allNoninteractiveAnimations = []
        allNoninteractiveCompletions = []
        for block in blocks { block(transitionCompleted) }
    }
}

@MainActor final class MusicNPPalettePresentation: NSObject, UIViewControllerTransitioningDelegate {
    static let shared = MusicNPPalettePresentation()

    var source: any MusicNPPalettePresentationSource = MusicNPPalettePresentationDefaultSource.shared
    weak var sourceView: UIView?
    weak var presentedViewController: UIViewController?
    var animationController: MusicNPPalettePresentationAnimationController?

    // 0x1009a3c38
    func present(_ nowPlaying: UIViewController, from presenting: UIViewController, sourceView: UIView?, completion: (() -> Void)? = nil) {
        guard animationController == nil else { return }
        self.sourceView = sourceView
        if !UIAccessibility.prefersCrossFadeTransitions {
            nowPlaying.transitioningDelegate = self
        }
        nowPlaying.modalPresentationStyle = .formSheet
        if let sheet = nowPlaying.presentationController as? UISheetPresentationController {
            source.applySheetFlags(sheet)
            sheet.sourceView = sourceView ?? presenting.view
        }
        presenting.present(nowPlaying, animated: true) {
            completion?()
        }
        presentedViewController = nowPlaying
    }

    // 0x1009a3900
    func sourceFrame(in view: UIView?) -> CGRect? {
        guard let sourceView, let container = sourceView.superview, let view else { return nil }
        return container.convert(sourceView.frame, to: view)
    }

    // 0x1009a3558
    func track(_ controller: MusicNPPalettePresentationAnimationController) {
        animationController = controller
        controller.completionBlocks.append { [weak self] _ in
            self?.animationController = nil
        }
    }

    // 0x1009a47d8
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        guard let frame = sourceFrame(in: presenting.view) else { return nil }
        let controller = MusicNPPalettePresentationAnimationController(interaction: self, bottomPlayerView: sourceView)
        controller.sourceFrame = frame
        track(controller)
        return controller
    }

    // 0x1009a45ac
    func animationController(forDismissed dismissed: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
        guard let presenting = dismissed.presentingViewController, let frame = sourceFrame(in: presenting.view) else { return nil }
        let controller = MusicNPPalettePresentationAnimationController(interaction: self, bottomPlayerView: sourceView)
        controller.isReversed = true
        controller.sourceFrame = frame
        track(controller)
        return controller
    }
}

extension MusicNPNowPlayingContentView {
    var paletteHandoffCornerRadius: CGFloat {
        switch mode.kind {
        case 0:
            return traitCollection.horizontalSizeClass == .regular ? 7.0 : 5.5
        case 1:
            if mode.flag0 && mode.flag8 {
                return Self.layoutFlag(source.boolTrait(traitCollection)) ? 10.0 : 0.0
            }
            return 10.0
        default:
            return mode.rawValue == 0x8000 ? 10.0 : 0.0
        }
    }

    // 0x10085d6ec
    func beginPaletteArtworkHandoff(tallMotion: Bool, keyframeSnapshot: UIImage?) {
        if !tallMotion {
            let keyframe = UIImageView(image: keyframeSnapshot)
            keyframe.clipsToBounds = true
            keyframe.frame = artworkView.bounds
            keyframe.alpha = 0
            keyframe.layer.cornerRadius = artworkView.cornerRadius
            keyframe.layer.cornerCurve = .continuous
            keyframe.translatesAutoresizingMaskIntoConstraints = false
            artworkView.addSubview(keyframe)
            NSLayoutConstraint.activate([
                keyframe.leadingAnchor.constraint(equalTo: artworkView.leadingAnchor),
                keyframe.trailingAnchor.constraint(equalTo: artworkView.trailingAnchor),
                keyframe.topAnchor.constraint(equalTo: artworkView.topAnchor),
                keyframe.bottomAnchor.constraint(equalTo: artworkView.bottomAnchor),
            ])
            squareMotionKeyframeView = keyframe
            UIView.animate(withDuration: 0.2) {
                keyframe.alpha = 1.0
            }
            return
        }
        if let keyframeSnapshot {
            let snapshot = UIImageView(image: keyframeSnapshot)
            if windowSize != nil { snapshot.frame = artworkView.frame }
            snapshot.alpha = 0
            containerView.addSubview(snapshot)
            UIView.animate(withDuration: 0.15) {
                snapshot.alpha = 1.0
            }
        }
        containerView.clipsToBounds = true
        let radius = paletteHandoffCornerRadius
        UIView.animate(withDuration: 0.35, delay: 0, options: [.beginFromCurrentState], animations: {
            self.containerView.layer.cornerRadius = radius
            self.containerView.layer.cornerCurve = .continuous
        }, completion: nil)
    }
}
