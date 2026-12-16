import UIKit
import Combine

@MainActor
protocol MusicNPNowPlayingQueueSource: AnyObject {
    var historyItems: [MediaItem] { get }
    func presentMusicPicker(with tracks: [MediaItem], playerResponse: PlaybackCoordinator)
    func queueSectionDidChange(_ kind: Int, animated: Bool)
}

enum MusicNPNowPlayingQueueSection: UInt8, Hashable, Sendable {
    case history = 0
    case playingItem = 1
    case upNext = 2
    case upNextContinued = 3
    case autoPlay = 4
    case controls = 5
}

enum MusicNPNowPlayingQueueSnapshotIdentifier: Hashable, Sendable {
    case lazy(MediaItem, position: Int)
    case contentItem(String, position: Int)
    case control(UInt8)
    case repeatItem(UInt8)
    case any

    // 0x100455014
    static func matches(_ lhs: Self, _ rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.any, _), (_, .any):
            return true
        case let (.lazy(a, pa), .lazy(b, pb)):
            return a.id == b.id && pa == pb
        case let (.contentItem(a, pa), .contentItem(b, pb)):
            return a == b && pa == pb
        case let (.control(a), .control(b)):
            return a == b
        case let (.repeatItem(a), .repeatItem(b)):
            return a == b
        default:
            return false
        }
    }
}

struct MusicNPNowPlayingQueueUpdateContext {
    var isUpdating = false
    var pendingQueue: [MediaItem]?
    var pendingCompletions: [() -> Void] = []
}

@MainActor
final class MusicNPNowPlayingQueueDataSource: UICollectionViewDiffableDataSource<MusicNPNowPlayingQueueSection, MusicNPNowPlayingQueueSnapshotIdentifier> {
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
    var shouldRecognizePanGestureBlock: ((UIPanGestureRecognizer) -> Bool)?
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

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if let pan = gestureRecognizer as? UIPanGestureRecognizer, let block = shouldRecognizePanGestureBlock {
            return block(pan)
        }
        return super.gestureRecognizerShouldBegin(gestureRecognizer)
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
final class MusicNPNowPlayingQueueViewController: UIViewController, UICollectionViewDelegate, MusicNPQueueLayoutSectionSource {
    static let hasSeenSharedListeningQueueItemRemoveAlertKey = "AMRMusicNPHasSeenSharedListeningQueueItemRemoveAlert"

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
        let layout = MusicNPNowPlayingQueueCompositionalLayout(sectionProvider: { [weak self] section, environment in
            self?.layoutSection(at: section, environment: environment)
        })
        let view = MusicNPNowPlayingQueueCollectionView(frame: .zero, collectionViewLayout: layout)
        view.register(MusicNPNowPlayingQueueCell.self, forCellWithReuseIdentifier: MusicNPNowPlayingQueueCell.reuseIdentifier)
        view.accessibilityIdentifier = "NowPlaying.Queue"
        view.backgroundColor = .clear
        view.contentInsetAdjustmentBehavior = .never
        view.layer.allowsGroupBlending = false
        return view
    }

