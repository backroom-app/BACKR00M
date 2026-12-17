import UIKit
import Combine

@MainActor
private enum MusicNPPlayerAccess {
    static var player: PlaybackCoordinator { MusicNPSession.shared.player ?? MusicBackend.shared.player }
    static var nowPlayingController: MusicNPNowPlayingViewController? { MusicNPSession.shared.nowPlayingViewController }
}

@MainActor
final class MusicNPPlayerBottomSources: NSObject, MusicNPBottomPlayerSource, MusicNPBottomPlayerLifecycleSource {
    var player: PlaybackCoordinator { MusicNPPlayerAccess.player }
    var transportTintColor: UIColor { .label }
    var routeLabelFont: UIFont {
        UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .caption1).pointSize, weight: .semibold)
    }

    var isMediaRemoteEnabled: Bool { false }

    // 0x10005ea00
    func sizeClassValue() -> Int {
        guard let controller = MusicNPSession.shared.bottomPlayerViewController else { return 0 }
        let environment = controller.view.traitCollection.tabAccessoryEnvironment
        if environment.rawValue < 2 {
            return (controller.lastSpecifiedTabAccessoryEnvironment as? UITabAccessory.Environment)?.rawValue ?? 0
        }
        return environment.rawValue
    }

    func sizeClassMargin(forWidth width: CGFloat) -> CGFloat {
        UIDevice.current.userInterfaceIdiom == .pad ? 16 : 0
    }

    // 0x1002a0f3c
    var sharedListeningLabelGap: CGFloat { 2 }

    func shuffleType(for response: Any) -> UInt { player.isShuffled ? 1 : 0 }

    func repeatType(for response: Any) -> UInt {
        switch player.repeatMode {
        case .off: return 0
        case .one: return 1
        case .all: return 2
        }
    }

    func hasShuffleCommand(_ response: Any) -> Bool { true }
    func hasRepeatCommand(_ response: Any) -> Bool { true }
    func hasTracklist(_ response: Any) -> Bool { player.currentTrack != nil }

    func isSharedListeningSession(_ response: Any) -> Bool { false }

    var leftButtonConfiguration: MusicNPTransportButtonConfiguration? {
        guard player.currentTrack != nil else { return nil }
        return MusicNPTransportButtonConfiguration(intent: .skip(-1), handlers: [0: { [player] in player.skipToPrevious() }])
    }

    var middleButtonConfiguration: MusicNPTransportButtonConfiguration? {
        guard player.currentTrack != nil else { return nil }
        return MusicNPTransportButtonConfiguration(intent: player.isPlaying ? .pause : .play, handlers: [0: { [player] in player.togglePlayPause() }])
    }

    var rightButtonConfiguration: MusicNPTransportButtonConfiguration? {
        guard player.currentTrack != nil else { return nil }
        return MusicNPTransportButtonConfiguration(intent: .skip(1), handlers: [0: { [player] in player.skipToNext() }])
    }

    func contextMenuChildren(_ controller: MusicNPBottomPlayerViewController) -> [UIMenuElement] {
        TrackNavMenuRows.rows(for: player.currentTrack, albumSymbol: "square.stack")
    }

    func didTapLyricsButton(_ controller: MusicNPBottomPlayerViewController) {
        openPanel(preference: 2) { $0.presentLyrics(animated: true) }
    }

    func didTapQueueButton(_ controller: MusicNPBottomPlayerViewController) {
        openPanel(preference: 1) { nowPlaying in
            nowPlaying.presentQueue(size: nowPlaying.view.bounds.size, animated: true, persistsPreference: true)
        }
    }

    private func openPanel(preference: Int, whenOpen: (MusicNPNowPlayingViewController) -> Void) {
        if let open = MusicNPPlayerAccess.nowPlayingController, open.presentingViewController != nil, open.isViewLoaded {
            whenOpen(open)
            return
        }
        FileDefaults.shared.set(preference, forKey: MusicNPLyricsPanelHooks.panelKey)
        MusicNPSession.shared.setOpen(true)
    }
}

extension MusicNPBottomPlayerViewController: MusicNPBottomPlayerGesturesSource {
    var contextMenuHasNowPlayingItem: Bool {
        (nowPlaying as? MediaItem) != nil || (nowPlaying as? PlaybackCoordinator)?.currentTrack != nil
    }

