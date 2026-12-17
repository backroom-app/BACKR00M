import UIKit
import Combine
import MediaAccessibility

@MainActor
protocol MusicNPControlsSetupSource: AnyObject {
    var easyTouchDefaultHitRectInsets: UIEdgeInsets { get }
    var transportTintColor: UIColor { get }
    var secondaryTintColor: UIColor { get }
    var queueModeBadgeBackgroundColor: UIColor { get }
    var deviceSupportsHapticMusic: Bool { get }
    var hapticsNotification: Notification.Name? { get }
    func makeGrabber(controls: MusicNPMusicNowPlayingControlsViewController) -> UIControl
    func makeContextSystemButton(controls: MusicNPMusicNowPlayingControlsViewController) -> UIControl
    func makeFavoriteSystemButton(controls: MusicNPMusicNowPlayingControlsViewController) -> UIControl
    func makeGlissandoDataSource(controls: MusicNPMusicNowPlayingControlsViewController) -> AnyObject?
    func dismissRequested(controls: MusicNPMusicNowPlayingControlsViewController)
    func contextButtonClicked(controls: MusicNPMusicNowPlayingControlsViewController)
    func audioTraitButtonTapped(controls: MusicNPMusicNowPlayingControlsViewController)
    func transportHoldBegan(forward: Bool, controls: MusicNPMusicNowPlayingControlsViewController)
    func transportHoldEnded(forward: Bool, controls: MusicNPMusicNowPlayingControlsViewController)
    func routeButtonTouchDown(controls: MusicNPMusicNowPlayingControlsViewController)
    func routeButtonTouchUpOutside(controls: MusicNPMusicNowPlayingControlsViewController)
    func routeButtonTapped(controls: MusicNPMusicNowPlayingControlsViewController)
    func lyricsButtonTapped(controls: MusicNPMusicNowPlayingControlsViewController)
    func queueButtonTapped(controls: MusicNPMusicNowPlayingControlsViewController)
    func transportControlsDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func artworkTapped(_ recognizer: UITapGestureRecognizer, controls: MusicNPMusicNowPlayingControlsViewController)
    func videoPinched(_ recognizer: UIPinchGestureRecognizer, controls: MusicNPMusicNowPlayingControlsViewController)
    func artworkViewDidChange(from previous: MusicNPNowPlayingContentView?, controls: MusicNPMusicNowPlayingControlsViewController)
    func allowsMotionDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func playingItemDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func playbackStateDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func tracklistDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func deviceOrientationDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func hapticsAvailabilityDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func mediaLibraryDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func prefersActionSliderAlternativeDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
    func observePresentedViewControllers(controls: MusicNPMusicNowPlayingControlsViewController) -> AnyObject?
    func refreshControlStates(controls: MusicNPMusicNowPlayingControlsViewController)
    func updateLyricsButton(controls: MusicNPMusicNowPlayingControlsViewController)
    func updateQueueModeBadgeMask(controls: MusicNPMusicNowPlayingControlsViewController)
    func refreshAppearance(controls: MusicNPMusicNowPlayingControlsViewController)
    func tintColorDidChange(controls: MusicNPMusicNowPlayingControlsViewController)
}

@MainActor
protocol MusicNPHitRectInsetting: AnyObject {
    var hitRectInsets: UIEdgeInsets { get set }
}

@MainActor
final class MusicNPTintColorObservingView: UIView {
    var tintColorDidChangeCallback: (@MainActor () -> Void)?

    override func tintColorDidChange() {
        super.tintColorDidChange()
        tintColorDidChangeCallback?()
    }
}

@MainActor
class MusicNPMPButton: UIButton, MusicNPHitRectInsetting {
    var hitRectInsets: UIEdgeInsets = .zero

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.inset(by: hitRectInsets).contains(point)
    }
}

@MainActor
final class MusicNPAudioTraitButton: UIButton {
    var hitRectMinimumSize: CGSize = .zero

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let dx = min(0, bounds.width - hitRectMinimumSize.width) / 2
        let dy = min(0, bounds.height - hitRectMinimumSize.height) / 2
        return bounds.insetBy(dx: dx, dy: dy).contains(point)
    }
}

