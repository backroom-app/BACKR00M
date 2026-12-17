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

    // guess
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
                    MainActor.assumeIsolated { self?.updatePlayPauseImage() }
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
        // guess
        let interaction = MusicNPPalettePresentationInteraction()
        interaction.willMove(to: view)
        interaction.didMove(to: view)
        palettePresentationInteraction = interaction
        nowPlayingDidChange()
    }

    // guess
    func nowPlayingDidChange() {
        let track = nowPlaying as? MediaItem
        if let stack = nowPlayingItemStackView {
            stack.adopt(track.map { MusicNPTrackMetadata(title: .text($0.title), subtitle: .text($0.artistName)) } ?? .notDefined, from: stack.transition)
        }
        let configuration = UIImage.SymbolConfiguration(pointSize: 20.0, weight: .medium)
        reverseButton?.setImage(UIImage.icon(systemName: "backward.fill", withConfiguration: configuration), for: .normal)
        skipButton?.setImage(UIImage.icon(systemName: "forward.fill", withConfiguration: configuration), for: .normal)
        updatePlayPauseImage()
        (artworkView?.artworkView as? MusicNPNowPlayingContentArtworkView)?.setArtwork(track?.artworkURL)
        view.setNeedsLayout()
    }

    // guess
    func updatePlayPauseImage() {
        let playing = Self.lifecycleSource?.player.isPlaying ?? false
        let configuration = UIImage.SymbolConfiguration(pointSize: 20.0, weight: .medium)
        playPauseButton?.setImage(UIImage.icon(systemName: playing ? "pause.fill" : "play.fill", withConfiguration: configuration), for: .normal)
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
            return
        }
        routeLabel.text = output.portName
        let isDeviceRoute = output.portType == .builtInSpeaker || output.portType == .builtInReceiver
        let isAirPlayingToDevice = output.portType == .airPlay
        guard let text = routeLabel.text else { return }
        if isDeviceRoute && !isAirPlayingToDevice {
            routeLabel.isHidden = true
            return
        }
        routeLabel.isHidden = text.isEmpty || traitCollection.preferredContentSizeCategory.isAccessibilityCategory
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
