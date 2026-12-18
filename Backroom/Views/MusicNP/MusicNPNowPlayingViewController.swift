import Combine
import os
import UIKit

@MainActor
protocol MusicNPNowPlayingViewControllerSource: AnyObject {
    var nowPlayingPublisher: AnyPublisher<PlaybackCoordinator?, Never> { get }
    func makeAnimatedBackgroundView() -> UIView
    func preference(forKey key: Int) -> Any?
    func setPreference(_ value: Any, forKey key: Int)
    var lyricsOnByDefaultDisabled: Bool { get }
    func isFeatureEnabled(_ id: Int) -> Bool
    func isPlayingItemEligible(_ nowPlaying: PlaybackCoordinator) -> Bool
    func isLiveContent(_ item: MediaItem) -> Bool
    func isSongFlagged(_ item: MediaItem) -> Bool
    func isQueueDestinationRequested(_ nowPlaying: PlaybackCoordinator?) -> Bool
    var mobileiPodQueueFlag: Bool { get }
    func presentedControllerSkipsMotionUpdate(_ presented: UIViewController) -> Bool
    func keyframeDataTag(_ data: MusicNPMotionData) -> Int?
    var dismissalNotificationName: Notification.Name { get }
    var screenTraitCollectionNotificationName: Notification.Name { get }
    var windowEventNotificationName: Notification.Name { get }
    var supportsHighFrameRateLyricsBackground: Bool { get }
    func setBackdropAudioAnalyzer(_ enabled: Bool, in animatedBackgroundView: UIView)
}

final class MusicNPArtworkCachingReference {}

final class MusicNPLyricsSharingActivityViewController: UIActivityViewController {}

@MainActor
final class MusicNPNotificationObserver {
    private var token: NSObjectProtocol?

    init(name: Notification.Name, object: AnyObject?, dispatchOnMainThread: Bool, usesLocalNotificationCenter: Bool, handler: @escaping @MainActor (Notification) -> Void) {
        token = NotificationCenter.default.addObserver(forName: name, object: object, queue: dispatchOnMainThread ? .main : nil) { notification in
            nonisolated(unsafe) let notification = notification
            MainActor.assumeIsolated { handler(notification) }
        }
    }

    isolated deinit {
        if let token { NotificationCenter.default.removeObserver(token) }
    }
}

@MainActor
final class MusicNPNowPlayingViewController: UIViewController {
    enum Mode {
        case queue(MusicNPNowPlayingViewControllerQueueModeData)
        case lyrics(ModeData)
        case regular
    }

    enum Destination {
        case currentItem, lyrics, queue, sharing, sharePlayTogether
    }

    typealias LayoutType = MusicNPLayoutType
    typealias AnimationData = MusicNPNowPlayingViewControllerAnimationData

    struct ModeData {
        var viewController: UIViewController
        var containerView: UIView
        var constraints: [NSLayoutConstraint]
    }

    static weak var source: (any MusicNPNowPlayingViewControllerSource)?
    static let logger = Logger(subsystem: "Backroom", category: "MusicNP")

    var initialArtworkImage: UIImage?
    var nowPlaying: PlaybackCoordinator?
    var controlsViewController: MusicNPMusicNowPlayingControlsViewController?
    var playActivityFeature: String = ""
    var animationData: AnimationData?
    var isAnimatingDismissal = false
    var artworkViewMask: MusicNPArtworkSmartTransitionMask?
    var shouldShowSmartTransition = false
    var isInTransition = false
    var needsUpdateArtworkTransitionData = false
    var artworkTransitionData: MusicNPArtworkTransitionData = .initial
    var didReceiveDonatedArtwork = false
    var outgoingArtwork: UIView?
    var morphingMotionArtworkContainer: MusicNPMorphingMotionArtworkContainer?
    var morphingMotionArtwork: MusicNPMorphingMotionArtwork?
    let morphingMotionLayoutGuide = UILayoutGuide()
    var motionArtworkManager: MusicNPMotionArtworkManager?
    var videoArtworksObserver: AnyCancellable?
    var motionKeyframeObserver: AnyCancellable?
    var observedMotionData: MusicNPMotionData?
    var currentMotionData: MusicNPMotionData?
    var previousMotionVideoArtwork: MusicNPVideoArtwork?
    var previousMotionBackgroundDataWasReady = false
    var invertColorsStatusDidChangeObserver: MusicNPNotificationObserver?
    var shouldShowMotionBackground = false
    var morphingMotionLayoutGuideDynamicConstraints: [NSLayoutConstraint] = []
    var morphingMotionLayoutGuideFullScreenConstraints: [NSLayoutConstraint] = []
    var morphingMotionContainerViewConstraints: [NSLayoutConstraint] = []
    var viewSupportsMotionBackground = true
    var didViewAppear = false
    var isViewTransitioning = false
    var viewTransitionCompletions: [() -> Void] = []
    var nowPlayingRequestingID: String = ""
    var didAppearOnce = false
    var mode: Mode = .regular
    var layoutType: LayoutType = .compact
    var finalSize: CGSize?
    var playingItem: MediaItem?