@MainActor
final class MusicNPWhitetailBinding {
    private var observers: [NSObjectProtocol] = []

    init(triggers: [Notification.Name], needsInitialConfiguration: Bool, configurationBlock: @escaping @MainActor () -> Void) {
        for name in triggers {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { configurationBlock() }
            })
        }
        if needsInitialConfiguration { configurationBlock() }
    }

    isolated deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
    }
}

struct MusicNPPlayingItemNavigationStyle {
    var kind: UInt8
    var target: AnyObject?
}

@MainActor
final class MusicNPTransportControlsController {
    var transportControlsDidChangeHandler: (@MainActor () -> Void)?
}

@MainActor
class MusicNPMusicNowPlayingControlsViewController: UIViewController {
    weak var delegate: MusicNPNowPlayingViewController?
    var nowPlaying: PlaybackCoordinator?
    var allowsMotion: Bool = false {
        didSet { allowsMotionDidSet(oldValue) }
    }
    var isAnimatingDismissal: Bool = false
    var availableMotionData: [MusicNPEditorialVideoArtworkFlavor: AnyObject] = [:]
    var artworkTransitionData: UInt32 = 0x200
    var artworkView: MusicNPNowPlayingContentView? {
        didSet { artworkViewDidSet(oldValue) }
    }
    var presentationObserver: AnyObject?
    var musicHapticsToken: (any NSCopying)?
    var hapticsState: MusicNPAudioTrait = .dolbyAtmos
    var specs: MusicNPNowPlayingControlsSpecs = MusicNPNowPlayingControlsSpecs.makeDefault()
    var pendingLayoutFrames: MusicNPNowPlayingControlsLayoutFrames? = nil
    var frozenViews: Set<UIView> = []
    var specsUpdateRequiresLayout: Bool = true
    var grabberView: UIControl!
    var mainContainerView: MusicNPPassthroughView = MusicNPPassthroughView()
    var shouldUseCollapsedModeInCompactExtended: Bool = false
    var dismissButton: UIButton?
    var timeControl: MusicNPPlayerTimeControl!
    var shouldShowSmartTransition: Bool = false
    var artworkViewMask: CALayer?
    var outgoingArtwork: UIView?
    var splaweArtworkView: MusicNPNowPlayingArtworkView = MusicNPNowPlayingArtworkView()
    var backdropView: MusicNPBackdropView = MusicNPMusicNowPlayingControlsViewController.forAutolayout(MusicNPBackdropView())
    var artworkContainer: UIView = MusicNPMusicNowPlayingControlsViewController.forAutolayout(UIView())
    var smartTransitionIndicatorView: UIView?
    var playingItemAudioTraitButton: MusicNPAudioTraitButton!
    var _playingItemAudioTrait: MusicNPAudioTrait = .unset
    var _lazyContextSystemButton: UIControl?
    var _lazyFavoriteSystemButton: UIControl?
    var favoritingUpdate: AnyObject?
    var reactionButton: UIControl?
    var reactionController: AnyObject?
    var autoMixTransitionInformation: AnyObject?
    var attributionView: MusicNPNowPlayingAttributionView = MusicNPNowPlayingAttributionView()
    var _lazyTitlesStackView: MusicNPTrackTitleStackView?
    var shuffleButton: MusicNPNowPlayingShuffleButton = MusicNPNowPlayingShuffleButton(type: .custom)
    var repeatButton: MusicNPNowPlayingRepeatButton = MusicNPNowPlayingRepeatButton(type: .custom)
    var leftButton: MusicNPNowPlayingTransportButton?
    var leftButtonConfiguration: AnyObject?
    var playPauseStopButton: MusicNPNowPlayingTransportButton?
    var playPauseStopButtonConfiguration: AnyObject?
    var rightButton: MusicNPNowPlayingTransportButton?
    var rightButtonConfiguration: AnyObject?
    var volumeSlider: MusicNPVolumeSlider?
    var routeSharePlayTogetherControl: MusicNPNowPlayingRouteSharePlayTogetherControl = MusicNPNowPlayingRouteSharePlayTogetherControl()
    var routeLabel: UILabel?
    var lyricsButton: MusicNPMPButton?
    var queueButton: MusicNPMPButton?
    var _lazyBottomButtonsConfiguration: UIImage.SymbolConfiguration?
    var _lazyLyricsButtonStateImages: [(state: UIControl.State, image: UIImage?)]?
    var singIndicatorView: UIView?
    var sharePlayTogetherParticipantsSubscription: AnyCancellable?
    var contentLayoutGuide: UILayoutGuide = UILayoutGuide()
    var contentLayoutGuidePlaceholderView: MusicNPPassthroughView = MusicNPPassthroughView()
    var artworkLayoutGuide: UILayoutGuide = UILayoutGuide()
    var artworkLayoutGuidePlaceholderView: MusicNPPassthroughView = MusicNPPassthroughView()
    var queueModeBadgeView: UIImageView?
    var queueModeBadgeMaskLayer: CAShapeLayer?
    var playerSubscriptions: Set<AnyCancellable> = []
    var musicHapticsManager: MAMusicHapticsManager = MAMusicHapticsManager.shared
    var nowPlayingShouldShowMotionBackground: Bool = false
    var deferArtworkModeUpdates: Bool = false
    var artworkDidChangeHandler: (@MainActor () -> Void)?
    var isPresentingRoutePicker: Bool = false
    var isPresentingSharePlayTogetherSessionManagement: Bool = false
    var needsTopViewsUpdate: Bool = false
    weak var contentView: UIView?
    var artworkTopOffset: CGFloat = 0
    var animationData: AnyObject?
    var areControlsHidden: Bool = false
    var sessionWaitTimer: AnyObject?
    var goToMenu: UIMenu?
    var mode: UInt8 = 0
    var currentLayoutType: MusicNPLayoutType = .compact
    var bindings: [MusicNPWhitetailBinding] = []
    var previousArtworkFrame: CGRect = .zero
    var previousBounds: CGRect = .zero
    var artworkTapGestureRecognizer: UITapGestureRecognizer?
    var videoPinchGestureRecognizer: UIPinchGestureRecognizer?
    var playingItemNavigationStyle: MusicNPPlayingItemNavigationStyle?
    var transportControlsController: MusicNPTransportControlsController = MusicNPTransportControlsController()
    var _lazyMediaControls: AnyObject?
    var _lazyLeaveSessionButton: UIButton?
    var didAnimateReactionOnce: Bool = false
    var reactionEffectInteraction: (any UIInteraction)?
    var playingItemAudioTraitWatchdog: DispatchWorkItem?
    var routeChangedNotificationSubscription: AnyCancellable?
    var nowPlayingPath: AnyObject?
    var sharePlayTogetherSession: AnyObject?
    var needsSharePlayTogetherTooltipPresentation: Bool = false
    var presentingVideo: Bool = false
    var videoOutput: AnyObject?
    var glissandoDataSource: AnyObject?
    var _lazyGlissCoordinator: AnyObject?

