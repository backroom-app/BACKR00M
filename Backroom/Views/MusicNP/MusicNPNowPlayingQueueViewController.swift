import UIKit
import Combine
import os

@MainActor
protocol MusicNPNowPlayingQueueSource: AnyObject {
    var historyItems: [MediaItem] { get }
    func presentMusicPicker(with tracks: [MediaItem], playerResponse: PlaybackCoordinator)
    func queueSectionDidChange(_ kind: Int, animated: Bool)
}

enum MusicNPNowPlayingQueueSectionType: UInt8, Hashable, Sendable {
    case history = 0
    case playing = 1
    case queue = 2
    case upNext = 3
    case autoPlay = 4
    case controls = 5
}

enum MusicNPNowPlayingQueueSnapshotIdentifier: Hashable, Sendable {
    case playlistEntry(identifier: String, position: Int)
    case playerResponseItem(indexPath: IndexPath)
    case repeating(count: Int)
    case remainingSongs(count: Int)
    case add
}

struct MusicNPNowPlayingQueueUpdateContext {
    var isUpdating = false
    var pendingQueue: [MediaItem]?
    var pendingCompletions: [() -> Void] = []
}

@MainActor
final class MusicNPNowPlayingQueueDataSource: UICollectionViewDiffableDataSource<MusicNPNowPlayingQueueSectionType, MusicNPNowPlayingQueueSnapshotIdentifier> {
    var canMoveItemHandler: ((IndexPath) -> Bool)?
    var moveItemHandler: ((IndexPath, IndexPath) -> Void)?

    override func collectionView(_ collectionView: UICollectionView, canMoveItemAt indexPath: IndexPath) -> Bool {
        canMoveItemHandler?(indexPath) ?? false
    }

    override func collectionView(_ collectionView: UICollectionView, moveItemAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        moveItemHandler?(sourceIndexPath, destinationIndexPath)
    }
}

@MainActor
final class MusicNPNowPlayingQueueCollectionView: UICollectionView {
    var interactiveMovementDidBeginBlock: (() -> Void)?
    var interactiveMovementDidEndBlock: (() -> Void)?
    var shouldRecognizePanGestureBlock: ((CGPoint) -> Bool)?
    var interactiveMovementCompletionHandlers: [() -> Void] = []
    var hasInteractiveMovement = false

    // 0x10045269c
    func hasInteractiveMovementDidChange(_ oldValue: Bool) {
        if traitCollection[MusicNPLayoutTypeTrait.self] == 3 {
            clipsToBounds = !hasInteractiveMovement
        }
        if !hasInteractiveMovement && oldValue {
            let handlers = interactiveMovementCompletionHandlers
            interactiveMovementCompletionHandlers = []
            for handler in handlers {
                handler()
            }
        }
    }

    // 0x1004527b8
    override func beginInteractiveMovementForItem(at indexPath: IndexPath) -> Bool {
        let result = super.beginInteractiveMovementForItem(at: indexPath)
        let oldValue = hasInteractiveMovement
        hasInteractiveMovement = true
        hasInteractiveMovementDidChange(oldValue)
        interactiveMovementDidBeginBlock?()
        return result
    }

    // 0x100452960
    override func endInteractiveMovement() {
        super.endInteractiveMovement()
        DispatchQueue.main.async { [self] in
            let oldValue = hasInteractiveMovement
            hasInteractiveMovement = false
            hasInteractiveMovementDidChange(oldValue)
            interactiveMovementDidEndBlock?()
        }
    }

    // 0x100452d34
    override func cancelInteractiveMovement() {
        let oldValue = hasInteractiveMovement
        hasInteractiveMovement = false
        hasInteractiveMovementDidChange(oldValue)
        super.cancelInteractiveMovement()
        interactiveMovementDidEndBlock?()
    }

    // 0x100452e04
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer == panGestureRecognizer, let block = shouldRecognizePanGestureBlock {
            return block(gestureRecognizer.location(in: self))
        }
        return true
    }
}

@MainActor
final class MusicNPCollectionViewDragDropController: NSObject {
    @MainActor
    final class DragDelegate: NSObject, UICollectionViewDragDelegate {
        var dragItemsProvider: ((UIDragSession, IndexPath) -> [UIDragItem])?
        var onDragSessionWillBegin: ((UIDragSession) -> Void)?
        var onDragSessionDidEnd: ((UIDragSession) -> Void)?

        func collectionView(_ collectionView: UICollectionView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
            dragItemsProvider?(session, indexPath) ?? []
        }

        func collectionView(_ collectionView: UICollectionView, dragSessionWillBegin session: UIDragSession) {
            onDragSessionWillBegin?(session)
        }

        func collectionView(_ collectionView: UICollectionView, dragSessionDidEnd session: UIDragSession) {
            onDragSessionDidEnd?(session)
        }
    }

    @MainActor
    final class DropDelegate: NSObject, UICollectionViewDropDelegate {
        var canHandleSession: ((UIDropSession) -> Bool)?
        var onPerformDrop: ((UICollectionViewDropCoordinator) -> Void)?
        var onDropSessionDidUpdate: ((UIDropSession, IndexPath?) -> UICollectionViewDropProposal)?
        var onDropSessionDidExitOrEnd: ((UIDropSession) -> Void)?

        func collectionView(_ collectionView: UICollectionView, canHandle session: UIDropSession) -> Bool {
            canHandleSession?(session) ?? false
        }

        func collectionView(_ collectionView: UICollectionView, performDropWith coordinator: UICollectionViewDropCoordinator) {
            onPerformDrop?(coordinator)
        }

        func collectionView(_ collectionView: UICollectionView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
            onDropSessionDidUpdate?(session, destinationIndexPath) ?? UICollectionViewDropProposal(operation: .cancel)
        }

        func collectionView(_ collectionView: UICollectionView, dropSessionDidExit session: UIDropSession) {
            onDropSessionDidExitOrEnd?(session)
        }