    // 0x1006a984c
    lazy var backgroundView: UIView = UIView()

    // 0x1006a4858
    lazy var animatedBackgroundViewContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // 0x10069ca20
    lazy var animatedBackgroundView: MusicNPLyricsBackgroundView = {
        let view = MusicNPLyricsBackgroundView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    var containerView: UIView?
    var availableMotionData: [MusicNPEditorialVideoArtworkFlavor: MusicNPMotionData] = [:]
    var availableMotionDataObserver: AnyCancellable?
    var nowPlayingSubscription: AnyCancellable?
    var windowEventNotificationObserver: MusicNPNotificationObserver?
    var shouldIgnoreFullscreenTimer = false
    var lyricsFullScreenTimer: Timer?
    var presentLyricsTimer: Timer?
    var backgroundObserver: MusicNPNotificationObserver?
    var didActivateObserver: MusicNPNotificationObserver?
    var screenTraitCollectionObserver: MusicNPNotificationObserver?
    var dismissalObserver: MusicNPNotificationObserver?
    var artworkCachingReference = MusicNPArtworkCachingReference()
    var previousFrame: CGRect = .zero
    var timeLabel: UILabel?

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    // 0x1006c6848
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x1006a762c
    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // 0x1006c7fcc
    @objc nonisolated func environmentMonitorDidChangeThermalLevel(_ notification: Notification) {
        Task { @MainActor [weak self] in
            guard let self, self.isViewLoaded else { return }
            self.updateBackdropPause(animated: false)
        }
    }

    // 0x1006a7a28
    override func viewDidLoad() {
        super.viewDidLoad()
        let source = Self.source
        nowPlayingSubscription = source?.nowPlayingPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] value in
                MainActor.assumeIsolated { self?.nowPlayingDidUpdate(value) }
            }
        if source == nil { nowPlayingDidUpdate(MusicNPSession.shared.player) }
        view.clipsToBounds = true
        backgroundView.frame = view.bounds
        backgroundView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(backgroundView)
        let controls = MusicNPMusicNowPlayingControlsViewController(setupSource: MusicNPSources.controls)
        controlsViewController = controls
        if needsUpdateArtworkTransitionData {
            updateArtworkTransitionData()
            needsUpdateArtworkTransitionData = false
        }
        if let finalSize {
            controls.view.frame = CGRect(origin: .zero, size: finalSize)
        } else {
            controls.view.frame = view.bounds
            controls.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        }
        controls.delegate = self
        controls.volumeSlider?.volumeChangeHandler = { [weak self] in self?.volumeDidChange() }
        controls.nowPlaying = nowPlaying
        controls.willMove(toParent: self)
        addChild(controls)
        controls.didMove(toParent: self)
        controls.view.insertSubview(animatedBackgroundViewContainer, at: 0)
        animatedBackgroundViewContainer.addSubview(animatedBackgroundView)
        controls.timeControl?.scrubbingDidChangeHandler = { [weak self] isScrubbing in self?.scrubbingDidChange(isScrubbing) }
        controls.timeControl?.timeDidChangeHandler = { [weak self] time, tracking in self?.timeDidChange(time, tracking: tracking) }

        if (source?.preference(forKey: 2) as? Bool) != true {
            if source?.lyricsOnByDefaultDisabled == true {
                Self.logger.log("NowPlayingViewController: lyricsOnByDefaultDisabled bag key is true, not migrating")
            } else {
                source?.setPreference(2, forKey: 0)
                source?.setPreference(true, forKey: 2)
                Self.logger.log("NowPlayingViewController: making migration to lyrics on by default")
            }
        }

        let container: UIView
        if let finalSize {
            container = UIView(frame: CGRect(origin: .zero, size: finalSize))
        } else {
            container = UIView(frame: view.bounds)
            container.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        }
        view.addSubview(container)
        container.addSubview(controls.view)
        containerView = container
        view.addLayoutGuide(morphingMotionLayoutGuide)

        if source?.isFeatureEnabled(13) == true {
            controls.splaweArtworkView.onActiveStateChanged = { [weak self] in self?.splaweArtworkActiveStateDidChange() }
        }

