import QuartzCore
import UIKit

@MainActor
protocol MusicNPTitleGlissSource: AnyObject {
    func setMarqueeEnabled(_ enabled: Bool, withOptions options: Int)
}

enum MusicNPGlissDirection: UInt8 {
    case forward = 0
    case backward = 1
}


enum MusicNPGlissAnimation {
    case easeInOut(duration: Double)
    case spring(bounce: Double, duration: Double?)
    case custom(UIViewPropertyAnimator)
    case automatic
}

struct MusicNPGlissGestureState {
    var translation: CGPoint
    var velocity: CGPoint
    var location: CGPoint
    var hasHitThreshold: Bool = false
    var isOverSwiping: Bool = false
}

@MainActor
final class MusicNPGlissTransition: MusicNPTrackTitleStackViewTransitioning {
    typealias Context = (title: MusicNPTrackTitleStackViewLabel, subtitle: MusicNPTrackTitleStackViewLabel?)
    typealias Coordinated = (origin: Context, destination: Context?)

    enum State: UInt8 {
        case idle = 0
        case queued = 1
        case active = 2
        case ending = 3
        case cancelling = 4
        case ended = 5
        case cancelled = 6
    }

    struct Progression {
        var direction: MusicNPGlissDirection?
        var value: Double
    }

    struct Style {
        var direction: MusicNPGlissDirection?
        var zoomsDestination: Bool
    }

    struct Output {
        var offset: UIOffset = .zero
        var alpha: CGFloat = 1.0
        var transform3D: CATransform3D = CATransform3DIdentity
    }

    let id: UUID = UUID() // 0x100b8adc8
    let from: MusicNPTrackMetadata // 0x68
    let to: MusicNPTrackMetadata? // 0x70
    var progression: Progression // 0x78
    var state: State = .idle // 0x80
    var animation: MusicNPGlissAnimation = .automatic // 0x88
    var animations: [(MusicNPGlissTransition) -> Void] = [] // 0x90
    var completions: [(MusicNPGlissTransition, Bool) -> Void] = [] // 0x98
    var contexts: [ObjectIdentifier: Coordinated] = [:] // 0xa0
    var gestureState: MusicNPGlissGestureState? // 0xa8
    var style: Style

    init(from: MusicNPTrackMetadata, to: MusicNPTrackMetadata?, direction: MusicNPGlissDirection?, zoomsDestination: Bool) {
        self.from = from
        self.to = to
        self.progression = Progression(direction: direction, value: 0.0)
        self.style = Style(direction: direction, zoomsDestination: zoomsDestination)
    }

    var direction: MusicNPGlissDirection? { progression.direction }
    var progress: Double { progression.value }
    var origin: MusicNPTrackMetadata { from }
    var destination: MusicNPTrackMetadata? { to }

    func addCompletion(_ completion: @escaping (MusicNPGlissTransition, Bool) -> Void) {
        completions.append(completion)
    }

    func coordinatedLabels(for view: MusicNPTrackTitleStackView) -> (title: MusicNPTrackTitleStackViewLabel, subtitle: MusicNPTrackTitleStackViewLabel?)? {
        guard let destination = coordinated(for: view)?.destination else { return nil }
        return (destination.title, destination.subtitle)
    }

    func coordinated(for view: MusicNPTrackTitleStackView) -> Coordinated? {
        contexts[ObjectIdentifier(view)]
    }

    static func musicNP_same(_ lhs: MusicNPTrackMetadata?, _ rhs: MusicNPTrackMetadata?) -> Bool {
        switch (lhs, rhs) {
        case (nil, nil):
            return true
        case let (left?, right?):
            return left.title.string == right.title.string && left.subtitle.string == right.subtitle.string
        default:
            return false
        }
    }

