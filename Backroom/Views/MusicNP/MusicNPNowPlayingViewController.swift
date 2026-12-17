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
    lazy var animatedBackgroundView: UIView = {
        let view = Self.source?.makeAnimatedBackgroundView() ?? UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    var containerView: UIView?
    var availableMotionData: [String: MusicNPMotionData] = [:]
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
                MainActor.assumeIsolated { self?.unread_1006c804c(value) }
            }
        if source == nil { unread_1006c804c(MusicNPSession.shared.player) }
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
        controls.volumeSlider?.volumeChangeHandler = { [weak self] in self?.unread_1006c8054() }
        controls.nowPlaying = nowPlaying
        controls.willMove(toParent: self)
        addChild(controls)
        controls.didMove(toParent: self)
        controls.view.insertSubview(animatedBackgroundViewContainer, at: 0)
        animatedBackgroundViewContainer.addSubview(animatedBackgroundView)
        controls.timeControl?.scrubbingDidChangeHandler = { [weak self] _ in self?.unread_1006c805c() }
        controls.timeControl?.timeDidChangeHandler = { [weak self] _, _ in self?.unread_1006c8064() }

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
            controls.splaweArtworkView.onActiveStateChanged = { [weak self] in self?.unread_1006c8094() }
        }

        backgroundObserver = MusicNPNotificationObserver(name: UIScene.didEnterBackgroundNotification, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] notification in
            self?.unread_1006aa3f8(notification)
        }
        didActivateObserver = MusicNPNotificationObserver(name: UIScene.didActivateNotification, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] _ in
            self?.unread_1006c8074()
        }
        if let source {
            dismissalObserver = MusicNPNotificationObserver(name: source.dismissalNotificationName, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] _ in
                self?.unread_1006c807c()
            }
            screenTraitCollectionObserver = MusicNPNotificationObserver(name: source.screenTraitCollectionNotificationName, object: nil, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] _ in
                self?.unread_1006c8084()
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
            self?.unread_1006c808c()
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
        controls.artworkDidChangeHandler = { [weak self] in self?.unread_1006c803c() }
        if let artworkView = controls.artworkView {
            artworkView.artworkCachingReference = artworkCachingReference
            artworkView.updateCornerConfiguration()
        }
        controls.artworkView?.setNeedsLayout()
        if let source = Self.source {
            windowEventNotificationObserver = MusicNPNotificationObserver(name: source.windowEventNotificationName, object: view.window, dispatchOnMainThread: true, usesLocalNotificationCenter: true) { [weak self] _ in
                self?.unread_1006c8044()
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
        transitionCoordinator?.animate(alongsideTransition: nil) { _ in
            self.unread_1006c8034()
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
        guard let controls = controlsViewController, controls.artworkView != nil else { return }
        if let currentMotionData, motionDataFits(currentMotionData, size: view.bounds.size), !shouldShowMotionBackground,
           (1...2).contains(controls.mode) {
            unread_1007714c8()
        }
        let animator = UIViewPropertyAnimator(duration: coordinator.transitionDuration, curve: .linear) { [self] in
            self.unread_1006b21cc()
        }
        isViewTransitioning = true
        coordinator.animate(alongsideTransition: { _ in
            self.unread_1006c8008(animator)
        }, completion: { [weak self] _ in
            self?.unread_1006c8010(animator)
            self?.isViewTransitioning = false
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

    func unread_1006c804c(_ value: PlaybackCoordinator?) {
        nowPlaying = value
        controlsViewController?.nowPlaying = value
    }
    func unread_1006c8054() {}
    func unread_1006c8034() {}
    func unread_1007714c8() {}
    func unread_1006c805c() {}
    func unread_1006c8064() {}
    func unread_1006c8094() {}
    func unread_1006c8074() {}
    func unread_1006c807c() {}
    func unread_1006c8084() {}
    func unread_1006c808c() {}
    func unread_1006c803c() {}
    func unread_1006c8044() {}
    func unread_1006b21cc() {}
    func unread_1006c8008(_ animator: UIViewPropertyAnimator) {}
    func unread_1006c8010(_ animator: UIViewPropertyAnimator) {}
    func unread_1006aa3f8(_ notification: Notification) {}
}