        backgroundObserver = MusicNPNotificationObserver(name: UIScene.didEnterBackgroundNotification, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] notification in
            self?.sceneDidEnterBackground(notification)
        }
        didActivateObserver = MusicNPNotificationObserver(name: UIScene.didActivateNotification, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] notification in
            self?.sceneDidActivate(notification)
        }
        if let source {
            dismissalObserver = MusicNPNotificationObserver(name: source.dismissalNotificationName, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] notification in
                self?.presentationDidDismiss(notification)
            }
            screenTraitCollectionObserver = MusicNPNotificationObserver(name: source.screenTraitCollectionNotificationName, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] _ in
                self?.screenTraitCollectionDidChange()
            }
        }

        NSLayoutConstraint.activate([
            animatedBackgroundView.leadingAnchor.constraint(equalTo: controls.view.leadingAnchor),
            animatedBackgroundView.trailingAnchor.constraint(equalTo: controls.view.trailingAnchor),
            animatedBackgroundView.topAnchor.constraint(equalTo: controls.view.topAnchor),
            animatedBackgroundView.bottomAnchor.constraint(equalTo: controls.view.bottomAnchor),
            animatedBackgroundViewContainer.leadingAnchor.constraint(equalTo: controls.view.leadingAnchor),
            animatedBackgroundViewContainer.trailingAnchor.constraint(equalTo: controls.view.trailingAnchor),
            animatedBackgroundViewContainer.topAnchor.constraint(equalTo: controls.view.topAnchor),
            animatedBackgroundViewContainer.bottomAnchor.constraint(equalTo: controls.view.bottomAnchor),
        ])

        var opensQueue = false
        if source?.isFeatureEnabled(7) != true, source?.mobileiPodQueueFlag == true {
            opensQueue = source?.isQueueDestinationRequested(nowPlaying) ?? false
        }
        var presented = false
        if let nowPlaying, let item = nowPlaying.currentTrack,
           source?.isPlayingItemEligible(nowPlaying) == true,
           source?.isLiveContent(item) != true,
           savedPanelPreference() == 1 || opensQueue {
            presented = true
            if let playingItem, source?.isSongFlagged(playingItem) == true {
                source?.setPreference(0, forKey: 0)
            } else {
                presentQueue(size: view.bounds.size, animated: false, persistsPreference: opensQueue)
                controls.queueButton?.isSelected = true
                controls.lyricsButton?.isSelected = false
                MusicNPLyricsPanelHooks.source?.controlsRefreshQueueButton()
                MusicNPLyricsPanelHooks.source?.controlsRefreshLyricsButton()
                MusicNPLyricsPanelHooks.source?.controlsRefreshButtonRow()
            }
        }
        if !presented, savedPanelPreference() == 2 {
            _ = presentLyrics(animated: false)
            controls.lyricsButton?.isSelected = true
            controls.queueButton?.isSelected = false
            MusicNPLyricsPanelHooks.source?.controlsRefreshQueueButton()
            MusicNPLyricsPanelHooks.source?.controlsRefreshButtonRow()
            MusicNPLyricsPanelHooks.source?.controlsRefreshLyricsButton()
        }

        updateBackground(height: Double(view.bounds.height), animated: false)
        animateMotionBackground(duration: 0)
        if let morphingMotionArtworkContainer {
            let state = MusicNPMorphingMotionArtworkState()
            state.showsPlainMotion = !shouldShowMotionBackground
            state.corner = shouldShowMotionBackground ? nil : .large
            state.isMusicPlaying = nowPlaying?.isPlaying ?? false
            state.isMotionPlaying = true
            state.size = nil
            state.shrinkFactor = 1
            morphingMotionArtworkContainer.state = state
        }
        if controls.motionArtworkAllowsSquareMotion() {
            updateMotionKeyframeObservation()
        }

        NotificationCenter.default.addObserver(self, selector: #selector(environmentMonitorDidChangeThermalLevel(_:)), name: ProcessInfo.thermalStateDidChangeNotification, object: nil)

        registerForTraitChanges([UITraitAccessibilityContrast.self]) { (self: MusicNPNowPlayingViewController, _: UITraitCollection) in
            if Self.source?.isFeatureEnabled(13) == true {
                self.updateMotionBackground(true, false, returnIfAnimated: false)
            } else {
                self.animateMotionBackground(duration: 0)
            }
        }

        invertColorsStatusDidChangeObserver = MusicNPNotificationObserver(name: UIAccessibility.invertColorsStatusDidChangeNotification, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] _ in
            self?.invertColorsStatusDidChange()
        }
    }

    // 0x1006aeec0
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let presented = presentedViewController, Self.source?.presentedControllerSkipsMotionUpdate(presented) == true {
            return
        }
        guard let currentMotionData else { return }
        if !motionDataFits(currentMotionData, size: view.bounds.size) {
            guard let tag = Self.source?.keyframeDataTag(currentMotionData), tag != 1 else { return }
        }
        updateMotionBackground(false, false, returnIfAnimated: false)
    }

    // 0x1006af1c8
    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        let skips = presentedViewController.map { Self.source?.presentedControllerSkipsMotionUpdate($0) == true } ?? false
        if !skips, !didViewAppear {
            updateMotionBackground(true, true, returnIfAnimated: false)
        }
        guard let controlsViewController else { return }
        if morphingMotionLayoutGuideDynamicConstraints.isEmpty {
            NSLayoutConstraint.deactivate(morphingMotionLayoutGuideDynamicConstraints)
            let target = controlsViewController.artworkLayoutGuide
            morphingMotionLayoutGuideDynamicConstraints = [
                morphingMotionLayoutGuide.centerXAnchor.constraint(equalTo: target.centerXAnchor),
                morphingMotionLayoutGuide.centerYAnchor.constraint(equalTo: target.centerYAnchor),
                morphingMotionLayoutGuide.widthAnchor.constraint(equalTo: target.widthAnchor),
                morphingMotionLayoutGuide.heightAnchor.constraint(equalTo: target.heightAnchor),
            ]
        }
        if morphingMotionLayoutGuideFullScreenConstraints.isEmpty {
            morphingMotionLayoutGuideFullScreenConstraints = [
                morphingMotionLayoutGuide.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                morphingMotionLayoutGuide.centerYAnchor.constraint(equalTo: view.centerYAnchor),
                morphingMotionLayoutGuide.widthAnchor.constraint(equalTo: view.widthAnchor),
                morphingMotionLayoutGuide.heightAnchor.constraint(equalTo: view.heightAnchor),
            ]
        }
        updateMorphingMotionLayoutGuideConstraints()
    }

    // 0x1006af73c
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        Self.logger.log("View did appear")
        didAppearOnce = true
        if finalSize != nil, let controlsViewController {
            controlsViewController.view.frame = view.bounds
            controlsViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            containerView?.frame = view.bounds
            containerView?.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        }
        startLyricsFullScreenTimer(interval: 4.0)
        guard let controls = controlsViewController else { return }
        controls.artworkDidChangeHandler = { [weak self] in self?.artworkDidChange() }
        if let artworkView = controls.artworkView {
            artworkView.artworkCachingReference = artworkCachingReference
            artworkView.updateCornerConfiguration()
        }
        controls.artworkView?.setNeedsLayout()
        if let source = Self.source {
            windowEventNotificationObserver = MusicNPNotificationObserver(name: source.windowEventNotificationName, object: view.window, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] _ in
                self?.windowEventDidOccur()
            }
            if source.supportsHighFrameRateLyricsBackground {
                Self.logger.log("Backdrop: Setting audioAnalyzer")
                source.setBackdropAudioAnalyzer(true, in: animatedBackgroundView)
            }
        }
        updateBackdropPause(animated: false)
        didViewAppear = true
    }

    // 0x1006b0138
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        Self.logger.log("View will disappear")
        Self.source?.setBackdropAudioAnalyzer(false, in: animatedBackgroundView)
        transitionCoordinator?.animate(alongsideTransition: nil) { context in
            self.disappearanceTransitionDidEnd(context)
        }
    }

    // 0x1006b0974
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        didViewAppear = false
        UIApplication.shared.isIdleTimerDisabled = false
        Self.logger.log("[NowPlayingViewController] viewDidDisappear isIdleTimerDisabled: false")
    }

    // 0x1006b1e54
    override func viewWillTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        guard let controls = controlsViewController, let artworkView = controls.artworkView else { return }
        if let currentMotionData, motionDataFits(currentMotionData, size: view.bounds.size), !shouldShowMotionBackground,
           (1...2).contains(controls.mode) {
            artworkView.squareMotionSizeTransitionWillBegin(mode: controls.mode)
        }
        let animator = UIViewPropertyAnimator(duration: coordinator.transitionDuration, curve: .linear) {
            Self.addSquareMotionSnapshotKeyframe(artworkView)
        }
        isViewTransitioning = true
        coordinator.animate(alongsideTransition: { _ in
            animator.startAnimation()
        }, completion: { [weak self] _ in
            self?.sizeTransitionDidEnd(artworkView)
        })
    }

    // 0x1006b24ec
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if !traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection),
           previousTraitCollection?.preferredContentSizeCategory == traitCollection.preferredContentSizeCategory {
            return
        }
        updateBackground(height: Double(view.bounds.height), animated: didAppearOnce)
    }

    // 0x1006a955c
    func nowPlayingDidUpdate(_ value: PlaybackCoordinator?) {
        if isAnimatingDismissal { return }
        if case .queue(let data) = mode, let queue = data.viewController as? MusicNPNowPlayingQueueViewController {
            let collectionView = queue.collectionView
            if collectionView.hasInteractiveMovement {
                collectionView.interactiveMovementCompletionHandlers.append { [weak self] in
                    self?.setNowPlaying(value)
                }
                return
            }
        }
        setNowPlaying(value)
    }

    // 0x1006a97f0
    func setNowPlaying(_ value: PlaybackCoordinator?) {
        let previousPlayingItem = playingItem
        let previousNextItem = nowPlaying.flatMap { Self.item(after: previousPlayingItem, in: $0) }
        nowPlaying = value
        nowPlayingDidChange(previousPlayingItem: previousPlayingItem, previousNextItem: previousNextItem)
    }

    // 0x10098f2a0
    static func item(after item: MediaItem?, in player: PlaybackCoordinator) -> MediaItem? {
        guard let item, let index = player.queue.firstIndex(where: { $0.id == item.id }), index + 1 < player.queue.count else { return nil }
        return player.queue[index + 1]
    }

    // Backroom glue: the player has no response state, so Backroom's own playback state gives the three values Apple reads (1 nothing, 2 playing, 3 paused)
    var nowPlayingState: Int {
        guard let nowPlaying, nowPlaying.currentTrack != nil else { return 1 }
        return nowPlaying.isPlaying ? 2 : 3
    }

    // 0x10069caa4
    func nowPlayingDidChange(previousPlayingItem: MediaItem?, previousNextItem: MediaItem?) {
        Self.logger.info("New playing response \(String(describing: self.nowPlaying?.currentTrack?.id), privacy: .private) with videoOutput \("nil", privacy: .public)")
        playingItem = nowPlaying?.currentTrack
        let wasInTransition = isInTransition
        isInTransition = false
        isInTransitionDidChange(from: wasInTransition)
        if !UIAccessibility.isReduceMotionEnabled {
            var itemChanged = false
            if let playingItem, previousPlayingItem != nil {
                itemChanged = playingItem.id != previousPlayingItem?.id
            }
            var matchesNextItem = itemChanged
            var reachesSmartTransition = true
            if UserDefaults.standard.bool(forKey: "ForceNowPlayingArtworkTransitionAnimation") {
                if let controls = controlsViewController {
                    if itemChanged { controls.removeSmartTransitionAnimation() }
                    if previousNextItem?.id == playingItem?.id {
                        matchesNextItem = true
                    } else {
                        updateArtworkTransitionData()
                        matchesNextItem = false
                    }
                }
            } else if !isInTransition {
                reachesSmartTransition = false
            }
            var showsSmartTransition = false
            if reachesSmartTransition, let controls = controlsViewController, controls.allowsMotion, matchesNextItem,
               let scene = view.window?.windowScene {
                showsSmartTransition = scene.activationState == .foregroundActive || scene.activationState == .foregroundInactive
            }
            let wasShowingSmartTransition = shouldShowSmartTransition
            shouldShowSmartTransition = showsSmartTransition
            shouldShowSmartTransitionDidChange(from: wasShowingSmartTransition)
            if !isInTransition, matchesNextItem || nowPlayingState == 4 {
                cancelArtworkTransitionAnimations()
            }
        }
        if let controls = controlsViewController {
            controls.nowPlaying = nowPlaying
            let previous: (any MusicNPPlayingItemChangeResponse)? = nowPlaying.flatMap { player in
                previousPlayingItem.map { MusicNPPreviousPlayingResponse(item: MusicNPControlsItem(track: $0, player: player)) }
            }
            controls.nowPlayingDidChange(from: previous, source: MusicNPSources.controls)
        }
        if case .lyrics(let data) = mode, let lyrics = data.viewController as? MusicNPMusicNowPlayingLyricsViewController {
            lyrics.nowPlaying = nowPlaying?.currentTrack
            MusicNPLyricsPanelHooks.source?.lyricsNowPlayingDidChange(lyrics)
            if nowPlayingState == 1 { setLyricsFullScreen(false) }
        }
        morphingMotionArtworkContainer?.state?.isMusicPlaying = nowPlayingState == 2
        if nowPlayingState != 2 {
            lyricsFullScreenTimer?.invalidate()
            lyricsFullScreenTimer = nil
        } else {
            startLyricsFullScreenTimer(interval: 4.0)
        }
        updateIdleTimer()
        updateBackground(height: Double(view.bounds.height), animated: didAppearOnce)
        updateBackdropPause(animated: false)
    }

    // 0x1006a0620
    func isInTransitionDidChange(from oldValue: Bool) {
        if isInTransition == oldValue { return }
        Self.logger.log("\(self.isInTransition ? "AutoMix transition is starting" : "Done", privacy: .public)")
        updateArtworkTransitionData()
    }

    // 0x1006a022c
    func shouldShowSmartTransitionDidChange(from oldValue: Bool) {
        if let controls = controlsViewController {
            controls.shouldShowSmartTransition = shouldShowSmartTransition
            if let artworkView = controls.artworkView {
                var pauses = false
                if shouldShowSmartTransition {
                    let data = artworkTransitionData.rawValue
                    pauses = (data & 0xff00) == 0x200 || (data & 0x100) == 0
                    if Self.source?.isFeatureEnabled(13) == true {
                        pauses = (data & 0xff00) == 0x200 || (data & 0xfe) != 2
                    }
                }
                artworkView.pauseArtworkUpdates = pauses
            }
        }
        if !oldValue, shouldShowSmartTransition {
            Self.logger.log("Starting smart transition artwork \(String(describing: self.artworkTransitionData.rawValue), privacy: .public)")
        }
    }

    // 0x10069da24
    func cancelArtworkTransitionAnimations() {
        guard artworkViewMask != nil || controlsViewController?.artworkViewMask != nil else { return }
        Self.logger.log("Cancelling artwork transition")
        outgoingArtwork?.removeFromSuperview()
        outgoingArtwork = nil
        artworkViewMask?.finish()
        controlsViewController?.removeSmartTransitionAnimation()
        controlsViewController?.reattachArtworkView()
        morphingMotionArtworkContainer?.layer.removeAnimation(forKey: "smartTransitionTransformAnimation")
    }

    // 0x10069e0b0
    func setLyricsFullScreen(_ fullScreen: Bool) {
        if case .lyrics(let data) = mode {
            guard let synced = (data.viewController as? MusicNPMusicNowPlayingLyricsViewController)?.syncedLyricsViewController else { return }
            if synced.isFullScreen == fullScreen { return }
            if layoutType.rawValue == 3 { return }
            if fullScreen, UIAccessibility.isVoiceOverRunning { return }
            synced.isFullScreen = fullScreen
        } else {
            return
        }
        controlsViewController?.setControlsHidden(fullScreen, animated: true)
        if fullScreen {
            lyricsFullScreenTimer?.invalidate()
            lyricsFullScreenTimer = nil
        } else {
            startLyricsFullScreenTimer(interval: 4.0)
        }
        updateIdleTimer()
    }

    // 0x10069e350
    func updateIdleTimer() {
        var disabled = false
        if nowPlayingState == 2, case .lyrics = mode { disabled = true }
        Self.logger.log("[NowPlayingViewController] idleTimerDisabled = \(disabled ? "yes" : "nay", privacy: .public)")
        UIApplication.shared.isIdleTimerDisabled = disabled
    }

    // 0x1006a98b8
    func volumeDidChange() {
        lyricsFullScreenTimer?.invalidate()
        lyricsFullScreenTimer = nil
        startLyricsFullScreenTimer(interval: 4.0)
    }

    // 0x1006b0034
    func windowEventDidOccur() {
        lyricsFullScreenTimer?.invalidate()
        lyricsFullScreenTimer = nil
        startLyricsFullScreenTimer(interval: 4.0)
    }

    // 0x1006a9968
    func scrubbingDidChange(_ isScrubbing: Bool) {
        guard let controls = controlsViewController else { return }
        controls.playingItemAudioTraitButton?.transform = isScrubbing ? MusicNPSliderView.Specs.expandedTransform : .identity
        controls.view.layoutIfNeeded()
    }

    // 0x1006a9b9c
    func timeDidChange(_ time: Double, tracking: Bool) {
        if !tracking {
            Task { @MainActor in await Self.jump(to: time) }
            return
        }
        guard case .lyrics(let data) = mode, playingItem != nil,
              let synced = (data.viewController as? MusicNPMusicNowPlayingLyricsViewController)?.syncedLyricsViewController else { return }
        synced.timingProvider = MusicNPScrubbingLyricsTiming(elapsedTime: time)
    }

    // 0x1006aa05c
    static func jump(to time: Double) async {
        MusicNPSession.shared.player?.seek(to: time)
    }

    // 0x1006aa3f8
    func sceneDidEnterBackground(_ notification: Notification) {
        guard let scene = notification.object as? UIWindowScene, scene == view.window?.windowScene else { return }
        Self.logger.log("Did Enter Background scene state: \(String(describing: scene.activationState), privacy: .public)")
        Self.source?.setBackdropAudioAnalyzer(false, in: animatedBackgroundView)
        lyricsFullScreenTimer?.invalidate()
        lyricsFullScreenTimer = nil
        updateBackdropPause(animated: false)
    }

    // 0x1006aa7e8
    func sceneDidActivate(_ notification: Notification) {
        guard let scene = notification.object as? UIWindowScene, scene == view.window?.windowScene else { return }
        Self.logger.log("Did Activate scene state: \(String(describing: scene.activationState), privacy: .public)")
        if let source = Self.source, source.supportsHighFrameRateLyricsBackground, scene.activationState != .background {
            Self.logger.log("Backdrop: Setting audioAnalyzer")
            source.setBackdropAudioAnalyzer(true, in: animatedBackgroundView)
        }
        startLyricsFullScreenTimer(interval: 4.0)
        updateBackdropPause(animated: false)
    }

    // 0x1006aad38
    func presentationDidDismiss(_ notification: Notification) {
        guard notification.object is MusicNPLyricsSharingActivityViewController else { return }
        let completedKey = PrivateSymbol.uiPresentationControllerDismissalTransitionDidEndCompletedKey.resolved({ $0.assumingMemoryBound(to: NSString.self).pointee as String }, absent: "UIPresentationControllerDismissalTransitionDidEndCompletedKey")
        guard (notification.userInfo?[completedKey] as? Bool) == true,
              case .lyrics = mode else { return }
        controlsViewController?.backdropView.isHidden = true
    }

    // 0x1006aaf70
    func screenTraitCollectionDidChange() {
        updateBackground(height: Double(view.bounds.height), animated: true)
    }

    // 0x1006aedb8
    func invertColorsStatusDidChange() {
        if Self.source?.isFeatureEnabled(13) == true {
            _ = updateMotionBackground(true, false, returnIfAnimated: false)
        } else {
            _ = animateMotionBackground(duration: 0, false, false, true)
        }
    }

    // 0x1006a21f4
    func splaweArtworkActiveStateDidChange() {
        guard Self.source?.isFeatureEnabled(13) == true else { return }
        var allowsSquareMotion = false
        if let controls = controlsViewController {
            allowsSquareMotion = controls.motionArtworkAllowsSquareMotion()
        }
        if case .queue(let data) = mode {
            data.bottomBackdropView.isEnabled = !allowsSquareMotion
        }
        if allowsSquareMotion {
            updateBackdropPause(animated: false)
        }
    }

    // 0x1006aff30
    func artworkDidChange() {
        updateBackgroundArtwork()
    }

    // 0x1006b0494
    func disappearanceTransitionDidEnd(_ context: any UIViewControllerTransitionCoordinatorContext) {
        guard didReceiveDonatedArtwork, !context.isCancelled else { return }
        if context.isAnimated, traitCollection.horizontalSizeClass != .regular { return }
    }

    // 0x1006b21cc
    static func addSquareMotionSnapshotKeyframe(_ artworkView: MusicNPNowPlayingContentView) {
        UIView.addKeyframe(withRelativeStartTime: 0.33, relativeDuration: 0.33) {
            artworkView.squareMotionSnapshot?.alpha = 0
        }
    }

    // 0x1006b22b4
    func sizeTransitionDidEnd(_ artworkView: MusicNPNowPlayingContentView) {
        isViewTransitioning = false
        let completions = viewTransitionCompletions
        for completion in completions { completion() }
        viewTransitionCompletions = []
        artworkView.squareMotionSizeTransitionDidEnd()
    }
}