    func contextMenu(at location: CGPoint) -> UIMenu? {
        let children = MusicNPBottomPlayerViewController.source?.contextMenuChildren(self) ?? []
        return children.isEmpty ? nil : UIMenu(children: children)
    }

    // 0x1002a0f60
    var interactionBackgroundColor: UIColor {
        // 0x1002a1020
        UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 25.0 / 255.0, green: 25.0 / 255.0, blue: 28.0 / 255.0, alpha: 0.2)
                : UIColor(white: 0.75, alpha: 0.2)
        }
    }

    var compositingFilterImageViews: [UIImageView?] {
        [shuffleButton.imageView, repeatButton.imageView, contextMenuButton?.imageView,
         lyricsButton?.imageView, queueButton?.imageView]
    }
}

@MainActor
final class MusicNPPlayerPaletteSource: NSObject, MusicNPPalettePresentationSource {
    func applySheetFlags(_ sheet: UISheetPresentationController) {
        for key in ["wantsFullScreen", "allowsInteractiveDismissWhenFullScreen", "shouldDismissWhenTappedOutside"] {
            let selector = NSSelectorFromString("_set" + key.prefix(1).uppercased() + key.dropFirst() + ":")
            if sheet.responds(to: selector) { sheet.setValue(true, forKey: key) }
        }
        sheet.prefersGrabberVisible = false
        sheet.prefersScrollingExpandsWhenScrolledToEdge = false
    }
}

@MainActor
final class MusicNPPlayerBackgroundSource: NSObject, MusicNPBackgroundSource {
    private var controller: MusicNPNowPlayingViewController? { MusicNPPlayerAccess.nowPlayingController }

    var showsMotionBackground: Bool { controller?.shouldShowMotionBackground ?? false }
    var lyricsOptionNineEnabled: Bool { false }

    func setLyricsCompositingFilterPlusL(_ on: Bool) {
        guard let controller, case .lyrics(let data) = controller.mode else { return }
        data.viewController.view.layer.compositingFilter = on ? "plusL" : nil
    }

    func setLyricsBackgroundPaused(_ paused: Bool) {
        controller?.pauseBackdropAnimation(paused)
    }

    func refreshBackgroundView() {
        controller?.animatedBackgroundView.setNeedsLayout()
    }

    var sceneIsForegroundActive: Bool {
        controller?.view.window?.windowScene?.activationState == .foregroundActive
    }

    var controlsMotionBackgroundGate: Bool { false }
    var motionArtworkIsSupported: Bool { controller?.viewSupportsMotionBackground ?? false }
    var splaweArtworkHasContent: Bool { false }

    var thermalPressureIsBelowTwenty: Bool {
        let state = ProcessInfo.processInfo.thermalState
        return state == .nominal || state == .fair
    }

    var vocalsAreTrulyActive: Bool { false }
    var syncedLyricsWantsFullScreen: Bool { false }
    var lyricsFullScreenBlocked: Bool { false }
    var lyricsFullScreenTimerFlag: Bool { false }

    func lyricsFullScreenTimerFired() {
        guard let controller else { return }
        controller.lyricsFullScreenTimer = nil
        controller.applyFullScreenLayout()
    }
}

@MainActor
final class MusicNPPlayerMotionSource: NSObject, MusicNPMotionArtworkSource {
    private(set) var currentResponse: [MusicNPMotionData] = []
    private weak var manager: MusicNPMotionArtworkManager?
    private var trackObserver: AnyCancellable?
    private var observedPlayer: PlaybackCoordinator?
    private var lookupTask: Task<Void, Never>?
    private var lookupKey: String?

    private func ensureObserving() {
        let player = MusicNPPlayerAccess.player
        guard observedPlayer !== player else { return }
        observedPlayer = player
        trackObserver = player.$currentTrack.sink { [weak self] track in
            MainActor.assumeIsolated { self?.trackDidChange(track) }
        }
    }

