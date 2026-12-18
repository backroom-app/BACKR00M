import UIKit
import AVFoundation
import os

@MainActor
final class MusicNPControlsItem: MusicNPPlayingItemChangeItem {
    let track: MediaItem
    unowned let player: PlaybackCoordinator

    init(track: MediaItem, player: PlaybackCoordinator) {
        self.track = track
        self.player = player
    }

    var contentItemIdentifier: String? { track.id }

    var musicNPDuration: MusicNPPlayingItemDurationSnapshot {
        let total = player.duration > 0 ? player.duration : (track.duration ?? 0)
        return MusicNPPlayingItemDurationSnapshot(
            snapshotTime: Date.timeIntervalSinceReferenceDate,
            startTime: 0,
            endTime: total,
            duration: total,
            elapsedTime: player.currentTime,
            rate: player.isPlaying ? 1 : 0,
            isIndefinite: false,
            isEmpty: total <= 0
        )
    }

    var musicNPCurrentElapsedTime: Double? { player.currentTime }

    var musicNPAudioFormatTier: Int? {
        switch track.audioQuality {
        case .preview, .lossyLow: return 0
        case .localFile:
            if case .localFile(let url) = track.source,
               ["flac", "alac", "wav", "aif", "aiff"].contains(url.pathExtension.lowercased()) { return 1 }
            return 0
        }
    }

    var musicNPSongAudioTraits: [MusicNPAudioTrait]? {
        guard let tier = musicNPAudioFormatTier else { return nil }
        return tier == 1 ? [.lossless] : [.lossy]
    }

    var isLiveContent: Bool { false }
}

@MainActor
final class MusicNPControlsTracklist: MusicNPPlayingItemChangeTracklist {
    unowned let player: PlaybackCoordinator

    init(player: PlaybackCoordinator) {
        self.player = player
    }

    var playingItem: (any MusicNPPlayingItemChangeItem)? {
        guard let track = player.currentTrack else { return nil }
        return MusicNPControlsItem(track: track, player: player)
    }

    var musicNPSingActive: Bool? { false }
    var musicNPTracklistStatus: Int { player.currentTrack == nil ? 0 : 1 }

    var playingItemIndexPath: IndexPath? {
        guard let id = player.currentTrack?.id, let index = player.queue.firstIndex(where: { $0.id == id }) else { return nil }
        return IndexPath(item: index, section: 0)
    }

    func musicNPRadioStationNavigationStyle(section: Int) -> MusicNPPlayingItemNavigationStyle? { nil }
    func musicNPNavigationStyle(indexPath: IndexPath) -> MusicNPPlayingItemNavigationStyle? { nil }
}

@MainActor
final class MusicNPControlsResponse: MusicNPPlayingItemChangeResponse {
    unowned let player: PlaybackCoordinator
    private let list: MusicNPControlsTracklist

    init(player: PlaybackCoordinator) {
        self.player = player
        self.list = MusicNPControlsTracklist(player: player)
    }

    var tracklist: (any MusicNPPlayingItemChangeTracklist)? { list }
    var state: Int { player.isPlaying ? 2 : (player.currentTrack == nil ? 1 : 4) }
    var musicNPVideoOutputHasPlayerViewController: Bool? { false }
    func musicNPSetShowsPlaybackControls(_ shows: Bool) {}
}