    var controlsSetupSource: (any MusicNPControlsSetupSource)?
    var controlsShowHideSource: (any MusicNPControlsShowHideSource)!

    static func forAutolayout<V: UIView>(_ view: V) -> V {
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }

    // 0x100198f48
    init(setupSource: (any MusicNPControlsSetupSource)? = nil) {
        controlsSetupSource = setupSource
        super.init(nibName: nil, bundle: nil)
        controlsShowHideSource = MusicNPSources.controls
        glissandoDataSource = setupSource?.makeGlissandoDataSource(controls: self) ?? MusicNPGlissandoDataSource(player: MusicNPSession.shared.player)
    }

    // 0x1001cec88
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // 0x100199f7c
    override func loadView() {
        let observingView = MusicNPTintColorObservingView()
        observingView.tintColorDidChangeCallback = { [weak self] in
            guard let self else { return }
            self.controlsSetupSource?.tintColorDidChange(controls: self)
        }
        view = observingView
    }

    // 0x10019a094
    override func viewDidLoad() {
        super.viewDidLoad()
        let layoutType = currentLayoutType.rawValue
        let referenceView = specsReferenceView()
        let regions = Self.controlsLayoutSource?.controlsSafeAreaBarRegions(of: referenceView) ?? (top: .zero, bottom: .zero)
        setSpecs(MusicNPNowPlayingControlsSpecs.make(
            bounds: referenceView.bounds,
            safeAreaInsets: referenceView.safeAreaInsets,
            layoutType: layoutType,
            topBarRegion: regions.top,
            bottomBarRegion: regions.bottom,
            traitCollection: traitCollection))
        guard let view else { fatalError() }
        view.layer.allowsGroupBlending = false
        view.insetsLayoutMarginsFromSafeArea = false
        attributionView.isHidden = true

        setUpGrabberAndDismissButton()
        setUpContextAndTitles()
        setUpTimeControl()
        setUpPlayingItemAudioTraitButton()
        setUpShuffleAndRepeatButtons()
        setUpTransportButtons()
        setUpVolumeSlider()
        setUpRouteControls()
        setUpLyricsButton()
        setUpQueueButton()
        setUpQueueModeBadge()
        setUpOrientationBinding()
        setUpTransportControlsController()
        setUpGestureRecognizers()
        addControlSubviews()
        setUpLayoutGuides()
        setUpArtwork()
        setUpBackdrop()
        updateControlsAppearance()
        allowsMotion = mode == 3 ? !shouldUseCollapsedModeInCompactExtended : (mode & 0xfb) == 0
        setUpPresentationObserver()
        setUpPlayerSubscriptions()
        setUpNotificationBindings()
        setUpMusicHapticsSubscription()
        updateMusicHaptics()
    }