    // 0x100dad5e8
    func outputs(in rect: CGRect) -> (origin: Output, destination: Output) {
        let p = progress
        var origin = Output()
        switch direction {
        case .backward:
            origin.offset = UIOffset(horizontal: p * rect.width, vertical: 0.0)
            origin.alpha = 1.0
        case nil:
            origin.offset = .zero
            origin.alpha = 1.0 - p
        case .forward:
            origin.offset = UIOffset(horizontal: -(rect.width * p), vertical: 0.0)
            origin.alpha = 1.0
        }
        if style.direction != nil, Self.musicNP_same(destination, nil) {
            let s = p * 0.1 + 1.0
            origin.transform3D = CATransform3DMakeScale(s, s, 1.0)
        }
        var incoming = Output()
        switch direction {
        case .backward:
            incoming.offset = UIOffset(horizontal: p * rect.width - rect.width, vertical: 0.0)
            incoming.alpha = 1.0
        case nil:
            incoming.offset = .zero
            incoming.alpha = p
        case .forward:
            incoming.offset = UIOffset(horizontal: rect.width - p * rect.width, vertical: 0.0)
            incoming.alpha = 1.0
        }
        if style.direction != nil, style.zoomsDestination {
            let s = (p - 1.0) * 0.1 + 1.0
            incoming.transform3D = CATransform3DMakeScale(s, s, 1.0)
        }
        return (origin, incoming)
    }
}

extension MusicNPTrackTitleStackView {
    // 0x100dae668
    func transitionContext(to newValue: MusicNPTrackMetadata, direction: MusicNPGlissDirection?) -> MusicNPGlissTransition.Context? {
        let glissTransition = transition as? MusicNPGlissTransition
        let base: MusicNPTrackMetadata = glissTransition?.to ?? metadata
        var existing: MusicNPGlissTransition.Context = (titleLabel, subtitleLabel)
        if let destination = glissTransition?.coordinated(for: self)?.destination {
            existing = destination
        }
        if MusicNPGlissTransition.musicNP_same(newValue, base) {
            return nil
        }
        let title = Label(text: newValue.title, attributes: titleAttributes, animationReferenceView: self) // 0x100db47dc
        let subtitle: Label?
        if newValue.subtitle.string == base.subtitle.string {
            subtitle = existing.subtitle ?? subtitleLabel
        } else {
            let created = Label(text: newValue.subtitle, attributes: subtitleAttributes, animationReferenceView: self) // 0x100db47dc
            subtitle = created
        }
        return (title, subtitle)
    }

    // 0x100dae66c
    func transitionWillBegin(_ newTransition: MusicNPGlissTransition) {
        transition = newTransition
        containerView.clipsToBounds = transition != nil
        setNeedsLayout()
        guard let coordinated = newTransition.coordinated(for: self) else { return }
        musicNP_updateMarquee(coordinated.origin.title, marquee: titleAttributes.marquee)
        musicNP_updateMarquee(coordinated.origin.subtitle, marquee: subtitleAttributes.marquee)
        musicNP_updateMarquee(coordinated.destination?.title, marquee: titleAttributes.marquee)
        musicNP_updateMarquee(coordinated.destination?.subtitle, marquee: subtitleAttributes.marquee)
    }

    // 0x100dae8e0
    func transitionDidEnd(_ endedTransition: MusicNPGlissTransition) {
        let current = transition as? MusicNPGlissTransition
        if current == nil || current?.id == endedTransition.id {
            transition = nil
            containerView.clipsToBounds = transition != nil
        }
        musicNP_updateMarquee(titleLabel, marquee: titleAttributes.marquee)
        musicNP_updateMarquee(subtitleLabel, marquee: subtitleAttributes.marquee)
        guard let coordinated = endedTransition.coordinated(for: self) else { return }
        if endedTransition.state == .cancelled,
           MusicNPGlissTransition.musicNP_same(endedTransition.from, metadata) {
            musicNP_adopt(coordinated.origin)
        } else if let destination = coordinated.destination,
                  endedTransition.state != .cancelled,
                  MusicNPGlissTransition.musicNP_same(endedTransition.to, metadata) {
            musicNP_adopt(destination)
        }
        musicNP_finish(coordinated.origin.title)
        musicNP_finish(coordinated.origin.subtitle)
        musicNP_finish(coordinated.destination?.title)
        musicNP_finish(coordinated.destination?.subtitle)
        setNeedsLayout()
    }

    func musicNP_adopt(_ context: MusicNPGlissTransition.Context) {
        let oldTitle = ___lazy_storage___titleLabel
        ___lazy_storage___titleLabel = context.title
        if let oldTitle, oldTitle !== context.title {
            oldTitle.view.removeFromSuperview()
        }
        musicNP_updateMarquee(context.title, marquee: titleAttributes.marquee)
        context.title.view.alpha = 1.0
        if let subtitle = context.subtitle {
            let oldSubtitle = ___lazy_storage___subtitleLabel
            ___lazy_storage___subtitleLabel = subtitle
            if let oldSubtitle, oldSubtitle !== subtitle {
                oldSubtitle.view.removeFromSuperview()
            }
            musicNP_updateMarquee(subtitle, marquee: subtitleAttributes.marquee)
            subtitle.view.alpha = 1.0
        } else {
            subtitleLabel.text = metadata.subtitle
        }
    }