        func collectionView(_ collectionView: UICollectionView, dropSessionDidEnd session: UIDropSession) {
            onDropSessionDidExitOrEnd?(session)
        }
    }

    weak var collectionView: UICollectionView?
    var dragItemProvider: ((UIDragSession, IndexPath) -> [UIDragItem])?
    var destinationProvider: ((UIDropSession, IndexPath?) -> UICollectionViewDropProposal)?
    var activeDragSessionProviding: (() -> UIDragSession?)?
    var activeDropContextProviding: (() -> UIDropSession?)?
    var isEnabled = true
    var activeDragSession: UIDragSession?
    var activeDropContext: UIDropSession?
    var dragDelegate: DragDelegate?
    var dropDelegate: DropDelegate?
    var performDrop: ((UICollectionViewDropCoordinator) -> Void)?

    init(collectionView: UICollectionView) {
        self.collectionView = collectionView
        super.init()
    }

    // 0x10031c094
    func updateDragDelegate() {
        guard isEnabled, let provider = dragItemProvider else {
            let old = dragDelegate
            dragDelegate = nil
            if old != nil { collectionView?.dragDelegate = nil }
            return
        }
        let delegate = dragDelegate ?? DragDelegate()
        delegate.dragItemsProvider = provider
        delegate.onDragSessionWillBegin = { [weak self] session in
            self?.activeDragSession = session
        }
        delegate.onDragSessionDidEnd = { [weak self] _ in
            self?.activeDragSession = nil
        }
        let old = dragDelegate
        dragDelegate = delegate
        if old !== delegate {
            collectionView?.dragDelegate = delegate
        }
    }

    // 0x10031c2d0
    func updateDropDelegate() {
        guard isEnabled, let provider = destinationProvider else {
            let old = dropDelegate
            dropDelegate = nil
            if old != nil { collectionView?.dropDelegate = nil }
            return
        }
        let delegate = dropDelegate ?? DropDelegate()
        delegate.canHandleSession = { session in
            session.localDragSession != nil
        }
        delegate.onPerformDrop = { [weak self] coordinator in
            self?.performDrop?(coordinator)
        }
        delegate.onDropSessionDidUpdate = { [weak self] session, destination in
            self?.activeDropContext = session
            return provider(session, destination)
        }
        delegate.onDropSessionDidExitOrEnd = { [weak self] _ in
            self?.activeDropContext = nil
        }
        let old = dropDelegate
        dropDelegate = delegate
        if old !== delegate {
            collectionView?.dropDelegate = delegate
        }
    }
}


@MainActor
enum MusicNPNowPlayingQueueViewControllerValues {
    // 0x1002d3604
    static let DAT_10142eed8: CGFloat = 87.0
    // 0x1002d3628
    static let DAT_10142eec8: CGFloat = 43.0
    // 0x1002d364c
    static let DAT_10142ef00: CGFloat = 10.0
    // 0x1002db710
    static let DAT_10142ef10: CGFloat = 200.0
    static let playingHeaderReuseIdentifier = "PlayingHeaderView"
    static let footerReuseIdentifier = "SpacingFooterView"
    // 0x1000d65a8
    static var queueFAIsEnabled: Bool { _os_feature_enabled_impl("MediaPlayer", "QueueFA") }

    // 0x10069c590
    static func FUN_10069c590(_ layoutType: UInt8) -> Bool {
        (layoutType & 0xfe) == 2
    }

    // 0x1005ecf48
    static func rowHeight(for traits: UITraitCollection) -> CGFloat {
        let base: CGFloat
        if traits.preferredContentSizeCategory.isAccessibilityCategory {
            base = 100.0
        } else {
            base = traits.userInterfaceIdiom.rawValue == 6 ? 72.0 : 56.0
        }
        return UIFontMetrics.default.scaledValue(for: base, compatibleWith: traits)
    }
}

@MainActor
enum MusicNPPrivateListSection {
    typealias InitInt = @convention(c) (UnsafeMutableRawPointer, Selector, Int) -> UnsafeMutableRawPointer?
    typealias InitIntObject = @convention(c) (UnsafeMutableRawPointer, Selector, Int, AnyObject) -> UnsafeMutableRawPointer?
    typealias InitObjectObject = @convention(c) (UnsafeMutableRawPointer, Selector, AnyObject, AnyObject) -> UnsafeMutableRawPointer?
    typealias CompositingColor = @convention(c) (AnyClass, Selector, UIColor, Int, CGFloat) -> UIVisualEffect?

    static func allocInit(_ className: String, _ selectorName: String, _ call: (IMP, Selector, UnsafeMutableRawPointer) -> UnsafeMutableRawPointer?) -> NSObject? {
        guard let cls = NSClassFromString(className) else { return nil }
        let selector = NSSelectorFromString(selectorName)
        guard let implementation = class_getMethodImplementation(cls, selector),
              let allocated = (cls as AnyObject).perform(NSSelectorFromString("alloc")) else { return nil }
        guard let result = call(implementation, selector, allocated.toOpaque()) else { return nil }
        return Unmanaged<AnyObject>.fromOpaque(result).takeRetainedValue() as? NSObject
    }

    static func effectCompositingColor(_ color: UIColor, mode: Int, alpha: CGFloat) -> UIVisualEffect? {
        let selector = NSSelectorFromString("effectCompositingColor:withMode:alpha:")
        guard let method = class_getClassMethod(UIVisualEffect.self, selector) else { return nil }
        let function = unsafeBitCast(method_getImplementation(method), to: CompositingColor.self)
        return function(UIVisualEffect.self, selector, color, mode, alpha)
    }
}

@MainActor
final class MusicNPNowPlayingQueueViewController: UIViewController, UICollectionViewDelegate, MusicNPQueueLayoutSectionSource {
    static let hasSeenSharedListeningQueueItemRemoveAlertKey = "AMRMusicNPHasSeenSharedListeningQueueItemRemoveAlert"
    // 0x100049c28
    static let nowPlayingViewLogger = Logger(subsystem: "com.apple.amp.Music", category: "NowPlaying.View")