    // 0x1001a26c8
    func specsReferenceView() -> UIView {
        guard let view else { fatalError() }
        let parentPresented = parent.map { $0.isBeingPresented || $0.isBeingDismissed } ?? false
        if !parentPresented { return view }
        return view.window ?? view
    }

    // 0x100198294
    private func allowsMotionDidSet(_ oldValue: Bool) {
        if allowsMotion == oldValue { return }
        splaweArtworkView.state.allowsMotion = allowsMotion
        controlsSetupSource?.allowsMotionDidChange(controls: self)
    }

    // 0x1001986ec
    private func artworkViewDidSet(_ oldValue: MusicNPNowPlayingContentView?) {
        guard let artworkView else { return }
        artworkView.nowPlayingShouldShowMotionBackground = nowPlayingShouldShowMotionBackground
        artworkView.containerView.clipsToBounds = true
        artworkView.artworkDidChangeHandler = { [weak self] in
            self?.artworkDidChangeHandler?()
        }
        if let oldValue, oldValue !== artworkView, !(shouldShowSmartTransition && outgoingArtwork === oldValue) {
            if oldValue.superview != nil {
                NSLayoutConstraint.deactivate(oldValue.constraints)
                oldValue.removeFromSuperview()
            }
        }
        artworkView.accessibilityIdentifier = "artworkView"
        controlsSetupSource?.artworkViewDidChange(from: oldValue, controls: self)
        reattachArtworkView()
    }

    // 0x1001af068
    var contextSystemButton: UIControl {
        if let button = _lazyContextSystemButton { return button }
        let button = makeContextSystemButton()
        _lazyContextSystemButton = button
        return button
    }

    // 0x1001af088
    func makeContextSystemButton() -> UIControl {
        let control = controlsSetupSource?.makeContextSystemButton(controls: self) ?? UIButton(configuration: .plain())
        guard let button = control as? UIButton else { return control }
        button.configuration = .plain()
        button.configurationUpdateHandler = { [weak self] button in
            self?.contextSystemButtonConfigurationUpdate(button)
        }
        button.preferredMenuElementOrder = .fixed
        button.isExclusiveTouch = true
        button.setContentCompressionResistancePriority(UILayoutPriority(1000.0), for: .horizontal)
        button.accessibilityIdentifier = "contextualMenuButton"
        button.minimumContentSizeCategory = .large
        button.maximumContentSizeCategory = .extraLarge
        return button
    }