    func musicNP_finish(_ label: Label?) {
        guard let label else { return }
        label.view.transform3D = CATransform3DIdentity
        if label !== ___lazy_storage___titleLabel && label !== ___lazy_storage___subtitleLabel {
            label.view.removeFromSuperview()
        } else {
            label.view.alpha = 1.0
        }
    }

    // 0x10005916c
    func musicNP_updateMarquee(_ label: Label?, marquee: Label.Attributes.Marquee) {
        guard let label else { return }
        var enabled = marquee.isEnabled
        if let glissTransition = transition as? MusicNPGlissTransition,
           glissTransition.state == .active,
           !MusicNPGlissTransition.musicNP_same(glissTransition.to, nil) {
            enabled = false
        }
        (label.view as? MusicNPTitleGlissSource)?.setMarqueeEnabled(enabled, withOptions: 1)
    }

    // 0x100dad18c
    func musicNP_layoutLabels(duringTransition activeTransition: MusicNPTrackTitleStackViewTransitioning, in rect: CGRect) {
        guard let glissTransition = activeTransition as? MusicNPGlissTransition else { return }
        let outputs = glissTransition.outputs(in: rect)
        guard let coordinated = glissTransition.coordinated(for: self) else { return }
        let origin = coordinated.origin
        musicNP_placeLabels(in: bounds, offset: outputs.origin.offset, title: origin.title, subtitle: origin.subtitle)
        origin.title.view.alpha = outputs.origin.alpha
        origin.subtitle?.view.alpha = outputs.origin.alpha
        origin.title.view.transform3D = outputs.origin.transform3D
        origin.subtitle?.view.transform3D = outputs.origin.transform3D
        guard let destination = coordinated.destination else { return }
        musicNP_placeLabels(in: bounds, offset: outputs.destination.offset, title: destination.title, subtitle: destination.subtitle)
        destination.title.view.alpha = outputs.destination.alpha
        destination.subtitle?.view.alpha = outputs.destination.alpha
        destination.title.view.transform3D = outputs.destination.transform3D
        destination.subtitle?.view.transform3D = outputs.destination.transform3D
    }
}

@MainActor
final class MusicNPGlissandoDataSource {
    weak var player: PlaybackCoordinator?
    var explicitBadgeConfigurator: ((MediaItem) -> Void)?
    let commandIssuingIdentifier: String

    init(player: PlaybackCoordinator?, explicitBadgeConfigurator: ((MediaItem) -> Void)? = nil, commandIssuingIdentifier: String = "Swipe Gesture") {
        self.player = player
        self.explicitBadgeConfigurator = explicitBadgeConfigurator
        self.commandIssuingIdentifier = commandIssuingIdentifier
    }

    func metadata(for item: MediaItem?) -> MusicNPTrackMetadata {
        guard let item else { return .notDefined }
        return MusicNPTrackMetadata(title: .text(item.title), subtitle: .text(item.artistName), isSystemMusic: true) // guess: isSystemMusic true for a playing item
    }

    var currentMetadata: MusicNPTrackMetadata {
        metadata(for: player?.currentTrack)
    }

    func neighbor(in direction: MusicNPGlissDirection) -> MediaItem? {
        guard let player, !player.queue.isEmpty else { return nil }
        let position = player.queuePosition
        switch direction {
        case .forward:
            let next = position + 1
            if next < player.queue.count { return player.queue[next] }
            if player.repeatMode == .all { return player.queue.first }
            return nil
        case .backward:
            let previous = position - 1
            if previous >= 0, previous < player.queue.count { return player.queue[previous] }
            if player.repeatMode == .all { return player.queue.last }
            return nil
        }
    }

    func commit(_ direction: MusicNPGlissDirection) {
        guard let player else { return }
        switch direction {
        case .forward:
            player.skipToNext()
        case .backward:
            player.skipToPrevious()
        }
        if let item = player.currentTrack {
            explicitBadgeConfigurator?(item)
        }
    }
}