@MainActor
final class MusicNPControlsSources: NSObject,
    MusicNPControlsSetupSource,
    MusicNPControlsLayoutSource,
    MusicNPControlsFramesSource,
    MusicNPControlsShowHideSource,
    MusicNPPlayingItemChangeSource,
    MusicNPNowPlayingTransportButtonSource,
    MusicNPAudioBadgeSource {

    static let log = Logger(subsystem: "com.apple.Music", category: "NowPlayingControls")

    private var hideTargets: [ObjectIdentifier: [UIView]] = [:]
    private var singWorkItem: DispatchWorkItem?

    private var player: PlaybackCoordinator? { MusicNPSession.shared.player }

    // 0x10019b900
    var easyTouchDefaultHitRectInsets: UIEdgeInsets { MPButton.easyTouchDefaultHitRectInsets() }
    var transportTintColor: UIColor { .white }
    var secondaryTintColor: UIColor { UIColor.white.withAlphaComponent(0.55) }
    var queueModeBadgeBackgroundColor: UIColor { UIColor.white.withAlphaComponent(0.3) }
    var deviceSupportsHapticMusic: Bool { false }
    var hapticsNotification: Notification.Name? { nil }

    var transportIndicatorColor: UIColor { UIColor.white.withAlphaComponent(0.2) }

    var musicNPAudioTrait: MusicNPAudioTrait {
        guard let track = player?.currentTrack, let player else { return .unset }
        let item = MusicNPControlsItem(track: track, player: player)
        return item.musicNPSongAudioTraits?.first ?? .none
    }
    var musicNPAudioBadgeTint: UIColor { UIColor.white.withAlphaComponent(0.6) }
    var musicNPAudioBadgeDarkTint: UIColor { UIColor.black.withAlphaComponent(0.5) }
    var musicNPAudioBadgeUsesDarkTint: Bool { false }

    func makeGrabber(controls: MusicNPMusicNowPlayingControlsViewController) -> UIControl {
        let grabber = UIControl()
        grabber.translatesAutoresizingMaskIntoConstraints = false
        grabber.addAction(UIAction { [weak self, weak controls] _ in
            guard let self, let controls else { return }
            self.dismissRequested(controls: controls)
        }, for: .touchUpInside)
        return grabber
    }

    func makeContextSystemButton(controls: MusicNPMusicNowPlayingControlsViewController) -> UIControl {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        button.tintColor = .white
        button.addAction(UIAction { [weak self, weak controls] _ in
            guard let self, let controls else { return }
            self.contextButtonClicked(controls: controls)
        }, for: .touchUpInside)
        return button
    }

    func makeFavoriteSystemButton(controls: MusicNPMusicNowPlayingControlsViewController) -> UIControl {
        let button = UIButton(type: .system)
        button.tintColor = .white
        refreshFavorite(button)
        button.addAction(UIAction { [weak self, weak button] _ in
            guard let self, let button, let track = self.player?.currentTrack else { return }
            let on = !LibraryState.shared.isFavorite(track.id)
            LibraryState.shared.apply(.favorite(track, on))
            Haptics.success()
            self.refreshFavorite(button)
        }, for: .touchUpInside)
        return button
    }

    private func refreshFavorite(_ button: UIButton) {
        button.setNeedsUpdateConfiguration()
    }

    func makeGlissandoDataSource(controls: MusicNPMusicNowPlayingControlsViewController) -> AnyObject? {
        MusicNPGlissandoDataSource(player: MusicNPSession.shared.player)
    }

    func dismissRequested(controls: MusicNPMusicNowPlayingControlsViewController) {
        (controls.delegate ?? MusicNPSession.shared.nowPlayingViewController)?.dismiss(animated: true)
    }

    func contextButtonClicked(controls: MusicNPMusicNowPlayingControlsViewController) {}

    func audioTraitButtonTapped(controls: MusicNPMusicNowPlayingControlsViewController) {}

    private let scan = MusicNPTransportScan()

    func transportHoldBegan(forward: Bool, controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let player else { return }
        scan.begin(player: player, forward: forward)
    }

    func transportHoldEnded(forward: Bool, controls: MusicNPMusicNowPlayingControlsViewController) {
        scan.end()
    }

    // 0x10019f5cc
    func routeButtonTouchDown(controls: MusicNPMusicNowPlayingControlsViewController) {
        let routeButton = controls.routeSharePlayTogetherControl.routeButton
        controls.mediaControls.sourceView = routeButton.accessoryImageView
        controls.mediaControls.configuration.sourceRect = controls.routeSharePlayTogetherControl.sourceRect(of: routeButton.accessoryImageView, inScreen: true)
        controls.mediaControls.preferredWidth = max(controls.artworkLayoutGuidePlaceholderView.frame.width, controls.timeControl.frame.width)
        controls.mediaControls.startPrewarming()
    }

    // 0x10019f754
    func routeButtonTouchUpOutside(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.mediaControls.stopPrewarming()
    }

    // 0x10019f7b8
    func routeButtonTapped(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.mediaControls.present()
        controls.isPresentingRoutePicker = true
        if let delegate = controls.delegate {
            delegate.lyricsFullScreenTimer?.invalidate()
            delegate.lyricsFullScreenTimer = nil
        }
    }

    func lyricsButtonTapped(controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let host = controls.delegate else { return }
        switch host.mode {
        case .lyrics:
            host.dismissLyrics(animated: true)
        case .queue(let data):
            host.dismissQueue(data, animated: true)
            host.presentLyrics(animated: true)
        case .regular:
            host.presentLyrics(animated: true)
        }
        syncPanelButtons(controls: controls, host: host)
    }

    private func syncPanelButtons(controls: MusicNPMusicNowPlayingControlsViewController, host: MusicNPNowPlayingViewController) {
        var queue = false
        var lyrics = false
        switch host.mode {
        case .queue: queue = true
        case .lyrics: lyrics = true
        case .regular: break
        }
        controls.queueButton?.isSelected = queue
        controls.lyricsButton?.isSelected = lyrics
        controls.updateLyricsButton()
        controls.updateQueueButton()
        controls.view.setNeedsLayout()
    }

    func queueButtonTapped(controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let host = controls.delegate else { return }
        switch host.mode {
        case .queue:
            host.dismissQueue(animated: true)
        case .lyrics(let data):
            if let lyrics = data.viewController as? MusicNPMusicNowPlayingLyricsViewController, let container = data.containerView as? MusicNPCustomMarginView {
                host.dismissLyrics(lyrics, container: container, constraints: data.constraints, animated: true)
            }
            host.presentQueue(size: host.view.bounds.size, animated: true, persistsPreference: false)
        case .regular:
            host.presentQueue(size: host.view.bounds.size, animated: true, persistsPreference: true)
        }
        syncPanelButtons(controls: controls, host: host)
    }

    func transportControlsDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.transportControlsController.transportControlsDidChangeHandler?()
    }

    func artworkTapped(_ recognizer: UITapGestureRecognizer, controls: MusicNPMusicNowPlayingControlsViewController) {
        guard recognizer.state == .ended else { return }
        player?.togglePlayPause()
    }

    func videoPinched(_ recognizer: UIPinchGestureRecognizer, controls: MusicNPMusicNowPlayingControlsViewController) {}

    func artworkViewDidChange(from previous: MusicNPNowPlayingContentView?, controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.view.setNeedsLayout()
    }

    func allowsMotionDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.view.setNeedsLayout()
    }

    func playingItemDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        refreshControlStates(controls: controls)
    }

    func playbackStateDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        refreshControlStates(controls: controls)
    }

    func tracklistDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        updateQueueModeBadge(controls: controls)
        updateShuffleAndRepeatButtons(controls: controls)
    }

    func deviceOrientationDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.view.setNeedsLayout()
    }

    func hapticsAvailabilityDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {}
    func mediaLibraryDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        refreshControlStates(controls: controls)
    }
    func prefersActionSliderAlternativeDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {}

    func observePresentedViewControllers(controls: MusicNPMusicNowPlayingControlsViewController) -> AnyObject? { nil }

    func refreshControlStates(controls: MusicNPMusicNowPlayingControlsViewController) {
        updatePlayPauseImage(controls: controls)
        if let artwork = controls.artworkView { controls.updateArtworkMode(artwork) } // 0x1001b3a10
        updateShuffleAndRepeatButtons(controls: controls)
        updateLyricsButton(controls: controls)
        updateQueueModeBadge(controls: controls)
        if let favorite = controls._lazyFavoriteSystemButton as? UIButton { refreshFavorite(favorite) }
        controls.contextSystemButton.isHidden = player?.currentTrack == nil
    }

    func updatePlayPauseImage(controls: MusicNPMusicNowPlayingControlsViewController) {
        let playing = player?.isPlaying ?? false
        let enabled: @MainActor () -> Void = {}
        controls.updateTransportButtons(
            left: MusicNPTransportButtonConfiguration(intent: .skip(-1), handlers: [0: enabled]),
            middle: MusicNPTransportButtonConfiguration(intent: playing ? .pause : .play, handlers: [0: enabled]),
            right: MusicNPTransportButtonConfiguration(intent: .skip(1), handlers: [0: enabled])
        )
    }

    func updateLyricsButton(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.lyricsButton?.isEnabled = player?.currentTrack != nil
    }

    func updateQueueModeBadgeMask(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.queueModeBadgeMaskLayer?.frame = controls.queueModeBadgeView?.bounds ?? .zero
    }

    func refreshAppearance(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.updateControlsAppearance()
        updateQueueModeBadge(controls: controls)
    }

    func tintColorDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        refreshAppearance(controls: controls)
    }

    func controlsSafeAreaBarRegions(of view: UIView) -> (top: CGRect, bottom: CGRect) {
        let insets = view.safeAreaInsets
        return (
            top: CGRect(x: 0, y: insets.top, width: view.bounds.width, height: 0),
            bottom: CGRect(x: 0, y: view.bounds.height - insets.bottom, width: view.bounds.width, height: 0)
        )
    }

    func controlsContentLayoutGuideDidChange(_ guide: UILayoutGuide, controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.view.setNeedsLayout()
    }

    func controlsDidApplyLayout(controls: MusicNPMusicNowPlayingControlsViewController) {}
    func controlsCollapsedModeDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.view.setNeedsLayout()
    }

    func controlsSplaweArtworkEnabled() -> Bool { false }
    func controlsSetSplaweArtwork(artworkFrame: CGRect, artworkAvailableArea: CGRect, controls: MusicNPMusicNowPlayingControlsViewController) {}

    func controlsTitleColor(_ traits: UITraitCollection) -> UIColor? { .white }
    func controlsSubtitleColor() -> UIColor? { UIColor.white.withAlphaComponent(0.6) }

    func controlsSafeAreaBarLeftRegion(of view: UIView) -> CGRect {
        CGRect(x: 0, y: 0, width: view.safeAreaInsets.left, height: view.bounds.height)
    }

    func controlsBodyLeading(of font: UIFont) -> CGFloat { font.lineHeight }

    func controlsHiddenFadeViews(controls: MusicNPMusicNowPlayingControlsViewController) -> [UIView] {
        var views: [UIView] = [controls.routeSharePlayTogetherControl, controls.attributionView]
        if let timeControl = controls.timeControl { views.append(timeControl) }
        if let slider = controls.volumeSlider { views.append(slider) }
        for button in [controls.leftButton, controls.playPauseStopButton, controls.rightButton] {
            if let button { views.append(button) }
        }
        views.append(controls.shuffleButton)
        views.append(controls.repeatButton)
        if let lyrics = controls.lyricsButton { views.append(lyrics) }
        if let queue = controls.queueButton { views.append(queue) }
        return views
    }

    func controlsHiddenFade(hidden: Bool, views: [UIView], controls: MusicNPMusicNowPlayingControlsViewController) {
        for view in views { view.alpha = hidden ? 0 : 1 }
    }

    func controlsHiddenMove(hidden: Bool, distance: CGFloat, views: [UIView], controls: MusicNPMusicNowPlayingControlsViewController) {
        let transform = hidden ? CGAffineTransform(translationX: 0, y: distance) : .identity
        for view in views { view.transform = transform }
    }

    func controlsHiddenLayout(controls: MusicNPMusicNowPlayingControlsViewController, spring: UISpringTimingParameters) {
        controls.view.setNeedsLayout()
        controls.view.layoutIfNeeded()
    }

    func controlsHiddenSnap(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.view.setNeedsLayout()
        controls.view.layoutIfNeeded()
    }

    func controlsHiddenStarted(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.timeControl?.cancelTracking(with: nil)
    }

    func controlsViewWillDisappear(controls: MusicNPMusicNowPlayingControlsViewController) {
        cancelPlayingItemAudioTraitWatchdog(controls: controls)
    }

    func controlsTraitValue(_ traits: UITraitCollection) -> Int { traits.userInterfaceStyle.rawValue }
    func controlsTraitFlag(controls: MusicNPMusicNowPlayingControlsViewController) -> Bool {
        controls.traitCollection.userInterfaceStyle == .dark
    }
    func controlsTraitValueChanged(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.view.setNeedsLayout()
    }
    func controlsUpdateQueueModeBadge(controls: MusicNPMusicNowPlayingControlsViewController) {
        updateQueueModeBadge(controls: controls)
    }
    func controlsRefreshAppearance(controls: MusicNPMusicNowPlayingControlsViewController) {
        refreshAppearance(controls: controls)
    }

    func nowPlaying(controls: MusicNPMusicNowPlayingControlsViewController) -> (any MusicNPPlayingItemChangeResponse)? {
        guard let coordinator = controls.nowPlaying ?? player else { return nil }
        return MusicNPControlsResponse(player: coordinator)
    }

    // 0x10101f7c0
    func hapticsManagerIsActive(controls: MusicNPMusicNowPlayingControlsViewController) -> Bool {
        controls.musicHapticsManager.isActive
    }

    func playingItemDidSwitch(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.playingItemAudioTraitWatchdog?.cancel()
        controls.playingItemAudioTraitWatchdog = nil
        controls.view.setNeedsLayout()
    }

    func updateQueueModeBadge(controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let badge = controls.queueModeBadgeView, let player else { return }
        let name: String?
        if player.repeatMode == .one { name = "repeat.1" }
        else if player.repeatMode == .all { name = "repeat" }
        else if player.isShuffled { name = "shuffle" }
        else { name = nil }
        badge.image = name.flatMap { UIImage(systemName: $0) }
        badge.isHidden = name == nil
    }

    func updateShuffleAndRepeatButtons(controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let player else { return }
        controls.shuffleButton.isSelected = player.isShuffled
        controls.repeatButton.isSelected = player.repeatMode != .off
        controls.repeatButton.repeatType = player.repeatMode == .off ? 0 : (player.repeatMode == .one ? 1 : 2)
        controls.repeatButton.setImage(MusicNPNowPlayingRepeatButton.image(for: controls.repeatButton.repeatType), for: .normal)
        controls.updateShuffleAndRepeatButtonsVisibility()
    }

    func contextSystemButton(controls: MusicNPMusicNowPlayingControlsViewController) -> UIView {
        controls.contextSystemButton
    }

    func updateAutoMixTransitionInformation(controls: MusicNPMusicNowPlayingControlsViewController, from previous: (any MusicNPPlayingItemChangeResponse)?) {
        controls.autoMixTransitionInformation = nil
    }

    func setPlayingItemAudioTrait(_ trait: MusicNPAudioTrait, controls: MusicNPMusicNowPlayingControlsViewController) {
        controls._playingItemAudioTrait = trait
    }

    func cancelPlayingItemAudioTraitWatchdog(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.playingItemAudioTraitWatchdog?.cancel()
        controls.playingItemAudioTraitWatchdog = nil
    }

    func performAfterPlayingItemAudioTraitWatchdog(controls: MusicNPMusicNowPlayingControlsViewController, _ action: (@MainActor () -> Void)?) {
        guard controls.playingItemAudioTraitWatchdog == nil else {
            controls.playingItemAudioTraitWatchdog?.notify(queue: .main) {
                MainActor.assumeIsolated { action?() }
            }
            return
        }
        action?()
    }

    func schedulePlayingItemAudioTraitWatchdog(_ item: DispatchWorkItem, controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.playingItemAudioTraitWatchdog = item
        DispatchQueue.main.async(execute: item)
    }

    func playingItemAudioTraitWatchdogFired(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.playingItemAudioTraitWatchdog = nil
        let trait = musicNPAudioTrait
        controls._playingItemAudioTrait = trait
        updatePlayingItemAudioTraitButton(trait, controls: controls)
    }

    func playingItemAudioTraitButtonHideSpring(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.playingItemAudioTraitButton?.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
    }

    func playingItemAudioTraitButtonHideFade(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.playingItemAudioTraitButton?.alpha = 0
    }

    func playingItemAudioTraitButtonDidHide(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.playingItemAudioTraitButton?.alpha = 0
        controls.playingItemAudioTraitButton?.transform = .identity
        controls.playingItemAudioTraitButton?.isHidden = true
    }

    func showSingIndicator(controls: MusicNPMusicNowPlayingControlsViewController) {}

    func singIndicatorHideSpring(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.singIndicatorView?.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
    }

    func singIndicatorHideFade(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.singIndicatorView?.alpha = 0
    }

    func removeSingIndicator(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.singIndicatorView?.removeFromSuperview()
        controls.singIndicatorView = nil
    }

    func updatePlayingItemAudioTraitButton(_ trait: MusicNPAudioTrait, controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let button = controls.playingItemAudioTraitButton else { return }
        let image = controls.audioBadgeImage(for: trait)
        button.setImage(image, for: .normal)
        let visible = image != nil && trait != .unset && trait != .none
        button.isHidden = !visible
        button.alpha = visible ? 1 : 0
        button.transform = .identity
    }

    func updateRouteControl(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.routeSharePlayTogetherControl.setNeedsLayout()
    }

    func updateTimeControlSlider(_ value: Double, isEmpty: Bool, controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.timeControl?.slider.setValue(isEmpty ? 0 : min(max(value, 0), 1), animated: false)
        controls.timeControl?.isEnabled = !isEmpty
    }

    func updateTimeControlDuration(_ duration: MusicNPPlayingItemDurationSnapshot, controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.timeControl?.isEnabled = !duration.isEmpty
        controls.timeControl?.setNeedsLayout()
    }

    func setPlayingItemNavigationStyle(_ style: MusicNPPlayingItemNavigationStyle?, controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.playingItemNavigationStyle = style
    }

    func updateGoToMenu(controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let track = player?.currentTrack else {
            controls.goToMenu = nil
            controls.titlesStackView.subtitleAttributes.action?.menu = nil // 0x1001bb318
            return
        }
        var items: [UIMenuElement] = []
        if track.albumTitle != nil {
            items.append(UIAction(title: "Go to Album", image: UIImage.icon(systemName: "music.square")) { _ in
                LibraryJump.shared.open(TrackDestination.album(for: track))
            })
        }
        items.append(UIAction(title: "Go to Artist", image: UIImage.icon(systemName: "music.mic")) { _ in
            LibraryJump.shared.open(TrackDestination.artist(for: track))
        })
        controls.goToMenu = UIMenu(children: items)
        controls.titlesStackView.subtitleAttributes.action?.menu = controls.goToMenu // 0x1001bb318
    }

    func clearVideoOutput(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.videoOutput = nil
        controls.presentingVideo = false
    }

    func updateFavoriting(controls: MusicNPMusicNowPlayingControlsViewController, from previous: (any MusicNPPlayingItemChangeResponse)?) {
        if let favorite = controls._lazyFavoriteSystemButton as? UIButton { refreshFavorite(favorite) }
    }

    func updateArtwork(controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let artwork = controls.artworkView else { return }
        controls.updateArtworkMode(artwork) // 0x1001b3a10
    }
}

