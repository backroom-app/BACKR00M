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

@MainActor
final class MusicNPGlissTransition: MusicNPTrackTitleStackViewTransitioning {
    typealias Context = (title: MusicNPTrackTitleStackViewLabel, subtitle: MusicNPTrackTitleStackViewLabel?)
    typealias Coordinated = (origin: Context, destination: Context?)

    enum State: UInt8 {
        case possible = 0
        case began = 1
        case changed = 2
        case ended = 3
        case cancelled = 4
        case failed = 5
        case reversed = 6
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

    let id: UUID
    let origin: MusicNPTrackMetadata
    let destination: MusicNPTrackMetadata?
    let direction: MusicNPGlissDirection?
    var progress: Double = 0.0
    var state: State = .possible
    var style: Style
    var coordinated: Coordinated?

    init(id: UUID, origin: MusicNPTrackMetadata, destination: MusicNPTrackMetadata?, direction: MusicNPGlissDirection?, zoomsDestination: Bool) {
        self.id = id
        self.origin = origin
        self.destination = destination
        self.direction = direction
        self.style = Style(direction: direction, zoomsDestination: zoomsDestination)
    }

    func coordinatedLabels() -> (title: MusicNPTrackTitleStackViewLabel, subtitle: MusicNPTrackTitleStackViewLabel?)? {
        guard let destination = coordinated?.destination else { return nil }
        return (destination.title, destination.subtitle)
    }