@MainActor
final class MusicNPGlissCoordinator: NSObject, UIGestureRecognizerDelegate {
    let dataSource: MusicNPGlissandoDataSource
    private(set) var views: [MusicNPTrackTitleStackView] = []
    private(set) weak var hostingView: UIView?
    private(set) var isEnabled = true
    private(set) var hitTest: ((UIView, CGPoint) -> Bool)?
    private(set) var simultaneousGestureRecognizerAllowance: ((UIGestureRecognizer) -> Bool)?
    private(set) var transition: MusicNPGlissTransition? // 0x88
    private var transitionAnimators: [UUID: UIViewPropertyAnimator] = [:] // 0x90
    private var storedItem: MusicNPTrackMetadata = .notDefined // 0x1001c62d0
    private var queuedItem: MusicNPTrackMetadata?
    private var pickedStep: MusicNPGlissDirection = .forward
    private lazy var softHaptic: UIImpactFeedbackGenerator? = hostingView.map { UIImpactFeedbackGenerator(style: .soft, view: $0) } // 0x100b80424
    private lazy var mediumHaptic: UIImpactFeedbackGenerator? = hostingView.map { UIImpactFeedbackGenerator(style: .medium, view: $0) } // 0x100b80350
    private var panGestureRecognizerIfCreated: UIPanGestureRecognizer?
    var panGestureRecognizer: UIPanGestureRecognizer {
        if let existing = panGestureRecognizerIfCreated { return existing }
        let recognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        recognizer.delegate = self
        recognizer.allowedScrollTypesMask = .all // guess: 0x101026040 takes 3
        panGestureRecognizerIfCreated = recognizer
        return recognizer
    }

    init(dataSource: MusicNPGlissandoDataSource) {
        self.dataSource = dataSource
        super.init()
    }

    // 0x10005a508
    var item: MusicNPTrackMetadata {
        if let transition, transition.state != .cancelled, let to = transition.to {
            return to
        }
        return storedItem
    }

    func coordinate(_ view: MusicNPTrackTitleStackView) {
        guard !views.contains(where: { $0 === view }) else { return }
        views.append(view)
    }

    // 0x100b7ed68, 0x100b842d4
    func install(hostingView view: UIView, isEnabled: Bool, hitTest: ((UIView, CGPoint) -> Bool)?, simultaneousGestureRecognizerAllowance: ((UIGestureRecognizer) -> Bool)?) {
        hostingView = view
        self.isEnabled = isEnabled
        self.hitTest = hitTest
        self.simultaneousGestureRecognizerAllowance = simultaneousGestureRecognizerAllowance
        if !isEnabled {
            if let existing = panGestureRecognizerIfCreated {
                existing.view?.removeGestureRecognizer(existing)
                panGestureRecognizerIfCreated = nil
            }
            return
        }
        let recognizer = panGestureRecognizer
        if let current = recognizer.view, current !== view {
            current.removeGestureRecognizer(recognizer)
        }
        if recognizer.view !== view {
            view.addGestureRecognizer(recognizer)
        }
    }

    // 0x100b805c8
    func makeTransition(_ newItem: MusicNPTrackMetadata, direction: MusicNPGlissDirection?) -> MusicNPGlissTransition {
        if let existing = transition, existing.state.rawValue < MusicNPGlissTransition.State.ending.rawValue {
            if let to = existing.to {
                if MusicNPGlissTransition.musicNP_same(to, newItem) { return existing }
            } else if MusicNPGlissTransition.musicNP_same(existing.from, newItem) {
                return existing
            }
        }
        let from = transition?.to ?? item
        let to: MusicNPTrackMetadata? = MusicNPGlissTransition.musicNP_same(newItem, item) ? nil : newItem
        let made = MusicNPGlissTransition(from: from, to: to, direction: direction, zoomsDestination: false)
        for view in views {
            let destinationContext = to.flatMap { view.transitionContext(to: $0, direction: direction) } // 0x100b7de48
            made.contexts[ObjectIdentifier(view)] = ((view.titleLabel, view.subtitleLabel), destinationContext)
        }
        return made
    }

    // 0x100b81800
    func begin(_ t: MusicNPGlissTransition) {
        t.state = .active
        transition = t
        for view in views {
            view.transitionWillBegin(t) // 0x100b7e1a0
        }
        for view in views {
            view.layoutIfNeeded() // 0x100b7fda8
        }
    }