extension MusicNPNowPlayingViewController: MusicNPPalettePresentationTransitioning {
    // 0x1006c5c88
    func prepareForPalettePresentationTransition(donationItems: [MusicNPPresentationDonationItem], animationController: MusicNPPalettePresentationAnimationController) {
        let isReversed = animationController.isReversed
        isAnimatingDismissal = isReversed
        controlsViewController!.isAnimatingDismissal = isReversed
        if Self.source?.isFeatureEnabled(13) == true {
            let splaweArtworkView = controlsViewController!.splaweArtworkView
            if Self.source?.isFeatureEnabled(13) == true, !UIAccessibility.isReduceMotionEnabled, !UIAccessibility.isInvertColorsEnabled,
               splaweArtworkView.traitCollection.accessibilityContrast != .high, splaweArtworkView.state.allowsMotion, currentMotionData != nil {
                let splaweArtworkView = controlsViewController!.splaweArtworkView
                if isReversed {
                    splaweArtworkView.alpha = 0
                    controlsViewController!.artworkView?.alpha = 1
                    controlsViewController!.artworkView?.artworkView.alpha = 1
                    controlsViewController!.artworkView?.isHidden = false
                } else {
                    for item in donationItems {
                        item.view.alpha = 0
                    }
                }
            }
        }
        if isReversed {
            controlsViewController?.backdropView.isHidden = true
            cancelArtworkTransitionAnimations()
        }
        if case .regular = mode {
            let mainContainerView = controlsViewController!.mainContainerView
            mainContainerView.layer.allowsGroupOpacity = false
            mainContainerView.alpha = isReversed ? 1 : 0
            if !nowPlayingItemHidesAnimatedBackground() {
                animatedBackgroundView.alpha = isReversed ? 1 : 0
            }
        } else {
            containerView!.layer.allowsGroupOpacity = false
            containerView!.alpha = isReversed ? 1 : 0
        }
        if isReversed {
            controlsViewController!.view.autoresizingMask = []
            backgroundView.alpha = nowPlayingItemHidesAnimatedBackground() ? 1 : 0
        } else {
            backgroundView.alpha = 0
        }
        controlsViewController!.grabberView!.alpha = isReversed ? 1 : 0
        let basicAnimator = animationController.basicAnimator
        if morphingMotionArtworkContainerIsVisible, controlsViewController!.allowsMotion, isReversed, let contentView = controlsViewController!.artworkView {
            let displayCornerRadius = traitCollection.displayCornerRadius
            let radius = contentView.artworkView.effectiveRadius(corner: .allCorners)
            snapshotMorphingMotionArtwork(animated: true)
            hideMorphingMotionArtwork(animated: false, removesContainer: true)
            contentView.containerView.layer.cornerCurve = .continuous
            contentView.containerView.layer.cornerRadius = displayCornerRadius
            basicAnimator.addAnimations {
                contentView.containerView.layer.cornerCurve = .circular
                contentView.containerView.layer.cornerRadius = radius
            }
            basicAnimator.addAnimations {
                UIView.animateKeyframes(withDuration: basicAnimator.duration, delay: 0, options: []) {
                    UIView.addKeyframe(withRelativeStartTime: 0.7, relativeDuration: 0.3) {
                        contentView.artworkView.alpha = 1
                        contentView.morphingMotionSnapshot?.alpha = 0
                    }
                } completion: { _ in
                    contentView.morphingMotionSnapshot?.removeFromSuperview()
                }
            }
        }
        if let currentMotionData, case .square = currentMotionData.keyframeData, controlsViewController!.allowsMotion, isReversed,
           let contentView = controlsViewController!.artworkView {
            basicAnimator.addAnimations {
                UIView.animateKeyframes(withDuration: basicAnimator.duration, delay: 0, options: []) {
                    UIView.addKeyframe(withRelativeStartTime: 0.6, relativeDuration: 0.3) {
                        contentView.squareMotionSnapshot?.alpha = 0
                    }
                }
            }
        }
        if let artworkView = controlsViewController!.artworkView, isReversed {
            view.addSubview(artworkView)
        }
    }