    var updateContext = MusicNPNowPlayingQueueUpdateContext()
    var prefetchingController: AnyObject?
    var _collectionView: MusicNPNowPlayingQueueCollectionView?
    weak var delegate: (any MusicNPNowPlayingQueueSource)?
    var bottomContentInset: CGFloat = 0
    var playerResponseSubscription: AnyCancellable?
    var _playerResponse: PlaybackCoordinator?
    var historyRequestController: AnyObject?
    var _historyResponse: [MediaItem]?
    var dataSource: MusicNPNowPlayingQueueDataSource?
    var bindings: [AnyObject] = []
    var useListeningHistoryObserver: NSObjectProtocol?
    var sharedListeningCancellable: AnyCancellable?
    var applicationCapabilitiesSubscription: AnyCancellable?
    var headerSizingView: MusicNPNowPlayingQueueHeaderView?
    var autoPlayHeaderSizingView: MusicNPNowPlayingAutoPlayHeaderView?
    var dragDropController: MusicNPCollectionViewDragDropController?
    var upNextSectionMinY: CGFloat = 0
    var sharedListeningParticipantsCount = 0
    var didAppearOnce = false
    var didScrollToUpNext = false
    var previousContentSize: CGSize = .zero
    var feedbackGenerator = UIImpactFeedbackGenerator(style: .soft)
    var currentSection: UInt8 = 3
    var wantsPlayingItemHeader = false
    var needsEmptyState = false
    var _emptyStateLabel: MusicNPNowPlayingQueueEmptyStateLabel?
    var _hasSeenSharedListeningQueueItemRemoveAlert: Bool? = FileDefaults.shared.object(forKey: MusicNPNowPlayingQueueViewController.hasSeenSharedListeningQueueItemRemoveAlertKey) as? Bool {
        didSet {
            FileDefaults.shared.set(_hasSeenSharedListeningQueueItemRemoveAlert, forKey: Self.hasSeenSharedListeningQueueItemRemoveAlertKey)
        }
    }
    var lastSeenBounds: CGRect = .zero
    var initialDraggingOffset: CGPoint = .zero
    var shouldPlayHapticFeedback = false
    var onEndContextMenuInteraction: (() -> Void)?
    var canPresentTooltip = true