    // 0x100b83694
    private func apply(_ value: Double, _ t: MusicNPGlissTransition, runAlongside: Bool) {
        t.progression.value = value
        if runAlongside {
            for animation in t.animations {
                animation(t)
            }
        }
        for view in views {
            view.layoutIfNeeded() // 0x100b7fda8
        }
    }

    // 0x100b8a778
    private func makeAnimator(_ t: MusicNPGlissTransition) -> UIViewPropertyAnimator {
        switch t.animation {
        case .easeInOut(let duration):
            return UIViewPropertyAnimator(duration: duration, timingParameters: UICubicTimingParameters(animationCurve: .easeInOut))
        case .spring(let bounce, let duration):
            return UIViewPropertyAnimator(duration: 0.0, timingParameters: UISpringTimingParameters(duration: duration ?? 0.25, bounce: bounce))
        case .custom(let animator):
            return animator
        case .automatic:
            if UIAccessibility.isReduceMotionEnabled || t.progression.direction == nil {
                return UIViewPropertyAnimator(duration: 0.25, timingParameters: UICubicTimingParameters(animationCurve: .easeInOut))
            }
            let width = hostingView?.bounds.width ?? 0.0
            var velocity = width / 2.0
            var translation = 0.0
            if let gesture = t.gestureState {
                velocity = gesture.velocity.x
                translation = gesture.translation.x
            }
            let dampingRatio: CGFloat = t.to == nil ? 0.5 : 0.8
            let dx = abs(velocity) / max(width - abs(translation), 1.0) // guess: divisor floor
            return UIViewPropertyAnimator(duration: 0.0, timingParameters: UISpringTimingParameters(dampingRatio: dampingRatio, initialVelocity: CGVector(dx: dx, dy: 0.0)))
        }
    }

    private func run(_ t: MusicNPGlissTransition, animated: Bool, value: Double, finalize: @escaping (MusicNPGlissTransition) -> Void) {
        if !animated {
            apply(value, t, runAlongside: false)
            finalize(t)
            return
        }
        if let running = transitionAnimators[t.id] {
            running.stopAnimation(false) // 0x10102df00
            transitionAnimators[t.id] = nil
        }
        let animator = makeAnimator(t)
        animator.addAnimations { [weak self] in
            self?.apply(value, t, runAlongside: value == 1.0)
        }
        animator.addCompletion { [weak self] _ in
            self?.transitionAnimators[t.id] = nil // guess
            finalize(t)
        }
        animator.startAnimation()
        transitionAnimators[t.id] = animator // 0x100a863c0
    }

    // 0x100b82e04
    func end(_ t: MusicNPGlissTransition, animated: Bool) {
        guard t.state == .active else { return } // Ignored: Transition Not Active
        t.state = .ending
        for view in views {
            view.setNeedsLayout() // 0x100b7fcf0
        }
        run(t, animated: animated, value: 1.0) { [weak self] t in
            self?.finalize(t)
        }
    }

    // 0x100b81c5c
    func cancel(_ t: MusicNPGlissTransition, animated: Bool) {
        guard t.state == .active else { return }
        t.state = .cancelling
        for view in views {
            view.setNeedsLayout()
        }
        run(t, animated: animated, value: 0.0) { [weak self] t in
            self?.finalizeCancelled(t)
        }
    }

    // 0x100b83848
    private func finalize(_ t: MusicNPGlissTransition) {
        t.state = .ended
        if transition?.id == t.id {
            transition = nil
        }
        for completion in t.completions {
            completion(t, true)
        }
        for view in views {
            view.transitionDidEnd(t) // 0x100b7e278
        }
    }

    // 0x100b824ec
    private func finalizeCancelled(_ t: MusicNPGlissTransition) {
        t.state = .cancelled
        if transition?.id == t.id {
            transition = nil
        }
        for completion in t.completions {
            completion(t, true)
        }
        for view in views {
            view.transitionDidEnd(t)
        }
    }

    private func adopt(_ newItem: MusicNPTrackMetadata, _ t: MusicNPGlissTransition) {
        storedItem = newItem // 0x100b7f18c
        for view in views {
            view.adopt(newItem, from: t) // 0x100b7e350
        }
    }