@MainActor
final class MusicNPControlsShuffleRepeatSource: MusicNPShuffleRepeatSource {
    var glowTraitDefinition: any UITraitDefinition.Type { UITraitUserInterfaceStyle.self }
    func isGlowTraitOn(_ traits: UITraitCollection) -> Bool { traits.userInterfaceStyle == .dark }
}

@MainActor
final class MusicNPControlsTransitionsSource: MusicNPNowPlayingTransitionsSource {
    var transitionStyleForCatalogPlayback: Int { 0 }
    var glowTraits: [UITrait] { [UITraitUserInterfaceStyle.self] }
    func glowTraitIsSet(_ traitCollection: UITraitCollection) -> Bool { traitCollection.userInterfaceStyle == .dark }
    var unselectedGlowTint: UIColor { .white }
}

@MainActor
final class MusicNPControlsVolumeSource: MusicNPVolumeSliderSource {
    private var base: MusicNPPlaybackVolumeSource? {
        MusicNPSession.shared.player.map { MusicNPPlaybackVolumeSource(coordinator: $0) }
    }

    var volume: Float { base?.volume ?? SystemVolume.current ?? 1 }
    var isVolumeControlAvailable: Bool { SystemVolume.current != nil }
    var volumeChanged: ((Float) -> Void)?