    private func trackDidChange(_ track: MediaItem?) {
        let album = track?.albumTitle ?? ""
        let artist = track?.coverArtist ?? ""
        let key = "\(album)|\(artist)"
        guard key != lookupKey else { return }
        lookupKey = key
        lookupTask?.cancel()
        currentResponse = []
        manager?.updateNowPlayingMotionData()
        guard let track, !album.isEmpty else { return }
        let storeID = track.appleStoreID
        lookupTask = Task { [weak self] in
            var found: [MusicNPMotionData] = []
            let service = AnimatedArtworkService.shared
            if let tall = await service.albumMotionVideo(albumTitle: album, artist: artist, type: "tall", storeID: storeID) {
                found.append(MusicNPMotionData(videoArtwork: MusicNPVideoArtwork(url: tall, flavor: .motionDetailTall)))
            }
            if let square = await service.albumMotionVideo(albumTitle: album, artist: artist, type: "square", storeID: storeID) {
                found.append(MusicNPMotionData(videoArtwork: MusicNPVideoArtwork(url: square, flavor: .motionDetailSquare)))
            }
            guard !Task.isCancelled, let self, self.lookupKey == key else { return }
            found.forEach { $0.loadKeyframeData() }
            self.currentResponse = found
            self.manager?.updateNowPlayingMotionData()
        }
    }

    private func adopt(_ manager: MusicNPMotionArtworkManager) {
        ensureObserving()
        if self.manager !== manager {
            self.manager = manager
            manager.updateNowPlayingMotionData()
        }
        if manager.supportedNowPlayingArtworkFlavors.isEmpty {
            manager.supportedNowPlayingArtworkFlavors = [.motionDetailTall, .motionDetailSquare]
        }
    }

    func isFeatureEnabled(_ key: Int) -> Bool { false }
    var largeCornerRadius: Double { 10 }

    func motionArtworkManagerSupports(_ manager: MusicNPMotionArtworkManager, size: CGSize) -> Bool {
        adopt(manager)
        return manager.supportedNowPlayingArtworkFlavors.contains(.motionDetailTall) && size.height > size.width
    }

    func motionArtworkManager(_ manager: MusicNPMotionArtworkManager, hasMotionFor flavor: MusicNPEditorialVideoArtworkFlavor) -> Bool {
        adopt(manager)
        return currentResponse.contains { $0.videoFlavor == flavor }
    }

    func viewSupportsMotionBackground(size: CGSize) -> Bool { size.height > size.width }

    func controlsAvailableMotionData(_ controls: MusicNPMusicNowPlayingControlsViewController, contains flavor: MusicNPEditorialVideoArtworkFlavor) -> Bool {
        ensureObserving()
        return currentResponse.contains { $0.videoFlavor == flavor }
    }

    func motionTargetSize(for controller: MusicNPNowPlayingViewController, _ a: Bool, _ b: Bool, _ c: Bool) -> CGSize {
        controller.view.bounds.size
    }

    func resetMotionArtwork(for controller: MusicNPNowPlayingViewController, _ a: Bool, _ b: Bool) {
        controller.morphingMotionArtworkContainer?.state?.isMotionPlaying = false
        controller.morphingMotionArtworkContainer?.state?.showsPlainMotion = false
    }

    func updateMotionPlayback(for controller: MusicNPNowPlayingViewController, animated: Bool, _ b: Bool) {
        let playing = MusicNPPlayerAccess.player.isPlaying
        controller.morphingMotionArtworkContainer?.state?.isMusicPlaying = playing
        controller.morphingMotionArtworkContainer?.state?.isMotionPlaying = playing
    }

    func prepareSquareArtwork(for controller: MusicNPNowPlayingViewController, animated: Bool) {
        controller.controlsViewController?.artworkView?.setNeedsLayout()
    }

    func updateSquareMotion(in contentView: MusicNPNowPlayingContentView, _ a: Bool, _ b: Bool) {
        contentView.setNeedsLayout()
    }

    func refreshMotion(in contentView: MusicNPNowPlayingContentView) { contentView.setNeedsLayout() }

    func didLayoutSquareArtwork(_ contentView: MusicNPNowPlayingContentView, for controller: MusicNPNowPlayingViewController) {
        ensureObserving()
    }
}