    // 0x1006c6568
    func addPalettePresentationTransitionAnimations(animationController: MusicNPPalettePresentationAnimationController) {
        let isReversed = animationController.isReversed
        var modeViewController: UIViewController?
        if case .lyrics(let data) = mode {
            modeViewController = data.viewController
        }
        let basicAnimator = animationController.basicAnimator
        basicAnimator.addAnimations { [self] in
            UIView.animateKeyframes(withDuration: basicAnimator.duration, delay: 0, options: UIView.KeyframeAnimationOptions(rawValue: 2)) {
                UIView.addKeyframe(withRelativeStartTime: isReversed ? 0 : 0.5, relativeDuration: 0.5) {
                    let alpha: CGFloat = isReversed ? 0 : 1
                    controlsViewController!.grabberView!.alpha = alpha
                    if let modeViewController {
                        modeViewController.view!.alpha = alpha
                    }
                }
            }
        }
        animationController.easingAnimator?.addAnimations { [self] in
            let alpha: CGFloat = isReversed ? 0 : 1
            if case .regular = mode {
                controlsViewController!.mainContainerView.alpha = alpha
            } else {
                containerView!.alpha = alpha
            }
            if !nowPlayingItemHidesAnimatedBackground() {
                animatedBackgroundView.alpha = alpha
            }
            backgroundView.alpha = isReversed ? 0 : (nowPlayingItemHidesAnimatedBackground() ? 1 : 0)
        }
        animationController.completionBlocks.append { [self] _ in
            backgroundView.alpha = 1
            isAnimatingDismissal = false
            controlsViewController!.isAnimatingDismissal = false
        }
    }

