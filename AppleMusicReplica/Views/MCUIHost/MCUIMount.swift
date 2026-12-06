#if MCUI_LIVE
import SwiftUI
import UIKit

@MainActor final class MCUISession {
    static let shared = MCUISession()

    private var controller: Backd00rController?
    private var swipe: MCUIMiniSwipe?
    private var artworkSwipe: MCUIMiniSwipe?
    private var installation: MCUI.NowPlayingInstallation<Backd00rController>?
    private weak var tabBarController: UITabBarController?

    func attach(to tabBarController: UITabBarController, player: PlaybackCoordinator) {
        #if DEBUG
        TouchLog.log("mcui attach reached tabs=\(type(of: tabBarController)) same=\(self.tabBarController === tabBarController) accessory=\(tabBarController.bottomAccessory != nil)")
        #endif
        defer { installSwipe(on: tabBarController, player: player) }
        guard self.tabBarController !== tabBarController else { return }
        self.tabBarController = tabBarController
        let controller = Backd00rController(player: player, feed: MCUIFeed(player: player))
        self.controller = controller
        installation = controller.install(in: tabBarController, configuration: MCUI.NowPlayingInstallationConfiguration(lifecycle: .init()))
        #if DEBUG
        TouchLog.log("mcui install done npvcParent=\(installation?.nowPlayingViewController.parent === tabBarController) phase=\(controller.viewModel.lifecycle.transitionPhase)")
        #endif
        installation?.showMiniPlayer(animated: false)
        #if DEBUG
        logAccessory("mcui showMiniPlayer")
        #endif
    }

    private func installSwipe(on tabBarController: UITabBarController, player: PlaybackCoordinator) {
        guard let view = tabBarController.bottomAccessory?.contentView else { return }
        // The bar on screen is Apple's accessory; the Stats dots sit above it.
        MiniBarFrame.shared.bar = view
        let swipe = self.swipe ?? MCUIMiniSwipe(canSkip: { [weak self] in self?.canSkip($0) ?? false }, skip: { [weak self] in self?.skip($0) }, slides: true, allowedAreas: nil)
        self.swipe = swipe
        swipe.install(on: view)
    }

    func artworkAreaMoved(_ marker: UIView) {
        guard let view = installation?.nowPlayingViewController.viewIfLoaded, marker.isDescendant(of: view) else { return }
        let swipe = artworkSwipe ?? MCUIMiniSwipe(canSkip: { [weak self] in self?.canSkip($0) ?? false }, skip: { [weak self] in self?.skip($0) }, slides: false, allowedAreas: { view in
            MCUIArtworkSwipeArea.frames(in: view)
        })
        artworkSwipe = swipe
        swipe.install(on: view)
    }

    private func canSkip(_ direction: MCUIMiniSwipe.Direction) -> Bool {
        guard let player = controller?.player else { return false }
        switch direction {
        case .previous: return player.canSkipPrevious()
        case .next: return player.canSkipNext()
        }
    }

    private func skip(_ direction: MCUIMiniSwipe.Direction) {
        switch direction {
        case .previous: controller?.performLeadingTransportAction(.tap)
        case .next: controller?.performTrailingTransportAction(.tap)
        }
    }

    func setOpen(_ open: Bool) {
        controller?.fn_1ce12a50c(to: open ? .fullScreen : .mini, animated: true)
    }

    #if DEBUG
    func logAccessory(_ step: String) {
        let accessory = tabBarController?.bottomAccessory
        let installed = controller?.viewModel.presentation.isMiniPlayerInstalled ?? false
        TouchLog.log("\(step) accessory=\(accessory != nil) apple=\(accessory?.contentView is MCUI.MiniPlayerContainer) size=\(accessory?.contentView.bounds.size ?? .zero) installed=\(installed)")
    }
    #endif
}

@MainActor final class MCUIMiniSwipe: NSObject, UIGestureRecognizerDelegate {
    enum Direction: CustomStringConvertible {
        case previous
        case next