    // 0x100056680
    func setItem(_ newItem: MusicNPTrackMetadata, animationDirection: MusicNPGlissDirection?, animation: MusicNPGlissAnimation?) {
        if MusicNPGlissTransition.musicNP_same(item, newItem) {
            return
        }
        if let ongoing = transition, ongoing.state != .idle {
            queuedItem = newItem
            ongoing.addCompletion { [weak self] _, _ in
                self?.queuedItem = nil
                self?.setItem(newItem, animationDirection: animationDirection, animation: animation)
            }
            return
        }
        let t = makeTransition(newItem, direction: animationDirection)
        t.animation = animation ?? .automatic
        begin(t)
        adopt(newItem, t)
        end(t, animated: animation != nil)
    }

    // 0x100b8877c
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let pan = gestureRecognizer as? UIPanGestureRecognizer, pan === panGestureRecognizer else { return true }
        let velocity = pan.velocity(in: pan.view)
        guard abs(velocity.x) > abs(velocity.y) else { return false }
        guard let hostingView else { return false }
        let location = pan.location(in: hostingView)
        let insideAllowedArea = hostingView.bounds.contains(location)
        let hitTestAllowed = hitTest?(hostingView, location) ?? true
        return insideAllowedArea && hitTestAllowed
    }

    // 0x100b89158, 0x100b89be8
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let allowance = simultaneousGestureRecognizerAllowance else { return true }
        return allowance(otherGestureRecognizer)
    }

    // 0x100b8486c
    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        guard let hostingView else { return }
        let width = max(hostingView.bounds.width, 1.0)
        let translation = recognizer.translation(in: hostingView)
        guard translation.x != 0.0 else { return } // Unable to compute direction
        let direction: MusicNPGlissDirection = translation.x < 0.0 ? .forward : .backward
        if let current = transition, current.progression.direction != direction {
            finalizeCancelled(current) // guess: Apple drops it without ending
        }
        let leftToRight = hostingView.effectiveUserInterfaceLayoutDirection == .leftToRight
        let step: MusicNPGlissDirection = ((translation.x < 0.0) == leftToRight) ? .forward : .backward
        pickedStep = step
        let neighbor = dataSource.neighbor(in: step)
        let picked: MusicNPTrackMetadata = neighbor.map { dataSource.metadata(for: $0) } ?? item
        let t = makeTransition(picked, direction: direction)
        let velocity = recognizer.velocity(in: hostingView)
        let location = recognizer.location(in: hostingView)
        var gesture = t.gestureState ?? MusicNPGlissGestureState(translation: translation, velocity: velocity, location: location)
        gesture.translation = translation
        gesture.velocity = velocity
        gesture.location = location
        t.gestureState = gesture
        if t.state.rawValue < MusicNPGlissTransition.State.active.rawValue {
            begin(t)
        }
        switch recognizer.state {
        case .possible, .began:
            mediumHaptic?.prepare()
        case .changed:
            let previous = t.progression.value
            let overSwiping = t.to != nil && abs(translation.x) / width > 1.0 // guess
            var value = abs(translation.x) / width
            if t.to == nil || overSwiping {
                let limit = 0.2 * width
                let excess = abs(translation.x) - (overSwiping ? width : 0.0)
                value = (limit / width) * (excess / (2.0 * limit + excess)) + (overSwiping ? 1.0 : 0.0)
            }
            if previous >= 0.45, previous <= 0.55, value < 0.45 || value > 0.55 {
                mediumHaptic?.impactOccurred(at: location)
            }
            gesture.hasHitThreshold = value >= 0.55
            gesture.isOverSwiping = overSwiping
            t.gestureState = gesture
            t.progression.value = value
            for view in views {
                view.setNeedsLayout()
            }
        case .ended:
            let reached = abs(velocity.x) > width * 0.5 || t.progression.value >= 0.5
            if !reached {
                cancel(t, animated: true) // Hasn't reached translation threshold
                return
            }
            if (direction == .forward && velocity.x > 0.0) || (direction == .backward && velocity.x < 0.0) {
                cancel(t, animated: true) // Going opposite direction
                return
            }
            guard let to = t.to else {
                softHaptic?.impactOccurred(intensity: 0.5, at: location)
                cancel(t, animated: true)
                return
            }
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.dataSource.commit(self.pickedStep)
                self.adopt(to, t)
                self.end(t, animated: true)
                if let state = t.gestureState, !state.hasHitThreshold {
                    let intensity = max(0.25, min(abs(state.velocity.x) / (width * 4.0), 1.0))
                    self.mediumHaptic?.impactOccurred(intensity: intensity, at: state.location)
                }
            }
        case .cancelled, .failed:
            cancel(t, animated: true)
        @unknown default:
            break
        }
    }
}