    func setVolume(_ value: Float) {
        MusicNPSession.shared.player?.setVolume(value)
        volumeChanged?(SystemVolume.playerVolume(for: value))
    }
}

@MainActor
final class MusicNPControlsTitleGliss: UIView, MusicNPTitleGlissSource {
    private(set) var marqueeEnabled = false
    private(set) var marqueeOptions = 0

    func setMarqueeEnabled(_ enabled: Bool, withOptions options: Int) {
        marqueeEnabled = enabled
        marqueeOptions = options
    }
}

extension MusicNPSources {
    static let controls = MusicNPControlsSources()
    static let controlsShuffleRepeat = MusicNPControlsShuffleRepeatSource()
    static let controlsTransitions = MusicNPControlsTransitionsSource()
    static let controlsVolume = MusicNPControlsVolumeSource()

    static func installControls() {
        MusicNPMusicNowPlayingControlsViewController.controlsLayoutSource = controls
        MusicNPMusicNowPlayingControlsViewController.controlsFramesSource = controls
        MusicNPNowPlayingTransportButtonSources.shared = controls
        MusicNPNowPlayingTransitionsButton.source = controlsTransitions
        MusicNPNowPlayingShuffleButton.source = controlsShuffleRepeat
        MusicNPNowPlayingRepeatButton.source = controlsShuffleRepeat
    }
}

@MainActor
final class MusicNPTransportScan: NSObject {
    private var link: CADisplayLink?
    private weak var player: PlaybackCoordinator?
    private var direction: Double = 1
    private var last: CFTimeInterval = 0
    private let rate: Double = 8 // guess: Music sends beginSeekWithDirection: / endSeek to the player, which owns the scan rate; Backroom's player has no such call

    func begin(player: PlaybackCoordinator, forward: Bool) {
        end()
        self.player = player
        direction = forward ? 1 : -1
        let link = CADisplayLink(target: self, selector: #selector(step(_:)))
        last = CACurrentMediaTime()
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func end() {
        link?.invalidate()
        link = nil
    }

    @objc private func step(_ link: CADisplayLink) {
        guard let player else { return end() }
        let now = link.timestamp
        let delta = now - last
        last = now
        let target = player.currentTime + direction * rate * delta
        player.seek(to: min(max(0, target), max(0, player.duration)))
    }
}