    init(playerResponse: PlaybackCoordinator?) {
        _playerResponse = playerResponse
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x1002d3678
    var collectionView: MusicNPNowPlayingQueueCollectionView {
        if let existing = _collectionView { return existing }
        let created = makeCollectionView()
        _collectionView = created
        return created
    }

    // 0x1002d36dc
    private func makeCollectionView() -> MusicNPNowPlayingQueueCollectionView {
        // 0x1002d3954
        let layout = MusicNPNowPlayingQueueCompositionalLayout(sectionProvider: { [weak self] section, environment in
            self?.layoutSection(at: section, environment: environment)
        })
        layout.register(MusicNPNowPlayingQueueAutoPlayBackgroundView.self, forDecorationViewOfKind: MusicNPNowPlayingQueueAutoPlayBackgroundView.reuseIdentifier)
        let view = MusicNPNowPlayingQueueCollectionView(frame: .zero, collectionViewLayout: layout)
        view.accessibilityIdentifier = "NowPlaying.Queue"
        view.alwaysBounceVertical = true
        view.backgroundColor = .clear
        var indicatorInsets = view.verticalScrollIndicatorInsets
        indicatorInsets.top = 32.0
        view.verticalScrollIndicatorInsets = indicatorInsets
        view.contentInsetAdjustmentBehavior = .never
        view.preservesSuperviewLayoutMargins = true
        let hiddenPocketEdges = NSSelectorFromString("_setHiddenPocketEdges:")
        if view.responds(to: hiddenPocketEdges) {
            typealias SetEdges = @convention(c) (AnyObject, Selector, UInt) -> Void
            unsafeBitCast(view.method(for: hiddenPocketEdges), to: SetEdges.self)(view, hiddenPocketEdges, 0xf)
        }
        view.layer.allowsGroupBlending = false
        let automaticOffset = NSSelectorFromString("_setAutomaticContentOffsetAdjustmentEnabled:")
        if view.responds(to: automaticOffset) {
            typealias SetBool = @convention(c) (AnyObject, Selector, Bool) -> Void
            unsafeBitCast(view.method(for: automaticOffset), to: SetBool.self)(view, automaticOffset, false)
        }
        return view
    }

    // 0x1002e1678
    private func layoutSection(at index: Int, environment: any NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection? {
        let traits = environment.traitCollection
        let layoutType = traits[MusicNPLayoutTypeTrait.self]
        let configuration = MusicNPPrivateListSection.allocInit("_UICollectionViewListLayoutSectionConfiguration", "initWithAppearanceStyle:layoutEnvironment:") { implementation, selector, allocated in
            unsafeBitCast(implementation, to: MusicNPPrivateListSection.InitIntObject.self)(allocated, selector, 0, environment)
        }!
        let separatorConfiguration = MusicNPPrivateListSection.allocInit("_UIListSeparatorConfiguration", "initWithListAppearance:") { implementation, selector, allocated in
            unsafeBitCast(implementation, to: MusicNPPrivateListSection.InitInt.self)(allocated, selector, 0)
        }!
        // 0x1002e21f4
        let swipeProvider: @convention(block) (IndexPath) -> UISwipeActionsConfiguration? = { [weak self] indexPath in
            self?.trailingSwipeActionsConfiguration(for: indexPath)
        }
        configuration.setValue(unsafeBitCast(swipeProvider, to: AnyObject.self), forKey: "trailingSwipeActionsConfigurationProvider")
        configuration.setValue(MusicNPNowPlayingQueueViewControllerValues.rowHeight(for: traits), forKey: "rowHeight")
        let separatorStyle: Int
        if MusicNPNowPlayingQueueViewControllerValues.FUN_10069c590(layoutType) {
            separatorStyle = 1
        } else {
            separatorStyle = traits.accessibilityContrast == .high ? 1 : 0
        }
        configuration.setValue(separatorStyle, forKey: "separatorStyle")
        // 0x1002e4ee8
        let insetProvider: @convention(block) (IndexPath) -> NSDirectionalEdgeInsets = { [weak self] indexPath in
            self?.separatorInsets(for: indexPath) ?? .zero
        }
        configuration.setValue(unsafeBitCast(insetProvider, to: AnyObject.self), forKey: "separatorInsetProvider")
        let color = MusicNPQueueValues.source!.DAT_1014d2db0
        separatorConfiguration.setValue(color, forKey: "color")
        let effect = traits[MusicNPMotionBackgroundTrait.self] ? MusicNPPrivateListSection.effectCompositingColor(color, mode: 24, alpha: 0.1) : nil
        separatorConfiguration.setValue(effect, forKey: "visualEffect")
        _ = configuration.perform(NSSelectorFromString("_setSeparatorConfiguration:"), with: separatorConfiguration)
        configuration.setValue(0.0, forKey: "headerTopPadding")
        let created = MusicNPPrivateListSection.allocInit("_UICollectionViewListLayoutSection", "initWithConfiguration:layoutEnvironment:") { implementation, selector, allocated in
            unsafeBitCast(implementation, to: MusicNPPrivateListSection.InitObjectObject.self)(allocated, selector, configuration, environment)
        }
        guard let section = created as? NSCollectionLayoutSection else { return nil }
        section.contentInsets = .zero
        guard let dataSource else { return section }
        let sections = dataSource.snapshot().sectionIdentifiers
        guard sections.indices.contains(index) else { return section }
        let sectionType = sections[index]
        let displayScale = traits.displayScale
        switch sectionType {
        case .history:
            if dataSource.snapshot().numberOfItems(inSection: sectionType) == 0 {
                return section
            }
            let height = 1.0 / displayScale + (layoutType != 3 ? 2.0 : 1.0) * MusicNPNowPlayingQueueViewControllerValues.DAT_10142ef00
            let footer = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(height)), elementKind: _UICollectionViewListLayoutElementKindSectionFooter, alignment: .bottom)
            section.boundarySupplementaryItems = section.boundarySupplementaryItems + [footer]
        case .queue, .upNext:
            let height = 1.0 / displayScale + MusicNPNowPlayingQueueViewControllerValues.DAT_10142ef00
            let footer = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(height)), elementKind: _UICollectionViewListLayoutElementKindSectionFooter, alignment: .bottom)
            section.boundarySupplementaryItems = section.boundarySupplementaryItems + [footer]
        case .autoPlay:
            if !MusicNPNowPlayingQueueViewControllerValues.queueFAIsEnabled {
                let decoration = NSCollectionLayoutDecorationItem.background(elementKind: MusicNPNowPlayingQueueAutoPlayBackgroundView.reuseIdentifier)
                decoration.contentInsets = NSDirectionalEdgeInsets(top: 4.0, leading: 0, bottom: 0, trailing: 0)
                section.decorationItems = [decoration]
            }
        case .controls:
            if MusicNPNowPlayingQueueViewControllerValues.FUN_10069c590(layoutType) {
                return section
            }
        case .playing:
            break
        }
        let headerFitted = headerHeight(for: sectionType); guard headerFitted > 0 else { return section } // guess
        let header = NSCollectionLayoutBoundarySupplementaryItem(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .absolute(headerFitted)), elementKind: _UICollectionViewListLayoutElementKindSectionHeader, alignment: .top)
        header.pinToVisibleBounds = MusicNPNowPlayingQueueViewControllerValues.queueFAIsEnabled || sectionType != .autoPlay
        if traits.userInterfaceIdiom.rawValue == 6 {
            header.zIndex = 1000
        }
        section.boundarySupplementaryItems = section.boundarySupplementaryItems + [header]
        return section
    }

    // 0x1002e4ee8
    func separatorInsets(for indexPath: IndexPath) -> NSDirectionalEdgeInsets {
        let values = MusicNPQueueValues.source!
        let gap = values.DAT_1014d3040
        let artwork = values.DAT_1014d3030
        if indexPath.item == collectionView.numberOfItems(inSection: indexPath.section) - 1 {
            return NSDirectionalEdgeInsets(top: 0, leading: view.frame.width, bottom: 0, trailing: 0)
        }
        let cell: UIView = collectionView.cellForItem(at: indexPath) ?? collectionView
        return NSDirectionalEdgeInsets(top: 0, leading: gap + (artwork + cell.directionalLayoutMargins.leading), bottom: 0, trailing: 0)
    }

    // 0x1002e21f4
    func trailingSwipeActionsConfiguration(for indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard canMoveItem(at: indexPath) else { return nil }
        let action = UIContextualAction(style: .destructive, title: String(localized: "Remove")) { [weak self] _, _, completion in
            self?.removeItem(at: indexPath)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [action])
    }

    // 0x1002ed3bc
    private func fittedHeight(of view: UIView, width: CGFloat) -> CGFloat {
        let height = view.systemLayoutSizeFitting(CGSize(width: width, height: .greatestFiniteMagnitude)).height
        return height < .greatestFiniteMagnitude ? max(height, 0) : 0 // guess
    }

    // 0x1002ed3bc
    func headerHeight(for sectionType: MusicNPNowPlayingQueueSectionType) -> CGFloat {
        let layoutType = traitCollection[MusicNPLayoutTypeTrait.self]
        let width = collectionView.bounds.width
        switch sectionType {
        case .playing:
            return layoutType > 2 ? 0 : MusicNPNowPlayingQueueViewControllerValues.DAT_10142eed8
        case .controls:
            return MusicNPNowPlayingQueueViewControllerValues.DAT_10142eec8
        case .autoPlay:
            let sizingView: MusicNPNowPlayingAutoPlayHeaderView
            if let autoPlayHeaderSizingView {
                sizingView = autoPlayHeaderSizingView
            } else {
                sizingView = MusicNPNowPlayingAutoPlayHeaderView(frame: .zero)
                view.addSubview(sizingView)
                sizingView.isHidden = true
                autoPlayHeaderSizingView = sizingView
            }
            sizingView.frame = CGRect(x: 0, y: 0, width: width, height: 100.0)
            sizingView.layoutMargins = view.layoutMargins
            sizingView.layoutIfNeeded()
            return fittedHeight(of: sizingView, width: width)
        case .history, .queue, .upNext:
            let sizingView: MusicNPNowPlayingQueueHeaderView
            if let headerSizingView {
                sizingView = headerSizingView
            } else {
                sizingView = MusicNPNowPlayingQueueHeaderView(frame: .zero)
                view.addSubview(sizingView)
                sizingView.isHidden = true
                headerSizingView = sizingView
            }
            sizingView.frame = CGRect(x: 0, y: 0, width: width, height: 100.0)
            sizingView.layoutMargins = view.layoutMargins
            switch sectionType {
            case .history:
                sizingView.title = String(localized: "History")
                sizingView.playSource = nil
                sizingView.autoplayButton.isHidden = true
                sizingView.transitionButton.isHidden = true
                sizingView.buttonsStackViewTrailingConstraint?.constant = sizingView.subtitleButtonConfiguration.contentInsets.trailing
            case .queue:
                sizingView.title = String(localized: "Queue")
                sizingView.playSource = nil
            default:
                if needsEmptyState && !MusicNPNowPlayingQueueViewControllerValues.FUN_10069c590(layoutType) {
                    return 0
                }
                sizingView.title = String(localized: "Playing Next (Queue Header)", defaultValue: "Playing Next")
                sizingView.playSource = nil
                if _playerResponse != nil {
                    configureHeader(sizingView, sectionType: .upNext)
                }
            }
            sizingView.layoutIfNeeded()
            return fittedHeight(of: sizingView, width: width)
        }
    }

    // 0x1002d5c7c
    override func viewDidLoad() {
        super.viewDidLoad()
        view.layer.allowsGroupBlending = false
        view.layer.allowsGroupOpacity = false
        _ = headerHeight(for: .history)
        wantsPlayingItemHeader = traitCollection.userInterfaceIdiom.rawValue != 6
        let collectionView = self.collectionView
        makeDataSource()
        (collectionView.collectionViewLayout as? MusicNPNowPlayingQueueCompositionalLayout)?.dataSource = self
        collectionView.delegate = self
        collectionView.allowsFocus = true
        collectionView.remembersLastFocusedIndexPath = true
        collectionView.frame = view.frame
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        // 0x1002d7998
        collectionView.shouldRecognizePanGestureBlock = { [weak self] location in
            guard let self else { return true }
            if traitCollection[MusicNPLayoutTypeTrait.self] == 3 { return true }
            let kind = _UICollectionViewListLayoutElementKindSectionHeader
            for section in [MusicNPNowPlayingQueueSectionType.playing, .controls] {
                guard let index = dataSource!.snapshot().sectionIdentifiers.firstIndex(of: section),
                      let attributes = self.collectionView.layoutAttributesForSupplementaryElement(ofKind: kind, at: IndexPath(item: 0, section: index)),
                      attributes.frame.contains(location) else { continue }
                MusicNPNowPlayingQueueViewController.nowPlayingViewLogger.log("[NowPlayingQueueViewController] Blocking pan gesture recognizer at \(String(describing: location), privacy: .public) because it intersects with frame of section `\(String(describing: section), privacy: .public)`.")
                return false
            }
            return true
        }
        view.addSubview(collectionView)
        collectionView.register(MusicNPNowPlayingQueueHeaderView.self, forSupplementaryViewOfKind: _UICollectionViewListLayoutElementKindSectionHeader, withReuseIdentifier: MusicNPNowPlayingQueueHeaderView.reuseIdentifier)
        collectionView.register(MusicNPNowPlayingAutoPlayHeaderView.self, forSupplementaryViewOfKind: _UICollectionViewListLayoutElementKindSectionHeader, withReuseIdentifier: MusicNPNowPlayingAutoPlayHeaderView.reuseIdentifier)
        collectionView.register(MusicNPNowPlayingHistoryHeaderView.self, forSupplementaryViewOfKind: _UICollectionViewListLayoutElementKindSectionHeader, withReuseIdentifier: MusicNPNowPlayingHistoryHeaderView.reuseIdentifier)
        collectionView.register(MusicNPNowPlayingQueuePlayingHeaderView.self, forSupplementaryViewOfKind: _UICollectionViewListLayoutElementKindSectionHeader, withReuseIdentifier: MusicNPNowPlayingQueueViewControllerValues.playingHeaderReuseIdentifier)
        collectionView.register(MusicNPNowPlayingQueueControlsView.self, forSupplementaryViewOfKind: _UICollectionViewListLayoutElementKindSectionHeader, withReuseIdentifier: MusicNPNowPlayingQueueControlsView.reuseIdentifier)
        collectionView.register(MusicNPNowPlayingQueueFooterView.self, forSupplementaryViewOfKind: _UICollectionViewListLayoutElementKindSectionFooter, withReuseIdentifier: MusicNPNowPlayingQueueViewControllerValues.footerReuseIdentifier)
        collectionView.register(MusicNPNowPlayingQueueCell.self, forCellWithReuseIdentifier: MusicNPNowPlayingQueueCell.reuseIdentifier)
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        collectionView.addGestureRecognizer(longPress)
        // 0x1002d8018
        collectionView.interactiveMovementDidBeginBlock = { [weak self] in
            self?.feedbackGenerator.prepare()
        }
        let dragDrop = MusicNPCollectionViewDragDropController(collectionView: collectionView)
        // 0x1002d82bc
        dragDrop.dragItemProvider = { [weak self] _, indexPath in
            guard let self, self.canMoveItem(at: indexPath) else { return [] }
            return [UIDragItem(itemProvider: NSItemProvider())]
        }
        dragDrop.destinationProvider = { [weak self] _, destination in
            guard let self, let destination, self.canMoveItem(at: destination) else {
                return UICollectionViewDropProposal(operation: .forbidden)
            }
            return UICollectionViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
        }
        dragDrop.isEnabled = true
        dragDropController = dragDrop
        collectionView.dragInteractionEnabled = true
        dragDrop.updateDragDelegate()
        dragDrop.updateDropDelegate()
        viewRespectsSystemMinimumLayoutMargins = false
        view.insetsLayoutMarginsFromSafeArea = false
        playerResponseSubscription = _playerResponse.map { player in
            player.$queue.combineLatest(player.$queuePosition, player.$isShuffled, player.$repeatMode)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] queue, position, _, _ in
                    self?.applySnapshot(queue: queue, position: position)
                }
        }
        // 0x1002fc9c8
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (self: Self, _) in
            self.collectionView.collectionViewLayout.invalidateLayout()
        }
        // 0x1002fcb20
        registerForTraitChanges([UITraitAccessibilityContrast.self, MusicNPLayoutTypeTrait.self]) { (self: Self, _) in
            self.collectionView.collectionViewLayout.invalidateLayout()
        }
        // 0x1002fcea8
        registerForTraitChanges([MusicNPMotionBackgroundTrait.self, MusicNPLayoutTypeTrait.self]) { (self: Self, _) in
            self.updateVisibleSupplementaryViews()
        }
    }

    // 0x1002db6a8
    @objc func handleLongPress(_ gestureRecognizer: UILongPressGestureRecognizer) {
        // 0x1002db46c
        switch gestureRecognizer.state {
        case .began:
            guard let indexPath = collectionView.indexPathForItem(at: gestureRecognizer.location(in: collectionView)) else { return }
            _ = collectionView.beginInteractiveMovementForItem(at: indexPath)
        case .changed:
            collectionView.updateInteractiveMovementTargetPosition(gestureRecognizer.location(in: gestureRecognizer.view))
        case .ended:
            collectionView.endInteractiveMovement()
        default:
            collectionView.cancelInteractiveMovement()
        }
    }

    // 0x1002e5220
    private func makeDataSource() {
        // 0x1002e5400
        let dataSource = MusicNPNowPlayingQueueDataSource(collectionView: collectionView) { [weak self] collectionView, indexPath, identifier in
            self?.cell(for: collectionView, at: indexPath, identifier: identifier)
        }
        // 0x1002ec82c
        dataSource.supplementaryViewProvider = { [weak self] collectionView, kind, indexPath in
            self?.supplementaryView(for: collectionView, kind: kind, at: indexPath)
        }
        // 0x1002e5fd8
        dataSource.canMoveItemHandler = { [weak self] indexPath in
            self?.canMoveItem(at: indexPath) ?? false
        }
        // 0x1002e642c
        dataSource.moveItemHandler = { [weak self] source, destination in
            self?.moveItem(from: source, to: destination)
        }
        self.dataSource = dataSource
    }

    // 0x1002ec084
    private func cell(for collectionView: UICollectionView, at indexPath: IndexPath, identifier: MusicNPNowPlayingQueueSnapshotIdentifier) -> UICollectionViewCell? {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MusicNPNowPlayingQueueCell.reuseIdentifier, for: indexPath)
        cell.preservesSuperviewLayoutMargins = true
        if let queueCell = cell as? MusicNPNowPlayingQueueCell {
            if let song = model(for: identifier) {
                queueCell.isDisabled = false
                queueCell.titlesStackView.alpha = 1.0
                queueCell.configure(with: song)
            } else {
                queueCell.layoutMargins = collectionView.layoutMargins
                queueCell.isDisabled = true
                queueCell.titlesStackView.alpha = 0
                queueCell.title = ""
                queueCell.subtitle = AttributedString()
            }
        }
        return cell
    }

    // 0x1002ec82c
    private func supplementaryView(for collectionView: UICollectionView, kind: String, at indexPath: IndexPath) -> UICollectionReusableView? {
        guard let dataSource else { return nil }
        let sections = dataSource.snapshot().sectionIdentifiers
        guard sections.indices.contains(indexPath.section) else { return nil }
        let sectionType = sections[indexPath.section]
        if kind == _UICollectionViewListLayoutElementKindSectionFooter {
            let footer = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: MusicNPNowPlayingQueueViewControllerValues.footerReuseIdentifier, for: indexPath)
            footer.preservesSuperviewLayoutMargins = true
            guard let footer = footer as? MusicNPNowPlayingQueueFooterView else { return footer }
            let layoutType = traitCollection[MusicNPLayoutTypeTrait.self]
            if indexPath.section == collectionView.numberOfSections - 1 {
                footer.separator.isHidden = true
            } else if MusicNPNowPlayingQueueViewControllerValues.FUN_10069c590(layoutType) {
                footer.separator.isHidden = false
            } else {
                footer.separator.isHidden = traitCollection.accessibilityContrast != .high
            }
            let padding = MusicNPNowPlayingQueueViewControllerValues.DAT_10142ef00
            footer.topPaddingConstraint.constant = padding
            if sectionType == .history && layoutType != 3 {
                footer.bottomPaddingConstraint.constant = -padding
            } else {
                footer.bottomPaddingConstraint.constant = -0.0
            }
            return footer
        }
        switch sectionType {
        case .history:
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: MusicNPNowPlayingHistoryHeaderView.reuseIdentifier, for: indexPath)
            header.preservesSuperviewLayoutMargins = true
            (header as? MusicNPNowPlayingHistoryHeaderView)?.clearButtonAction = { [weak self] in
                self?.presentClearHistoryAlert()
            }
            return header
        case .playing:
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: MusicNPNowPlayingQueueViewControllerValues.playingHeaderReuseIdentifier, for: indexPath)
            header.preservesSuperviewLayoutMargins = true
            return header
        case .queue:
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: MusicNPNowPlayingQueueHeaderView.reuseIdentifier, for: indexPath)
            header.preservesSuperviewLayoutMargins = true
            guard let header = header as? MusicNPNowPlayingQueueHeaderView else { return header }
            header.title = String(localized: "Queue")
            header.playSource = nil
            configureHeader(header, sectionType: .queue)
            return header
        case .upNext:
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: MusicNPNowPlayingQueueHeaderView.reuseIdentifier, for: indexPath)
            header.preservesSuperviewLayoutMargins = true
            guard let header = header as? MusicNPNowPlayingQueueHeaderView else { return header }
            if !MusicNPNowPlayingQueueViewControllerValues.queueFAIsEnabled {
                header.title = String(localized: "Playing Next (Queue Header)", defaultValue: "Playing Next")
                return header
            }
            configureHeader(header, sectionType: .upNext)
            return header
        case .autoPlay:
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: MusicNPNowPlayingAutoPlayHeaderView.reuseIdentifier, for: indexPath)
            header.preservesSuperviewLayoutMargins = true
            return header
        case .controls:
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: MusicNPNowPlayingQueueControlsView.reuseIdentifier, for: indexPath)
            header.insetsLayoutMarginsFromSafeArea = false
            header.preservesSuperviewLayoutMargins = true
            if let controls = header as? MusicNPNowPlayingQueueControlsView {
                configureControls(controls)
            }
            return header
        }
    }

    // 0x1002dda74
    func configureHeader(_ header: MusicNPNowPlayingQueueHeaderView, sectionType: MusicNPNowPlayingQueueSectionType) {
        guard let player = _playerResponse else {
            header.playSource = nil
            return
        }
        let showsButtons: Bool
        if sectionType == .upNext {
            header.title = String(localized: "Continue Playing")
            header.playSource = MusicNPQueueSources.shared.makePlaySource()
            header.clearButton.isHidden = true
            showsButtons = false
        } else {
            header.clearButton.isHidden = false
            header.clearButtonAction = { [weak self] in
                self?.presentClearQueueAlert()
            }
            showsButtons = MusicNPNowPlayingQueueViewControllerValues.FUN_10069c590(traitCollection[MusicNPLayoutTypeTrait.self])
        }
        header.autoplayButton.isHidden = !showsButtons
        header.transitionButton.isHidden = !showsButtons
        header.buttonsStackViewTrailingConstraint?.constant = showsButtons ? 0 : (header.clearButton.configuration?.contentInsets.trailing ?? 0)
        header.autoPlayButtonState = 2
        header.autoplayButton.setNeedsUpdateConfiguration()
        header.transitionsButtonState = 2
        header.transitionButton.setNeedsUpdateConfiguration()
        _ = player
    }

    // 0x1002de5b4
    func presentClearQueueAlert() {
        guard let player = _playerResponse, player.queuePosition + 1 < player.queue.count else { return }
        let alert = UIAlertController(title: nil, message: String(localized: "Are you sure you want to clear your queue?"), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: String(localized: "Clear Queue"), style: .destructive) { [weak self] _ in
            guard let player = self?._playerResponse else { return }
            while player.queuePosition + 1 < player.queue.count {
                player.removeFromUpNext(at: 0)
            }
        })
        alert.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        present(alert, animated: true)
    }

    // 0x1002def48
    func configureControls(_ controls: MusicNPNowPlayingQueueControlsView) {
        guard let player = _playerResponse else {
            if controls.autoPlayState != 2 {
                controls.autoPlayState = 2
                controls.autoPlayButton.setNeedsUpdateConfiguration()
            }
            if controls.shuffleType != nil {
                controls.shuffleType = nil
                controls.shuffleButton.setNeedsUpdateConfiguration()
            }
            if controls.repeatType != nil {
                controls.repeatType = nil
                controls.repeatButton.setNeedsUpdateConfiguration()
            }
            if controls.transitionsActive != 2 {
                controls.transitionsActive = 2
                controls.transitionsButton.setNeedsUpdateConfiguration()
            }
            return
        }
        if traitCollection[MusicNPMotionBackgroundTrait.self] {
            controls.backgroundColor = .clear
            controls.contentView.layer.compositingFilter = "plusL"
        } else {
            controls.backgroundColor = .systemBackground
            controls.contentView.layer.compositingFilter = nil
        }
        let shuffleType = player.isShuffled ? 1 : 0
        if controls.shuffleType != shuffleType {
            controls.shuffleType = shuffleType
            controls.shuffleButton.setNeedsUpdateConfiguration()
        }
        let repeatType: Int
        switch player.repeatMode {
        case .off: repeatType = 0
        case .one: repeatType = 1
        case .all: repeatType = 2
        }
        if controls.repeatType != repeatType {
            controls.repeatType = repeatType
            controls.repeatButton.setNeedsUpdateConfiguration()
        }
        if controls.autoPlayState != 2 {
            controls.autoPlayState = 2
            controls.autoPlayButton.setNeedsUpdateConfiguration()
        }
        if controls.transitionsActive != 2 {
            controls.transitionsActive = 2
            controls.transitionsButton.setNeedsUpdateConfiguration()
        }
        // 0x1002df840
        controls.shuffleButtonAction = { [weak self] in
            self?._playerResponse?.toggleShuffle()
        }
        // 0x1002dfa30
        controls.repeatButtonAction = { [weak self] in
            guard let player = self?._playerResponse else { return }
            let supportedRepeatTypes: [PlaybackCoordinator.RepeatMode] = [.off, .all, .one]
            let index = supportedRepeatTypes.firstIndex(of: player.repeatMode).map { ($0 + 1) % supportedRepeatTypes.count } ?? 0
            player.setRepeatMode(supportedRepeatTypes[index])
        }
        controls.autoPlayButtonAction = nil
        controls.transitionsButtonAction = nil
    }

    // 0x1002fcea8
    func updateVisibleSupplementaryViews() {
        for view in collectionView.visibleSupplementaryViews(ofKind: _UICollectionViewListLayoutElementKindSectionHeader) {
            if let controls = view as? MusicNPNowPlayingQueueControlsView {
                configureControls(controls)
            }
        }
    }

    func applySnapshot(queue: [MediaItem], position: Int) {
        guard !updateContext.isUpdating, !collectionView.hasInteractiveMovement else {
            updateContext.pendingQueue = queue
            return
        }
        // 0x1002e70b4
        var snapshot = NSDiffableDataSourceSnapshot<MusicNPNowPlayingQueueSectionType, MusicNPNowPlayingQueueSnapshotIdentifier>()
        let history = delegate?.historyItems ?? Array(queue.prefix(max(0, min(position, queue.count))))
        _historyResponse = history
        snapshot.appendSections([.history])
        snapshot.appendItems(history.enumerated().map { .playlistEntry(identifier: $0.element.id, position: $0.offset) }, toSection: .history)
        if wantsPlayingItemHeader {
            snapshot.appendSections([.playing])
        }
        if MusicNPNowPlayingQueueViewControllerValues.queueFAIsEnabled, wantsPlayingItemHeader || UITraitCollection.current.userInterfaceIdiom.rawValue == 6 {
            snapshot.appendSections([.controls])
        }
        snapshot.appendSections([.upNext])
        let upNextStart = min(position + 1, queue.count)
        snapshot.appendItems((upNextStart..<queue.count).map { .playerResponseItem(indexPath: IndexPath(item: $0, section: 0)) }, toSection: .upNext)
        needsEmptyState = upNextStart >= queue.count
        dataSource?.apply(snapshot, animatingDifferences: didAppearOnce)
        updateVisibleSupplementaryViews()
    }

    // 0x1004518c8
    func model(for identifier: MusicNPNowPlayingQueueSnapshotIdentifier) -> MediaItem? {
        switch identifier {
        case .repeating, .remainingSongs, .add:
            return nil
        case let .playlistEntry(_, position):
            guard let history = _historyResponse, history.indices.contains(position) else { return nil }
            return history[position]
        case let .playerResponseItem(indexPath):
            guard let queue = _playerResponse?.queue, queue.indices.contains(indexPath.item) else { return nil }
            return queue[indexPath.item]
        }
    }

    // 0x1002d47a0
    func sectionDidChange(from oldSection: UInt8) {
        guard oldSection != currentSection, currentSection == 0, didAppearOnce, let delegate else { return }
        delegate.queueSectionDidChange(4, animated: true)
    }

    // 0x1002ee974
    func playItem(at indexPath: IndexPath, completion: (Bool) -> Void) {
        guard let identifier = dataSource?.itemIdentifier(for: indexPath), let item = model(for: identifier) else {
            completion(false)
            return
        }
        StartPlayback.album([item], shuffled: false)
        completion(true)
    }

    private func scrollToUpNext(animated: Bool) {
        let oldSection = currentSection
        collectionView.setContentOffset(CGPoint(x: 0, y: upNextSectionMinY), animated: animated)
        currentSection = 3
        sectionDidChange(from: oldSection)
    }

    // 0x1002efb04
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let player = _playerResponse, let dataSource else { return }
        guard let identifier = dataSource.itemIdentifier(for: indexPath) else { return }
        if case .add = identifier {
            let tracks = dataSource.snapshot(for: .upNext).items.compactMap { model(for: $0) }
            delegate?.presentMusicPicker(with: tracks, playerResponse: player)
            return
        }
        let sections = dataSource.snapshot().sectionIdentifiers
        guard sections.indices.contains(indexPath.section) else { return }
        let section = sections[indexPath.section].rawValue
        if section == 0 {
            playItem(at: indexPath) { played in
                if played { scrollToUpNext(animated: true) }
            }
        } else if (2...4).contains(section) {
            guard case let .playerResponseItem(itemIndexPath) = identifier else { return }
            player.playAtQueueIndex(itemIndexPath.item)
            scrollToUpNext(animated: false)
        }
    }

    // 0x1002e5fd8
    func canMoveItem(at indexPath: IndexPath) -> Bool {
        guard let dataSource else { return false }
        let sections = dataSource.snapshot().sectionIdentifiers
        guard sections.indices.contains(indexPath.section) else { return false }
        return sections[indexPath.section] == .upNext || sections[indexPath.section] == .queue
    }

    // 0x1002ef80c
    func collectionView(_ collectionView: UICollectionView, targetIndexPathForMoveOfItemFromOriginalIndexPath originalIndexPath: IndexPath, atCurrentIndexPath currentIndexPath: IndexPath, toProposedIndexPath proposedIndexPath: IndexPath) -> IndexPath {
        limitedMoveTarget(original: originalIndexPath, proposed: proposedIndexPath)
    }

    // 0x1002e642c
    func moveItem(from source: IndexPath, to destination: IndexPath) {
        guard let player = _playerResponse, canMoveItem(at: source), canMoveItem(at: destination) else { return }
        updateContext.isUpdating = true
        player.moveUpNext(from: source.item, to: destination.item)
        updateContext.isUpdating = false
        let completions = updateContext.pendingCompletions
        updateContext.pendingCompletions = []
        completions.forEach { $0() }
        if updateContext.pendingQueue != nil {
            updateContext.pendingQueue = nil
            collectionView.interactiveMovementCompletionHandlers.append { [weak self, weak player] in
                guard let self, let player else { return }
                self.applySnapshot(queue: player.queue, position: player.queuePosition)
            }
        }
    }

    func removeItem(at indexPath: IndexPath) {
        guard let player = _playerResponse, canMoveItem(at: indexPath) else { return }
        player.removeFromUpNext(at: indexPath.item)
    }

    func sectionIndex(forKind kind: Int) -> Int? {
        guard let dataSource else { return nil }
        return dataSource.snapshot().sectionIdentifiers.firstIndex { Int($0.rawValue) == kind }
    }
}