    // 0x1001af550
    func contextSystemButtonConfigurationUpdate(_ button: UIButton) {
        var configuration = UIButton.Configuration.plain()
        if traitCollection[MusicNPMotionBackgroundTrait.self] {
            button.tintColor = .white
        } else {
            button.tintColor = nil
        }
        configuration.image = UIImage(systemName: "ellipsis")
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(font: musicNPPreferredFont(forTextStyle: .title3, weight: .semibold), scale: .medium)
        button.configuration = configuration
    }

    // 0x1001af864
    var favoriteSystemButton: UIControl {
        if let button = _lazyFavoriteSystemButton { return button }
        let button = makeFavoriteSystemButton()
        _lazyFavoriteSystemButton = button
        return button
    }

    // 0x1001af884
    func makeFavoriteSystemButton() -> UIControl {
        let control = controlsSetupSource?.makeFavoriteSystemButton(controls: self) ?? UIButton(configuration: .plain())
        guard let button = control as? UIButton else { return control }
        button.configuration = .plain()
        button.configurationUpdateHandler = { [weak self] button in
            self?.favoriteSystemButtonConfigurationUpdate(button)
        }
        button.isExclusiveTouch = true
        button.setContentCompressionResistancePriority(UILayoutPriority(1000.0), for: .horizontal)
        button.accessibilityIdentifier = "nowPlayingFavoriteButton"
        button.minimumContentSizeCategory = .large
        button.maximumContentSizeCategory = .extraLarge
        return button
    }

    // 0x1001b0020
    func favoriteSystemButtonConfigurationUpdate(_ button: UIButton) {
        var configuration = button.configuration ?? .plain()
        let player = nowPlaying ?? MusicNPSession.shared.player
        let isFavorited = player?.currentTrack.map { LibraryState.shared.isFavorite($0.id) } ?? false // guess
        let motionBackground = traitCollection[MusicNPMotionBackgroundTrait.self]
        if motionBackground {
            button.tintColor = .white
        } else {
            button.tintColor = nil
        }
        if !UIAccessibility.buttonShapesEnabled {
            configuration.cornerStyle = .fixed
            configuration.background.cornerRadius = 0
        } else {
            configuration.cornerStyle = .capsule
        }
        if let imageView = button.imageView {
            var shadowColor: UIColor = .white
            if !motionBackground, let tint = button.tintColor {
                shadowColor = tint.resolvedColor(with: button.traitCollection)
            }
            imageView.layer.shadowColor = shadowColor.cgColor
            imageView.layer.shadowOpacity = isFavorited ? 0.2 : 0.0
            imageView.layer.shadowRadius = 5.0
            imageView.layer.shadowOffset = .zero
        }
        configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(font: musicNPPreferredFont(forTextStyle: .title3, weight: .semibold), scale: .medium)
        configuration.image = UIImage(systemName: isFavorited ? "star.fill" : "star")
        if isFavorited {
            button.accessibilityTraits.insert(.selected)
        } else {
            button.accessibilityTraits.remove(.selected)
        }
        button.configuration = configuration
    }

    // 0x1001b37b4
    var bottomButtonsConfiguration: UIImage.SymbolConfiguration {
        if let configuration = _lazyBottomButtonsConfiguration { return configuration }
        let configuration = UIImage.SymbolConfiguration(pointSize: 20.0, weight: .semibold)
        _lazyBottomButtonsConfiguration = configuration
        return configuration
    }

    // 0x1001b3830
    var lyricsButtonStateImages: [(state: UIControl.State, image: UIImage?)] {
        if let images = _lazyLyricsButtonStateImages { return images }
        let configuration = bottomButtonsConfiguration
        let images: [(state: UIControl.State, image: UIImage?)] = [
            (state: .normal, image: UIImage(systemName: "quote.bubble")?.applyingSymbolConfiguration(configuration)),
            (state: .selected, image: UIImage(systemName: "quote.bubble.fill")?.applyingSymbolConfiguration(configuration)),
        ]
        _lazyLyricsButtonStateImages = images
        return images
    }

    var titlesStackView: MusicNPTrackTitleStackView {
        if let view = _lazyTitlesStackView { return view }
        let view = makeTitlesStackView()
        _lazyTitlesStackView = view
        return view
    }

    // 0x1001bb7bc
    var mediaControls: AnyObject? {
        _lazyMediaControls
    }
}