        var description: String {
            switch self {
            case .previous: "previous"
            case .next: "next"
            }
        }
    }

    struct Transition {
        let direction: Direction
        let sign: CGFloat
        let canSkip: Bool
        var progress: CGFloat = 0
        var passedMidpoint = false
        var overSwiping = false
        var translation: CGPoint = .zero
        var velocity: CGPoint = .zero
        var isActive = false
        var animator: UIViewPropertyAnimator?
    }

    private let canSkip: @MainActor (Direction) -> Bool
    private let skip: @MainActor (Direction) -> Void
    private let slides: Bool
    private let allowedAreas: (@MainActor (UIView) -> [CGRect])?
    private let pan = UIPanGestureRecognizer()
    private var transition: Transition?
    private var outgoing: UIView?
    private var savedClip: Bool?
    private var impactGenerator: UIImpactFeedbackGenerator?
    private var softImpactGenerator: UIImpactFeedbackGenerator?

    init(canSkip: @escaping @MainActor (Direction) -> Bool, skip: @escaping @MainActor (Direction) -> Void, slides: Bool, allowedAreas: (@MainActor (UIView) -> [CGRect])?) {
        self.canSkip = canSkip
        self.skip = skip
        self.slides = slides
        self.allowedAreas = allowedAreas
        super.init()
        pan.addTarget(self, action: #selector(handlePanGestureRecognizer(_:)))
        pan.delegate = self
    }

    func install(on view: UIView) {
        guard pan.view !== view else { return }
        pan.view?.removeGestureRecognizer(pan)
        view.addGestureRecognizer(pan)
        impactGenerator = nil
        softImpactGenerator = nil
        #if DEBUG
        TouchLog.log("mcui swipe installed on=\(type(of: view)) size=\(view.bounds.size)")
        #endif
    }

    private func impact(in view: UIView) -> UIImpactFeedbackGenerator {
        if let impactGenerator { return impactGenerator }
        let generator = UIImpactFeedbackGenerator(style: .medium, view: view)
        impactGenerator = generator
        return generator
    }

    private func softImpact(in view: UIView) -> UIImpactFeedbackGenerator {
        if let softImpactGenerator { return softImpactGenerator }
        let generator = UIImpactFeedbackGenerator(style: .soft, view: view)
        softImpactGenerator = generator
        return generator
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === pan, let view = pan.view else { return true }
        let velocity = pan.velocity(in: view)
        guard abs(velocity.y) < abs(velocity.x) else {
            #if DEBUG
            TouchLog.log("mcui swipe ignored velocity=\(velocity)")
            #endif
            return false
        }
        let location = gestureRecognizer.location(in: view)
        let inside: Bool
        if let allowedAreas {
            inside = allowedAreas(view).contains { $0.contains(location) }
        } else {
            inside = view.bounds.contains(location)
        }
        #if DEBUG
        if !inside { TouchLog.log("mcui swipe ignored outside allowed areas location=\(location)") }
        #endif
        return inside
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        true
    }

    @objc private func handlePanGestureRecognizer(_ pan: UIPanGestureRecognizer) {
        guard let view = pan.view else { return }
        let translation = pan.translation(in: view)
        guard translation.x != 0 else {
            #if DEBUG
            TouchLog.log("mcui swipe ignored no direction translation=\(translation)")
            #endif
            if pan.state == .ended || pan.state == .cancelled || pan.state == .failed { cancel() }
            return
        }
        if pan.state == .began, let running = transition?.animator {
            running.stopAnimation(true)
            reset()
        }
        let forward = translation.x >= 0
        let leftToRight = view.effectiveUserInterfaceLayoutDirection == .leftToRight
        let direction: Direction = forward == leftToRight ? .previous : .next
        if let current = transition, current.direction != direction {
            current.animator?.stopAnimation(true)
            reset()
        }
        var current = transition ?? Transition(direction: direction, sign: forward ? 1 : -1, canSkip: canSkip(direction))
        let velocity = pan.velocity(in: view)
        let width = view.bounds.width
        current.translation = translation
        current.velocity = velocity
        transition = current
        if !current.isActive {
            #if DEBUG
            TouchLog.log("mcui swipe began direction=\(direction) allowed=\(current.canSkip)")
            #endif
            transition?.isActive = true
            layout()
        }
        switch pan.state {
        case .possible, .began, .changed:
            impact(in: view).prepare()
            update(translation: translation, velocity: velocity, width: width, location: pan.location(in: view), view: view)
        case .ended:
            guard abs(velocity.x) > width * 0.5 || current.progress >= 0.5 else {
                #if DEBUG
                TouchLog.log("mcui swipe cancelled thresholds progress=\(current.progress) velocity=\(velocity.x)")
                #endif
                cancel()
                return
            }
            guard translation.x < 0 ? velocity.x <= 0 : velocity.x >= 0 else {
                #if DEBUG
                TouchLog.log("mcui swipe cancelled opposite direction=\(direction) moved=\(translation.x)")
                #endif
                cancel()
                return
            }
            let location = pan.location(in: view)
            guard current.canSkip else {
                #if DEBUG
                TouchLog.log("mcui swipe ended direction=\(direction) no item")
                #endif
                let generator = softImpact(in: view)
                generator.prepare()
                generator.impactOccurred(intensity: 0.5, at: location)
                cancel()
                return
            }
            #if DEBUG
            TouchLog.log("mcui swipe ended direction=\(direction) progress=\(current.progress) velocity=\(velocity.x)")
            #endif
            commit(direction: direction, velocity: velocity, width: width, location: location, view: view)
        case .cancelled, .failed:
            #if DEBUG
            TouchLog.log("mcui swipe cancelled state=\(pan.state.rawValue)")
            #endif
            cancel()
        @unknown default:
            break
        }
    }

    private func update(translation: CGPoint, velocity: CGPoint, width: CGFloat, location: CGPoint, view: UIView) {
        guard var current = transition, width > 0 else { return }
        let progress = abs(translation.x) * (1 / width)
        if current.canSkip {
            let previous = current.progress
            current.progress = progress
            if previous >= 0.45, previous <= 0.55, progress < 0.45 || progress > 0.55 {
                impact(in: view).impactOccurred(at: location)
                current.passedMidpoint = progress >= 0.55
            }
        }
        current.overSwiping = progress > 1 && current.canSkip
        if current.overSwiping || !current.canSkip {
            let reach = width * 0.2
            let distance = abs(translation.x) - (current.overSwiping ? width : 0)
            let eased = reach * (distance / (reach + reach + distance)) * (1 / width)
            current.progress = current.overSwiping ? eased + 1 : eased
        }
        transition = current
        layout()
    }

    private func animator(for current: Transition, width: CGFloat, to target: CGFloat) -> UIViewPropertyAnimator {
        let distance = (target - current.progress) * width
        guard !UIAccessibility.isReduceMotionEnabled, abs(distance) >= 1 else {
            return UIViewPropertyAnimator(duration: 0.25, timingParameters: UICubicTimingParameters(animationCurve: .easeInOut))
        }
        let reach = width * 0.2
        let stretch = max(abs(current.translation.x) - (current.overSwiping ? width : 0), 0)
        let span = 2 * reach + stretch
        let follow: CGFloat = (current.overSwiping || !current.canSkip) ? 2 * reach * reach / (span * span) : 1
        let speed = current.velocity.x * current.sign * follow / distance
        let damping: CGFloat = current.canSkip ? 0.8 : 0.5
        let spring = UISpringTimingParameters(dampingRatio: damping, initialVelocity: CGVector(dx: speed, dy: 0))
        return UIViewPropertyAnimator(duration: 0, timingParameters: spring)
    }

    private func cancel() {
        guard let current = transition, current.isActive, let view = pan.view else {
            #if DEBUG
            TouchLog.log("mcui swipe cancel ignored (transition not active)")
            #endif
            return
        }
        current.animator?.stopAnimation(true)
        let animator = animator(for: current, width: view.bounds.width, to: 0)
        transition?.animator = animator
        animator.addAnimations { [weak self] in
            self?.transition?.progress = 0
            self?.layout()
        }
        animator.addCompletion { [weak self] _ in
            self?.reset()
        }
        animator.startAnimation()
    }

    private func commit(direction: Direction, velocity: CGPoint, width: CGFloat, location: CGPoint, view: UIView) {
        guard let current = transition else { return }
        current.animator?.stopAnimation(true)
        prepareIncoming()
        skip(direction)
        let animator = animator(for: current, width: width, to: 1)
        transition?.animator = animator
        animator.addAnimations { [weak self] in
            self?.transition?.progress = 1
            self?.layout()
        }
        animator.addCompletion { [weak self] _ in
            self?.reset()
        }
        animator.startAnimation()
        guard !current.passedMidpoint else { return }
        let intensity = max(min(abs(velocity.x) * (1 / (width * 4)), 1), 0.25)
        impact(in: view).impactOccurred(intensity: intensity, at: location)
    }

    private func prepareIncoming() {
        guard slides, let content = pan.view, outgoing == nil else { return }
        let moving = content.subviews
        let shifted = moving.map(\.transform)
        moving.forEach { $0.transform = .identity }
        let snapshot = content.snapshotView(afterScreenUpdates: true)
        zip(moving, shifted).forEach { $0.transform = $1 }
        guard let snapshot else { return }
        snapshot.frame = content.bounds
        content.addSubview(snapshot)
        outgoing = snapshot
        layout()
    }

    private func layout() {
        guard slides, let content = pan.view else { return }
        let width = content.bounds.width
        let offset = (transition?.sign ?? 0) * (transition?.progress ?? 0) * width
        if transition != nil, savedClip == nil {
            savedClip = content.clipsToBounds
            content.clipsToBounds = true
        } else if transition == nil, let savedClip {
            content.clipsToBounds = savedClip
            self.savedClip = nil
        }
        for view in content.subviews {
            if view === outgoing {
                view.transform = CGAffineTransform(translationX: offset, y: 0)
            } else if outgoing != nil {
                view.transform = CGAffineTransform(translationX: offset - (transition?.sign ?? 0) * width, y: 0)
            } else {
                view.transform = CGAffineTransform(translationX: offset, y: 0)
            }
        }
    }

    private func reset() {
        outgoing?.removeFromSuperview()
        outgoing = nil
        transition = nil
        layout()
    }
}

struct MCUIArtworkSwipeArea: UIViewRepresentable {
    final class Marker: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            MCUISession.shared.artworkAreaMoved(self)
        }

        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
    }

    static func frames(in view: UIView) -> [CGRect] {
        var frames: [CGRect] = []
        var pending = [view]
        while let next = pending.popLast() {
            if next is Marker {
                frames.append(next.convert(next.bounds, to: view))
            } else {
                pending.append(contentsOf: next.subviews)
            }
        }
        return frames
    }

    func makeUIView(context: Context) -> Marker { Marker() }
    func updateUIView(_ uiView: Marker, context: Context) {}
}

struct MCUIMount: ViewModifier {
    let player: PlaybackCoordinator

    func body(content: Content) -> some View {
        content
            .tabViewBottomAccessory {
                TabBarControllerProbe { tabs in
                    MCUISession.shared.attach(to: tabs, player: player)
                }
            }
            #if DEBUG
            .onReceive(player.$currentTrack.map { $0?.id }.removeDuplicates()) { _ in
                MCUISession.shared.logAccessory("mcui track changed")
            }
            #endif
    }
}
#endif
