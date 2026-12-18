import AVFoundation
import AVKit
import Combine
import UIKit

@MainActor
protocol MusicNPBottomPlayerLifecycleSource: AnyObject {
    var player: PlaybackCoordinator { get }
    var transportTintColor: UIColor { get }
    var routeLabelFont: UIFont { get }
}

extension MusicNPBottomPlayerViewController {
    static var lifecycleSource: MusicNPBottomPlayerLifecycleSource?

    // 0x1002a10b0
    func setUpInitialState() {
        artworkView = nil
        artworkFrame = .zero
        autoMixTransitionInformation = nil
        prefersActionSliderAlternativeDidChangeObserver = nil
        invertColorsStatusDidChangeObserver = nil
        motionRestrictionsObserver = nil
        videoArtworksObserver = nil
        motionArtworkManager = MusicNPMotionArtworkManager()
        lastKnownViewBounds = nil
        routeButton = nil
        routeLabel = nil
        skipButton = nil
        playPauseButton = nil
        reverseButton = nil
        sharedListeningParticipantsLabel = nil
        playerSubscriptions = []
        shuffleButton = MusicNPNowPlayingShuffleButton(type: .custom)
        repeatButton = MusicNPNowPlayingRepeatButton(type: .custom)
        playbackCancellationGesture = nil
        contextMenuButton = nil
        lyricsButton = nil
        queueButton = nil
        trailingButtonsStackView = nil
        cancellables = []
        isPreviewing = false
        isSharedListeningLoading = false
        sharedListeningParticipantsCount = 3
        lastSpecifiedTabAccessoryEnvironment = nil
        contentMode = .one
        springLoadedInteraction = nil
        view.layer.allowsGroupBlending = false
    }

    // 0x10005de9c
    override func loadView() {
        view = MusicNPBottomPlayerView()
    }