    func coordinated(for view: MusicNPTrackTitleStackView) -> Coordinated? {
        coordinated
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
        let base: MusicNPTrackMetadata = glissTransition?.destination ?? metadata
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
        if endedTransition.state == .reversed,
           MusicNPGlissTransition.musicNP_same(endedTransition.origin, metadata) {
            musicNP_adopt(coordinated.origin)
        } else if let destination = coordinated.destination,
                  endedTransition.state != .reversed,
                  MusicNPGlissTransition.musicNP_same(endedTransition.destination, metadata) {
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
           glissTransition.state == .changed,
           !MusicNPGlissTransition.musicNP_same(glissTransition.destination, nil) {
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
    private var transitions: [ObjectIdentifier: MusicNPGlissTransition] = [:]
    private var activeDirection: MusicNPGlissDirection?
    private(set) var item: MusicNPTrackMetadata = .notDefined // 0x1001c62d0
    private var queuedItem: (item: MusicNPTrackMetadata, direction: MusicNPGlissDirection?, animated: Bool?)?
    private(set) lazy var panGestureRecognizer: UIPanGestureRecognizer = {
        let recognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        recognizer.delegate = self
        return recognizer
    }()

    init(dataSource: MusicNPGlissandoDataSource) {
        self.dataSource = dataSource
        super.init()
    }

    func coordinate(_ view: MusicNPTrackTitleStackView) {
        guard !views.contains(where: { $0 === view }) else { return }
        views.append(view)
    }

    func install(on view: UIView) {
        if panGestureRecognizer.view !== view {
            panGestureRecognizer.view?.removeGestureRecognizer(panGestureRecognizer)
            view.addGestureRecognizer(panGestureRecognizer)
        }
    }

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let pan = gestureRecognizer as? UIPanGestureRecognizer else { return true }
        let velocity = pan.velocity(in: pan.view)
        return abs(velocity.x) > abs(velocity.y)
    }

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        let width = max(recognizer.view?.bounds.width ?? 1.0, 1.0)
        let translation = recognizer.translation(in: recognizer.view).x
        switch recognizer.state {
        case .began:
            begin(direction: translation <= 0.0 ? .forward : .backward)
        case .changed:
            let direction: MusicNPGlissDirection = translation <= 0.0 ? .forward : .backward
            if direction != activeDirection {
                finish(committed: false, animated: false)
                begin(direction: direction)
            }
            update(progress: min(max(abs(translation) / width, 0.0), 1.0), state: .changed)
        case .ended:
            let velocity = recognizer.velocity(in: recognizer.view).x
            let progress = abs(translation) / width
            let towards = activeDirection == .forward ? velocity < 0.0 : velocity > 0.0
            let hasDestination = transitions.values.contains { $0.destination != nil }
            finish(committed: hasDestination && (progress > 0.5 || (towards && abs(velocity) > 300.0)), animated: true)
        case .cancelled, .failed:
            finish(committed: false, animated: true)
        default:
            break
        }
    }

    // 0x100056680
    func setItem(_ newItem: MusicNPTrackMetadata, animationDirection: MusicNPGlissDirection?, animated: Bool?) {
        if MusicNPGlissTransition.musicNP_same(newItem, item) {
            return
        }
        if activeDirection != nil {
            queuedItem = (newItem, animationDirection, animated)
            return
        }
        let id = UUID()
        let origin = item
        var started: [(MusicNPTrackTitleStackView, MusicNPGlissTransition)] = []
        for view in views {
            let glissTransition = MusicNPGlissTransition(id: id, origin: origin, destination: newItem, direction: animationDirection, zoomsDestination: false)
            let destinationContext = view.transitionContext(to: newItem, direction: animationDirection)
            glissTransition.coordinated = ((view.titleLabel, view.subtitleLabel), destinationContext)
            glissTransition.state = .began
            started.append((view, glissTransition))
        }
        for (view, glissTransition) in started {
            view.transitionWillBegin(glissTransition)
        }
        for (view, _) in started {
            view.layoutIfNeeded() // 0x100b7fda8
        }
        item = newItem // 0x100b7f18c
        for (view, glissTransition) in started {
            view.adopt(newItem, from: glissTransition) // 0x100b7e350
        }
        for (view, _) in started {
            view.setNeedsLayout() // 0x100b7fcf0
        }
        let apply = {
            for (view, glissTransition) in started {
                glissTransition.progress = 1.0 // 0x100b83694
                view.layoutIfNeeded() // 0x100b7fda8
            }
        }
        let complete = { [weak self] in
            for (view, glissTransition) in started {
                glissTransition.state = .ended // 0x100b83848
                view.transitionDidEnd(glissTransition)
            }
            if let queued = self?.queuedItem {
                self?.queuedItem = nil
                self?.setItem(queued.item, animationDirection: queued.direction, animated: queued.animated)
            }
        }
        if animated != nil {
            UIView.animate(withDuration: 0.35, delay: 0.0, usingSpringWithDamping: 1.0, initialSpringVelocity: 0.0, options: [.allowUserInteraction, .beginFromCurrentState], animations: apply) { _ in // guess: Gliss.Animation.automatic
                complete()
            }
        } else {
            apply()
            complete()
        }
    }

    func begin(direction: MusicNPGlissDirection) {
        activeDirection = direction
        let id = UUID()
        let item = dataSource.neighbor(in: direction)
        let destination: MusicNPTrackMetadata? = item.map { dataSource.metadata(for: $0) }
        for view in views {
            let glissTransition = MusicNPGlissTransition(id: id, origin: view.metadata, destination: destination, direction: direction, zoomsDestination: false)
            var destinationContext: MusicNPGlissTransition.Context?
            if let destination {
                destinationContext = view.transitionContext(to: destination, direction: direction)
            }
            glissTransition.coordinated = ((view.titleLabel, view.subtitleLabel), destinationContext)
            glissTransition.state = .began
            transitions[ObjectIdentifier(view)] = glissTransition
            view.transitionWillBegin(glissTransition)
        }
    }

    func update(progress: Double, state: MusicNPGlissTransition.State) {
        for view in views {
            guard let glissTransition = transitions[ObjectIdentifier(view)] else { continue }
            glissTransition.progress = progress
            glissTransition.state = state
            view.setNeedsLayout()
            view.layoutIfNeeded()
        }
    }

    func finish(committed: Bool, animated: Bool) {
        guard let direction = activeDirection else { return }
        activeDirection = nil
        let ending = transitions
        transitions = [:]
        for glissTransition in ending.values {
            glissTransition.state = .ended
        }
        let apply = { [views] in
            for view in views {
                guard let glissTransition = ending[ObjectIdentifier(view)] else { continue }
                glissTransition.progress = committed ? 1.0 : 0.0
                view.setNeedsLayout()
                view.layoutIfNeeded()
            }
        }
        let complete = { [weak self, views] in
            if committed {
                self?.dataSource.commit(direction)
                if let destination = ending.values.first?.destination {
                    self?.item = destination // guess
                }
            }
            for view in views {
                guard let glissTransition = ending[ObjectIdentifier(view)] else { continue }
                glissTransition.state = committed ? .ended : .reversed
                if committed, let destination = glissTransition.destination {
                    view.adopt(destination, from: glissTransition)
                }
                view.transitionDidEnd(glissTransition)
            }
            if let queued = self?.queuedItem {
                self?.queuedItem = nil
                self?.setItem(queued.item, animationDirection: queued.direction, animated: queued.animated)
            }
        }
        if animated {
            UIView.animate(withDuration: 0.35, delay: 0.0, usingSpringWithDamping: 1.0, initialSpringVelocity: 0.0, options: [.allowUserInteraction, .beginFromCurrentState], animations: apply) { _ in
                complete()
            }
        } else {
            apply()
            complete()
        }
    }
}