    private func layoutSection(at index: Int, environment: any NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection? {
        var configuration = UICollectionLayoutListConfiguration(appearance: .plain)
        configuration.backgroundColor = .clear
        configuration.showsSeparators = false
        return NSCollectionLayoutSection.list(using: configuration, layoutEnvironment: environment)
    }

    // 0x1002d5c7c
    override func viewDidLoad() {
        super.viewDidLoad()
        view.layer.allowsGroupBlending = false
        view.layer.allowsGroupOpacity = false
        wantsPlayingItemHeader = traitCollection.userInterfaceIdiom != .vision
        let collectionView = self.collectionView
        collectionView.delegate = self
        collectionView.remembersLastFocusedIndexPath = true
        collectionView.frame = view.bounds
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(collectionView)
        view.viewRespectsSystemMinimumLayoutMargins = false
        view.insetsLayoutMarginsFromSafeArea = false
        collectionView.shouldRecognizePanGestureBlock = { [weak self] _ in
            self?.updateContext.isUpdating != true
        }
        collectionView.interactiveMovementDidBeginBlock = { [weak self] in
            self?.feedbackGenerator.prepare()
        }
        makeDataSource()
        (collectionView.collectionViewLayout as? MusicNPNowPlayingQueueCompositionalLayout)?.dataSource = self
        let dragDrop = MusicNPCollectionViewDragDropController(collectionView: collectionView)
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
        playerResponseSubscription = _playerResponse.map { player in
            player.$queue.combineLatest(player.$queuePosition)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] queue, position in
                    self?.applySnapshot(queue: queue, position: position)
                }
        }
    }

    // 0x1002e5220
    private func makeDataSource() {
        let dataSource = MusicNPNowPlayingQueueDataSource(collectionView: collectionView) { [weak self] collectionView, indexPath, identifier in
            self?.cell(for: collectionView, at: indexPath, identifier: identifier)
        }
        dataSource.supplementaryViewProvider = { [weak self] collectionView, kind, indexPath in
            self?.supplementaryView(for: collectionView, kind: kind, at: indexPath)
        }
        dataSource.canMoveItemHandler = { [weak self] indexPath in
            self?.canMoveItem(at: indexPath) ?? false
        }
        dataSource.moveItemHandler = { [weak self] source, destination in
            self?.moveItem(from: source, to: destination)
        }
        self.dataSource = dataSource
    }

    private func cell(for collectionView: UICollectionView, at indexPath: IndexPath, identifier: MusicNPNowPlayingQueueSnapshotIdentifier) -> UICollectionViewCell? {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: MusicNPNowPlayingQueueCell.reuseIdentifier, for: indexPath)
        if let queueCell = cell as? MusicNPNowPlayingQueueCell, let song = model(for: identifier) {
            queueCell.configure(with: song)
        }
        return cell
    }

    private func supplementaryView(for collectionView: UICollectionView, kind: String, at indexPath: IndexPath) -> UICollectionReusableView? {
        nil
    }

    func applySnapshot(queue: [MediaItem], position: Int) {
        guard !updateContext.isUpdating, !collectionView.hasInteractiveMovement else {
            updateContext.pendingQueue = queue
            return
        }
        var snapshot = NSDiffableDataSourceSnapshot<MusicNPNowPlayingQueueSection, MusicNPNowPlayingQueueSnapshotIdentifier>()
        let history = delegate?.historyItems ?? Array(queue.prefix(max(0, min(position, queue.count))))
        _historyResponse = history
        snapshot.appendSections([.history])
        snapshot.appendItems(history.enumerated().map { .lazy($0.element, position: $0.offset) }, toSection: .history)
        snapshot.appendSections([.playingItem])
        if queue.indices.contains(position) {
            snapshot.appendItems([.contentItem(queue[position].id, position: position)], toSection: .playingItem)
        }
        snapshot.appendSections([.upNext])
        let upNextStart = min(position + 1, queue.count)
        snapshot.appendItems((upNextStart..<queue.count).map { .contentItem(queue[$0].id, position: $0) }, toSection: .upNext)
        needsEmptyState = upNextStart >= queue.count
        dataSource?.apply(snapshot, animatingDifferences: didAppearOnce)
    }

    // 0x1004518c8
    func model(for identifier: MusicNPNowPlayingQueueSnapshotIdentifier) -> MediaItem? {
        switch identifier {
        case .control, .repeatItem, .any:
            return nil
        case let .lazy(item, _):
            return item
        case let .contentItem(_, position):
            guard let queue = _playerResponse?.queue, queue.indices.contains(position) else { return nil }
            return queue[position]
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
        if MusicNPNowPlayingQueueSnapshotIdentifier.matches(identifier, .any), case .control = identifier {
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
            guard case let .contentItem(_, position) = identifier else { return }
            player.playAtQueueIndex(position)
            scrollToUpNext(animated: false)
        }
    }

    func canMoveItem(at indexPath: IndexPath) -> Bool {
        guard let dataSource else { return false }
        let sections = dataSource.snapshot().sectionIdentifiers
        guard sections.indices.contains(indexPath.section) else { return false }
        return sections[indexPath.section] == .upNext
    }

    func moveItem(from source: IndexPath, to destination: IndexPath) {
        guard let player = _playerResponse, canMoveItem(at: source), canMoveItem(at: destination) else { return }
        updateContext.isUpdating = true
        player.moveUpNext(from: source.item, to: destination.item)
        updateContext.isUpdating = false
        let completions = updateContext.pendingCompletions
        updateContext.pendingCompletions = []
        completions.forEach { $0() }
        if let pending = updateContext.pendingQueue {
            updateContext.pendingQueue = nil
            collectionView.interactiveMovementCompletionHandlers.append { [weak self, weak player] in
                guard let self, let player else { return }
                self.applySnapshot(queue: pending.isEmpty ? player.queue : player.queue, position: player.queuePosition)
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