    // 0x1006b5f64
    func nowPlayingItemHidesAnimatedBackground() -> Bool {
        if let playingItem, playingItem.isMusicVideo {
            return true
        }
        return traitCollection.accessibilityContrast == .high
    }
}

@MainActor
final class MusicNPPreviousPlayingTracklist: MusicNPPlayingItemChangeTracklist {
    let playingItem: (any MusicNPPlayingItemChangeItem)?

    init(item: (any MusicNPPlayingItemChangeItem)?) {
        self.playingItem = item
    }

    var musicNPSingActive: Bool? { false }
    var musicNPTracklistStatus: Int { playingItem == nil ? 0 : 1 }
    var playingItemIndexPath: IndexPath? { nil }
    func musicNPRadioStationNavigationStyle(section: Int) -> MusicNPPlayingItemNavigationStyle? { nil }
    func musicNPNavigationStyle(indexPath: IndexPath) -> MusicNPPlayingItemNavigationStyle? { nil }
}

@MainActor
final class MusicNPPreviousPlayingResponse: MusicNPPlayingItemChangeResponse {
    private let list: MusicNPPreviousPlayingTracklist

    init(item: (any MusicNPPlayingItemChangeItem)?) {
        list = MusicNPPreviousPlayingTracklist(item: item)
    }