    // 0x10003a8dc
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        updateLastKnownViewBounds(view.bounds)
    }

    // 0x10003ba18
    override func viewDidLayoutSubviews() {
        layoutBottomPlayerSubviews()
    }

    // 0x100033904
    override func viewDidLoad() {
        super.viewDidLoad()
        if Self.source?.isMediaRemoteEnabled == true {
            let routeButton = AVRoutePickerView(frame: .zero)
            self.routeButton = routeButton
            routeButton.prioritizesVideoDevices = false
            if let tint = Self.lifecycleSource?.transportTintColor {
                routeButton.tintColor = tint
            }
            view.addSubview(routeButton)
        }
        viewRespectsSystemMinimumLayoutMargins = false
        view.insetsLayoutMarginsFromSafeArea = false
        let playbackCancellationGesture = UILongPressGestureRecognizer()
        self.playbackCancellationGesture = playbackCancellationGesture
        playbackCancellationGesture.numberOfTouchesRequired = 2
        playbackCancellationGesture.minimumPressDuration = 2.0
        view.addGestureRecognizer(playbackCancellationGesture)
        playbackCancellationGesture.delegate = self as? UIGestureRecognizerDelegate
        playbackCancellationGesture.addTarget(self, action: #selector(playbackCancellationGestureChanged(_:))) // 0x100033904
        let routeLabel = UILabel()
        self.routeLabel = routeLabel
        if let font = Self.lifecycleSource?.routeLabelFont {
            routeLabel.font = font
        }
        routeLabel.textColor = .label
        view.addSubview(routeLabel)
        view.addSubview(makeNowPlayingItemStackView())
        updateRouteLabel()
        let capsule: (UIButton, UIPointerEffect, UIPointerShape) -> UIPointerStyle? = { button, effect, _ in
            UIPointerStyle(effect: effect, shape: .roundedRect(button.frame, radius: button.frame.height / 2))
        }
        shuffleButton.clipsToBounds = true
        shuffleButton.pointerStyleProvider = capsule
        shuffleButton.defaultColor = .secondaryLabel
        shuffleButton.selectedColor = .tintColor
        shuffleButton.layer.allowsGroupBlending = false
        shuffleButton.selectedBackgroundColor = .clear
        shuffleButton.dimmedBackgroundColor = .clear
        shuffleButton.addAction(UIAction { _ in
            Self.lifecycleSource?.player.toggleShuffle()
        }, for: .touchUpInside)
        view.addSubview(shuffleButton)
        repeatButton.pointerStyleProvider = capsule
        repeatButton.clipsToBounds = true
        repeatButton.defaultColor = .secondaryLabel
        repeatButton.selectedColor = .tintColor
        repeatButton.layer.allowsGroupBlending = false
        repeatButton.selectedBackgroundColor = .clear
        repeatButton.dimmedBackgroundColor = .clear
        repeatButton.addAction(UIAction { _ in
            guard let player = Self.lifecycleSource?.player else { return }
            switch player.repeatMode {
            case .off: player.setRepeatMode(.all)
            case .all: player.setRepeatMode(.one)
            case .one: player.setRepeatMode(.off)
            }
        }, for: .touchUpInside)
        view.addSubview(repeatButton)
        let reverseButton = makeTransportButton()
        self.reverseButton = reverseButton
        reverseButton.addAction(UIAction { _ in
            Self.lifecycleSource?.player.skipToPrevious()
        }, for: .touchUpInside)
        reverseButton.setContentCompressionResistancePriority(UILayoutPriority(752), for: .horizontal)
        view.addSubview(reverseButton)
        let playPauseButton = makeTransportButton()
        self.playPauseButton = playPauseButton
        playPauseButton.addAction(UIAction { _ in
            Self.lifecycleSource?.player.togglePlayPause()
        }, for: .touchUpInside)
        playPauseButton.setContentCompressionResistancePriority(UILayoutPriority(752), for: .horizontal)
        view.addSubview(playPauseButton)
        let skipButton = makeTransportButton()
        self.skipButton = skipButton
        skipButton.addAction(UIAction { _ in
            Self.lifecycleSource?.player.skipToNext()
        }, for: .touchUpInside)
        view.addSubview(skipButton)
        if let player = Self.lifecycleSource?.player {
            player.$currentTrack
                .receive(on: DispatchQueue.main)
                .sink { [weak self] track in
                    MainActor.assumeIsolated {
                        self?.nowPlaying = track
                        self?.nowPlayingDidChange()
                    }
                }
                .store(in: &playerSubscriptions)
            player.$isPlaying
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in
                    MainActor.assumeIsolated { self?.updateTransportButtons() }
                }
                .store(in: &playerSubscriptions)
            NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in
                    MainActor.assumeIsolated { self?.updateRouteLabel() }
                }
                .store(in: &playerSubscriptions)
        }
        let environment = view.traitCollection.tabAccessoryEnvironment
        if environment.rawValue > 1 {
            lastSpecifiedTabAccessoryEnvironment = environment
        }
        view.registerForTraitChanges([UITraitHorizontalSizeClass.self, UITraitPreferredContentSizeCategory.self]) { [weak self] (_: UIView, _: UITraitCollection) in
            self?.updateRouteLabel()
        }
        motionArtworkManager.allowNowPlayingTallMotionArtwork = traitCollection.accessibilityContrast == .high
            ? false
            : !UIAccessibility.isInvertColorsEnabled
        motionArtworkManager.updateSupportedNowPlayingArtworkFlavors()
        registerForTraitChanges([UITraitAccessibilityContrast.self]) { (self: Self, _: UITraitCollection) in
            self.motionArtworkManager.allowNowPlayingTallMotionArtwork = self.traitCollection.accessibilityContrast == .high
                ? false
                : !UIAccessibility.isInvertColorsEnabled
            self.motionArtworkManager.updateSupportedNowPlayingArtworkFlavors()
        }
        invertColorsStatusDidChangeObserver = NotificationCenter.default.addObserver(
            forName: UIAccessibility.invertColorsStatusDidChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.motionArtworkManager.allowNowPlayingTallMotionArtwork = self.traitCollection.accessibilityContrast == .high
                    ? false
                    : !UIAccessibility.isInvertColorsEnabled
                self.motionArtworkManager.updateSupportedNowPlayingArtworkFlavors()
            }
        }
        applyContentMode()
        installArtworkView(MusicNPNowPlayingContentView())
        // Backroom glue: Apple's Music.TabBarController owns this interaction (bottomPlayerPaletteInteraction); Backroom has no Music tab bar controller, so the bottom player installs it on its own view
        let interaction = MusicNPPalettePresentationInteraction()
        interaction.willMove(to: view)
        interaction.didMove(to: view)
        palettePresentationInteraction = interaction
        nowPlayingDidChange()
    }

    // 0x10003926c
    func makeGlissCoordinator() -> MusicNPGlissCoordinator {
        if let existing = glissCoordinator as? MusicNPGlissCoordinator { return existing }
        let dataSource = glissandoDataSource as? MusicNPGlissandoDataSource ?? MusicNPGlissandoDataSource(player: Self.lifecycleSource?.player)
        glissandoDataSource = dataSource
        let coordinator = MusicNPGlissCoordinator(dataSource: dataSource)
        coordinator.coordinate(makeNowPlayingItemStackView())
        let hitTest: (UIView, CGPoint) -> Bool = { [weak self] host, point in // 0x1002a3c04
            guard let self else { return host.bounds.contains(point) }
            let stack = self.makeNowPlayingItemStackView()
            let converted = host.convert(stack.frame, from: stack.superview)
            return CGRect(x: converted.minX, y: 0, width: converted.width, height: host.bounds.height).contains(point)
        }
        coordinator.install(hostingView: view, isEnabled: true, hitTest: hitTest, simultaneousGestureRecognizerAllowance: nil) // 0x10003926c 0x100b7ec4c
        glissCoordinator = coordinator
        return coordinator
    }

    // 0x100054204
    func nowPlayingDidChange(playerDirection: Int? = nil) {
        let track = nowPlaying as? MediaItem
        let dataSource = glissandoDataSource as? MusicNPGlissandoDataSource ?? MusicNPGlissandoDataSource(player: Self.lifecycleSource?.player)
        glissandoDataSource = dataSource
        let metadata: MusicNPTrackMetadata
        if isSharedListeningLoading {
            metadata = .notDefined // 0x100c005a4
        } else if nowPlaying != nil {
            metadata = dataSource.metadata(for: track) // 0x100033874
        } else {
            metadata = .notDefined // 0x10005a7f8
        }
        let coordinator = makeGlissCoordinator()
        let animated = view.musicNPAllowsAnimatedChanges && presentedViewController == nil
        let direction: MusicNPGlissDirection? = UIAccessibility.isReduceMotionEnabled ? nil : MusicNPGlissDirection(playerDirection: playerDirection, layoutDirection: view.effectiveUserInterfaceLayoutDirection) // 0x100060b38
        coordinator.setItem(metadata, animationDirection: direction, animated: animated) // 0x100054204
        artworkView?.setArtwork(track?.artworkURL) // guess: Backroom glue for 0x1000608c8
        updateRouteLabel() // 0x10005ae8c
        updateTransportButtons() // guess: Backroom glue
        view.setNeedsLayout()
    }

    private func makeTransportButton() -> MusicNPNowPlayingTransportButton {
        let button = MusicNPNowPlayingTransportButton(type: .custom)
        button.wantsHihglightIndicator = false
        button.highlightIndicatorView?.isHidden = true
        button.clipsToBounds = true
        if let tint = Self.lifecycleSource?.transportTintColor {
            button.tintColor = tint
        }
        button.highlightIndicatorWidth = 32.0
        button.highlightIndicatorWidthConstraint?.constant = 32.0
        button.invalidateIntrinsicContentSize()
        return button
    }

    // 0x10003d63c
    func makeNowPlayingItemStackView() -> MusicNPTrackTitleStackView {
        if let nowPlayingItemStackView { return nowPlayingItemStackView }
        let marquee = MusicNPTrackTitleStackViewLabel.Attributes.Marquee(
            isEnabled: true, contentGap: 32.0,
            fadeInsets: NSDirectionalEdgeInsets(top: 0, leading: 8.0, bottom: 0, trailing: 40.0))
        let titleAttributes = MusicNPTrackTitleStackViewLabel.Attributes(
            font: UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .subheadline).pointSize, weight: .medium),
            color: UIColor.label, isHidden: false, marquee: marquee, action: nil)
        let subtitleAttributes = MusicNPTrackTitleStackViewLabel.Attributes(
            font: UIFont.preferredFont(forTextStyle: .subheadline),
            color: UIColor.label, isHidden: false, marquee: marquee, action: nil)
        let stack = MusicNPTrackTitleStackView(titleAttributes: titleAttributes, subtitleAttributes: subtitleAttributes)
        nowPlayingItemStackView = stack
        return stack
    }

    // 0x1002a1988
    @objc func playbackCancellationGestureChanged(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .ended, let player = Self.lifecycleSource?.player else { return }
        player.queue = [] // 0x1002a1c70 Player.ClearCommand
        player.queuePosition = 0
        player.reset()
    }

    // 0x10007396c
    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        guard parent != nil else { return }
        let host: UIView = view.superview as? MusicNPBottomAccessoryContainerView ?? view // 0x10007396c guess: Apple adds it to the container; the fallback to the view is Backroom's, as its session builds the container
        guard !host.interactions.contains(where: { ($0 as? UIContextMenuInteraction)?.delegate === self }) else { return }
        host.addInteraction(UIContextMenuInteraction(delegate: self))
    }

    // 0x1000741d4
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        motionArtworkManager.window = view.window
    }

    // 0x10005ae8c
    func updateRouteLabel() {
        guard let routeLabel else { return }
        guard let output = AVAudioSession.sharedInstance().currentRoute.outputs.first else {
            routeLabel.isHidden = true
            updateNowPlayingItemStackViewAttributes()
            return
        }
        routeLabel.text = output.portName
        let isDeviceRoute = output.portType == .builtInSpeaker || output.portType == .builtInReceiver
        let isAirPlayingToDevice = output.portType == .airPlay
        guard let text = routeLabel.text else {
            updateNowPlayingItemStackViewAttributes()
            return
        }
        if isDeviceRoute && !isAirPlayingToDevice {
            routeLabel.isHidden = true
            updateNowPlayingItemStackViewAttributes()
            return
        }
        routeLabel.isHidden = text.isEmpty || traitCollection.preferredContentSizeCategory.isAccessibilityCategory
        updateNowPlayingItemStackViewAttributes()
    }

    // 0x1002a3368
    func installArtworkView(_ newArtworkView: MusicNPNowPlayingContentView) {
        if let oldArtworkView = artworkView {
            motionArtworkManager.removeMotionDataClient(oldArtworkView)
        }
        artworkView = newArtworkView
        view.addSubview(newArtworkView)
        motionArtworkManager.addMotionDataClient(newArtworkView)
        let deferred = newArtworkView.deferArtworkUpdates
        newArtworkView.deferArtworkUpdates = false
        if deferred {
            newArtworkView.setNeedsLayout()
        }
        let mode = newArtworkView.mode.rawValue
        newArtworkView.mode = MusicNPNowPlayingContentViewMode(rawValue: 0)
        guard mode & 0xc101 != 0 else { return }
        let kind = mode >> 14
        if kind == 0 || (kind == 2 && mode == 0x8000) {
            if newArtworkView.traitCollection.userInterfaceIdiom != .pad {
                newArtworkView.squareMotionContainerView?.removeFromSuperview()
                newArtworkView.artworkView.isHidden = false
            }
        }
        newArtworkView.setNeedsLayout()
    }
}

extension MusicNPGlissDirection {
    // 0x100060b38
    init?(playerDirection: Int?, layoutDirection: UIUserInterfaceLayoutDirection) {
        guard let playerDirection else { return nil }
        let rightToLeft = layoutDirection == .rightToLeft
        switch playerDirection {
        case -2, -1: self = rightToLeft ? .forward : .backward
        case 1, 2: self = rightToLeft ? .backward : .forward
        default: return nil
        }
    }
}

extension UIView {
    // 0x10005b794
    var musicNPAllowsAnimatedChanges: Bool {
        UIView.areAnimationsEnabled && window?.windowScene?.activationState == .foregroundActive
    }
}

extension MusicNPGlissCoordinator {
    // 0x1001c62d0
    func setItem(_ newItem: MusicNPTrackMetadata, animationDirection: MusicNPGlissDirection?, animated: Bool) { // guess: animated maps to the automatic animation
        setItem(newItem, animationDirection: animationDirection, animation: animated ? .automatic : nil)
    }
}