@MainActor
final class MusicNPPlayerControllerSource: NSObject, MusicNPNowPlayingViewControllerSource {
    private static let dismissal = Notification.Name("MusicNPPlayerDismissal")
    private static let screenTrait = Notification.Name("MusicNPPlayerScreenTraitCollection")
    private static let windowEvent = Notification.Name("MusicNPPlayerWindowEvent")

    var nowPlayingPublisher: AnyPublisher<PlaybackCoordinator?, Never> {
        let player = MusicNPPlayerAccess.player
        return player.$currentTrack.map { _ in () }
            .merge(with: player.$isPlaying.map { _ in () })
            .map { [weak player] _ in player }
            .eraseToAnyPublisher()
    }

    func makeAnimatedBackgroundView() -> UIView { MusicNPBackdropView() }

    private func defaultsKey(_ key: Int) -> String {
        key == 0 ? MusicNPLyricsPanelHooks.panelKey : "MusicNPPreference\(key)"
    }

    func preference(forKey key: Int) -> Any? { FileDefaults.shared.object(forKey: defaultsKey(key)) }
    func setPreference(_ value: Any, forKey key: Int) { FileDefaults.shared.set(value, forKey: defaultsKey(key)) }

    var lyricsOnByDefaultDisabled: Bool { true }
    func isFeatureEnabled(_ id: Int) -> Bool { false }
    func isPlayingItemEligible(_ nowPlaying: PlaybackCoordinator) -> Bool { nowPlaying.currentTrack != nil }
    func isLiveContent(_ item: MediaItem) -> Bool { false }
    func isSongFlagged(_ item: MediaItem) -> Bool { false }
    func isQueueDestinationRequested(_ nowPlaying: PlaybackCoordinator?) -> Bool { false }
    var mobileiPodQueueFlag: Bool { false }

    // 0x1006aeec0
    func presentedControllerSkipsMotionUpdate(_ presented: UIViewController) -> Bool {
        MusicNPPlayerAccess.nowPlayingController?.transitioningDelegate is MusicNPPalettePresentation
    }

    func keyframeDataTag(_ data: MusicNPMotionData) -> Int? {
        switch data.keyframeData {
        case .square: return 0
        case .tall: return 1
        case nil: return nil
        }
    }

    var dismissalNotificationName: Notification.Name { Self.dismissal }
    var screenTraitCollectionNotificationName: Notification.Name { Self.screenTrait }
    var windowEventNotificationName: Notification.Name { Self.windowEvent }
    var supportsHighFrameRateLyricsBackground: Bool { false }
    func setBackdropAudioAnalyzer(_ enabled: Bool, in animatedBackgroundView: UIView) {}
}

extension MusicNPNowPlayingViewController: MusicNPNowPlayingLayoutSource {
    var finalSizeIsSet: Bool { finalSize != nil }

    var layoutModeTarget: MusicNPLayoutModeTarget {
        switch mode {
        case .queue(let data):
            let queueViewController = data.viewController as? MusicNPNowPlayingQueueViewController
            let container = data.containerView as? MusicNPCustomMarginView
            // 0x1006b19a8
            let target = MusicNPQueueLayoutTarget(
                setBottomContentInset: { queueViewController?.bottomContentInset = $0 },
                setOverrideLeadingMargin: { container?.overrideLeadingMargin = $0 },
                itemConstraints: data.containerConstraints,
                backdropConstraints: data.viewConstraints,
                bottomConstraint: data.topBackdropHeightConstraint)
            return .queue(target)
        case .lyrics(let data):
            let lyricsViewController = data.viewController as? MusicNPMusicNowPlayingLyricsViewController
            let target = MusicNPLyricsLayoutTarget(
                setLayoutFlag: { _ in },
                setOverrideLeadingMargin: { _ in },
                setContainerSize: { lyricsViewController?.containerSize = $0 },
                setSyncedLyricsInset: { _ in },
                itemConstraints: data.constraints)
            return .lyrics(target)
        case .regular:
            return .regular
        }
    }

    // 0x1006aafc8
    private var nowPlayingSelectedMode: UInt8 {
        switch FileDefaults.shared.object(forKey: MusicNPLyricsPanelHooks.panelKey) as? Int {
        case 2: return 2
        case 1: return 1
        default: return 0
        }
    }