    var tracklist: (any MusicNPPlayingItemChangeTracklist)? { list }
    var state: Int { 0 }
    var musicNPVideoOutputHasPlayerViewController: Bool? { false }
    func musicNPSetShowsPlaybackControls(_ shows: Bool) {}
}

final class MusicNPScrubbingLyricsTiming: MusicNPSyncedLyricsTimingProvider, Sendable {
    let elapsedTime: Double
    let isPaused: Bool

    init(elapsedTime: Double) {
        self.elapsedTime = elapsedTime
        self.isPaused = true
    }
}

extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001c28a4
    func removeSmartTransitionAnimation() {
        artworkView?.layer.removeAnimation(forKey: "smartTransitionTransformAnimation")
        splaweArtworkView.resetArtworkScale()
    }

    // 0x100198e4c
    func reattachArtworkView() {
        guard let artworkView else { return }
        if MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) == true {
            artworkContainer.addSubview(artworkView)
        } else {
            view.insertSubview(artworkView, belowSubview: mainContainerView)
        }
        deferArtworkModeUpdates = false
        MusicNPSources.controls.updateArtwork(controls: self)
        view.setNeedsLayout()
    }
}

extension MusicNPNowPlayingArtworkView {
    // 0x1006f2d1c
    func resetArtworkScale() {
        let previous = artworkScale
        artworkScale = 1
        if previous != 1 { setNeedsLayout() }
        nextLayoutAnimation = nil
        layoutIfNeeded()
    }
}