    // 0x1006b2948
    var queueLayoutUsesAlternatePath: Bool { nowPlayingSelectedMode != 0 }
    // 0x1006b2948
    var lyricsLayoutUsesAlternatePath: Bool { nowPlayingSelectedMode != 0 }

    var controlsGrabberFrame: CGRect {
        guard let controls = controlsViewController else { return .zero }
        let grabber: UIControl? = controls.grabberView
        return grabber?.frame ?? .zero
    }

    var controlsViewFrame: CGRect { controlsViewController?.view.frame ?? .zero }

    var controlsContentLayoutGuideHeight: CGFloat {
        controlsViewController?.contentLayoutGuide.layoutFrame.height ?? 0
    }

    var controlsMode: UInt8 { controlsViewController?.mode ?? 0 }
    var controlsArtworkViewExists: Bool { controlsViewController?.artworkView != nil }
    var isMotionLayoutFeatureEnabled: Bool { false }

    var morphingMotionContainerIsVisible: Bool {
        guard let container = morphingMotionArtworkContainer else { return false }
        return container.superview != nil && !container.isHidden
    }

    func cancelArtworkTransition() {
        isInTransition = false
        cancelArtworkTransitionAnimations()
    }

    func prepareLayoutTypeChange() {
        controlsViewController?.view.setNeedsLayout()
    }

    func setControlsCurrentLayoutType(_ type: MusicNPLayoutType) -> MusicNPLayoutType {
        guard let controls = controlsViewController else { return type }
        let previous = controls.currentLayoutType
        controls.currentLayoutType = type
        return previous
    }

    func controlsLayoutTypeDidChange(from old: MusicNPLayoutType) {
        controlsViewController?.view.setNeedsLayout()
    }

    func applyStyle(animated: Bool) {
        updateBackground(height: Double(view.bounds.height), animated: animated)
    }

    func updateMotionBackground() {
        _ = updateMotionBackground(true, false, returnIfAnimated: false)
    }

    func pauseBackdropAnimation(_ pause: Bool) {
        _ = pause
    }

    func removeMorphingContainerAndRefreshArtwork() {
        morphingMotionArtworkContainer?.removeFromSuperview()
        morphingMotionArtworkContainer = nil
        NSLayoutConstraint.deactivate(morphingMotionContainerViewConstraints)
        morphingMotionContainerViewConstraints = []
        controlsViewController?.artworkView?.isHidden = false
        controlsViewController?.artworkView?.setNeedsLayout()
    }

    func removeSquareMotionContainerAndShowArtwork() {
        controlsViewController?.artworkView?.isHidden = false
        controlsViewController?.artworkView?.setNeedsLayout()
    }

    func applyAlternateQueueLayout() { view.setNeedsLayout() }
    func applyAlternateLyricsLayout() { view.setNeedsLayout() }
    func applyFullScreenLayout() { view.setNeedsLayout() }
}

extension MusicNPMotionData: MusicNPNowPlayingArtworkViewSource {
    var keyframeImage: UIImage? { keyframeData?.image }
    var videoArtworkURL: URL? { videoArtwork.url }
}

@MainActor
final class MusicNPPlayerContentSource: NSObject, MusicNPNowPlayingContentSource {
    func isFeatureEnabled(_ key: Int) -> Bool { false }

    func boolTrait(_ traitCollection: UITraitCollection) -> UInt8 {
        traitCollection[MusicNPMotionBackgroundTrait.self] ? 1 : 0
    }
}

extension MusicNPSources {
    static let playerBottom = MusicNPPlayerBottomSources()
    static let playerPalette = MusicNPPlayerPaletteSource()
    static let playerBackground = MusicNPPlayerBackgroundSource()
    static let playerMotion = MusicNPPlayerMotionSource()
    static let playerController = MusicNPPlayerControllerSource()
    static let playerContent = MusicNPPlayerContentSource()

    static func installPlayer() {
        MusicNPBottomPlayerViewController.lifecycleSource = playerBottom
        MusicNPBottomPlayerViewController.source = playerBottom
        MusicNPPalettePresentation.shared.source = playerPalette
        MusicNPBackgroundHooks.source = playerBackground
        MusicNPMotionArtworkHooks.source = playerMotion
        MusicNPNowPlayingViewController.source = playerController
    }
}
