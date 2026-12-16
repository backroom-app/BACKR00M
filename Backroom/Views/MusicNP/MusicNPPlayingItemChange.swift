import UIKit
import os

struct MusicNPPlayingItemDurationSnapshot: Sendable {
    var snapshotTime: Double = 0
    var startTime: Double = 0
    var endTime: Double = 0
    var duration: Double = 0
    var elapsedTime: Double = 0
    var rate: Float = 0
    var isIndefinite: Bool = false
    var isEmpty: Bool = true
}

@MainActor
protocol MusicNPPlayingItemChangeItem: AnyObject {
    var contentItemIdentifier: String? { get }
    var musicNPDuration: MusicNPPlayingItemDurationSnapshot { get }
    var musicNPCurrentElapsedTime: Double? { get }
    var musicNPAudioFormatTier: Int? { get }
    var musicNPSongAudioTraits: [MusicNPAudioTrait]? { get }
    var isLiveContent: Bool { get }
}

@MainActor
protocol MusicNPPlayingItemChangeTracklist: AnyObject {
    var playingItem: (any MusicNPPlayingItemChangeItem)? { get }
    var musicNPSingActive: Bool? { get }
    var musicNPTracklistStatus: Int { get }
    var playingItemIndexPath: IndexPath? { get }
    func musicNPRadioStationNavigationStyle(section: Int) -> MusicNPPlayingItemNavigationStyle?
    func musicNPNavigationStyle(indexPath: IndexPath) -> MusicNPPlayingItemNavigationStyle?
}

@MainActor
protocol MusicNPPlayingItemChangeResponse: AnyObject {
    var tracklist: (any MusicNPPlayingItemChangeTracklist)? { get }
    var state: Int { get }
    var musicNPVideoOutputHasPlayerViewController: Bool? { get }
    func musicNPSetShowsPlaybackControls(_ shows: Bool)
}

@MainActor
protocol MusicNPPlayingItemChangeSource: AnyObject {
    func nowPlaying(controls: MusicNPMusicNowPlayingControlsViewController) -> (any MusicNPPlayingItemChangeResponse)?
    func hapticsManagerIsActive(controls: MusicNPMusicNowPlayingControlsViewController) -> Bool
    func playingItemDidSwitch(controls: MusicNPMusicNowPlayingControlsViewController)
    func updateQueueModeBadge(controls: MusicNPMusicNowPlayingControlsViewController)
    func updateShuffleAndRepeatButtons(controls: MusicNPMusicNowPlayingControlsViewController)
    func updateLyricsButton(controls: MusicNPMusicNowPlayingControlsViewController)
    func contextSystemButton(controls: MusicNPMusicNowPlayingControlsViewController) -> UIView
    func updateAutoMixTransitionInformation(controls: MusicNPMusicNowPlayingControlsViewController, from previous: (any MusicNPPlayingItemChangeResponse)?)
    func setPlayingItemAudioTrait(_ trait: MusicNPAudioTrait, controls: MusicNPMusicNowPlayingControlsViewController)
    func cancelPlayingItemAudioTraitWatchdog(controls: MusicNPMusicNowPlayingControlsViewController)
    func performAfterPlayingItemAudioTraitWatchdog(controls: MusicNPMusicNowPlayingControlsViewController, _ action: (@MainActor () -> Void)?)
    func schedulePlayingItemAudioTraitWatchdog(_ item: DispatchWorkItem, controls: MusicNPMusicNowPlayingControlsViewController)
    func playingItemAudioTraitWatchdogFired(controls: MusicNPMusicNowPlayingControlsViewController)
    func playingItemAudioTraitButtonHideSpring(controls: MusicNPMusicNowPlayingControlsViewController)
    func playingItemAudioTraitButtonHideFade(controls: MusicNPMusicNowPlayingControlsViewController)
    func playingItemAudioTraitButtonDidHide(controls: MusicNPMusicNowPlayingControlsViewController)
    func showSingIndicator(controls: MusicNPMusicNowPlayingControlsViewController)
    func singIndicatorHideSpring(controls: MusicNPMusicNowPlayingControlsViewController)
    func singIndicatorHideFade(controls: MusicNPMusicNowPlayingControlsViewController)
    func removeSingIndicator(controls: MusicNPMusicNowPlayingControlsViewController)
    func updatePlayingItemAudioTraitButton(_ trait: MusicNPAudioTrait, controls: MusicNPMusicNowPlayingControlsViewController)
    func updateRouteControl(controls: MusicNPMusicNowPlayingControlsViewController)
    func updateTimeControlSlider(_ value: Double, isEmpty: Bool, controls: MusicNPMusicNowPlayingControlsViewController)
    func updateTimeControlDuration(_ duration: MusicNPPlayingItemDurationSnapshot, controls: MusicNPMusicNowPlayingControlsViewController)
    func setPlayingItemNavigationStyle(_ style: MusicNPPlayingItemNavigationStyle?, controls: MusicNPMusicNowPlayingControlsViewController)
    func updateGoToMenu(controls: MusicNPMusicNowPlayingControlsViewController)
    func clearVideoOutput(controls: MusicNPMusicNowPlayingControlsViewController)
    func updateBindings(controls: MusicNPMusicNowPlayingControlsViewController)
    func updateFavoriting(controls: MusicNPMusicNowPlayingControlsViewController, from previous: (any MusicNPPlayingItemChangeResponse)?)
    func updateArtwork(controls: MusicNPMusicNowPlayingControlsViewController)
}

enum MusicNPPlayingItemChangeValues {
    static let spring = UISpringTimingParameters(mass: 1.0, stiffness: 300.0, damping: 40.0, initialVelocity: CGVector(dx: 0, dy: 0))
    static let curve = CAMediaTimingFunction(controlPoints: 0.75, 0, 0.25, 1)
    static let duration: TimeInterval = 0.25
    static let log = Logger(subsystem: "com.apple.Music", category: "NowPlaying")
}

@MainActor
extension MusicNPMusicNowPlayingControlsViewController {
    // 0x1001ad730
    func playingItemAudioTrait(source: MusicNPPlayingItemChangeSource) -> MusicNPAudioTrait {
        let idiom = UITraitCollection.current.userInterfaceIdiom
        let nowPlaying = source.nowPlaying(controls: self)
        let singActive = nowPlaying?.tracklist?.musicNPSingActive ?? false
        if idiom != .phone || singActive {
            return _playingItemAudioTrait
        }
        if let item = nowPlaying?.tracklist?.playingItem, item.musicNPDuration.isIndefinite {
            return _playingItemAudioTrait
        }
        if source.hapticsManagerIsActive(controls: self), hapticsState != .dolbyAtmos {
            return hapticsState
        }
        return _playingItemAudioTrait
    }

    // 0x1001a857c
    func nowPlayingDidChange(from previous: (any MusicNPPlayingItemChangeResponse)?, source: MusicNPPlayingItemChangeSource) {
        let nowPlaying = source.nowPlaying(controls: self)
        let playingItem = nowPlaying?.tracklist?.playingItem
        let currentTrait = playingItemAudioTrait(source: source)
        var newTrait = MusicNPAudioTrait.unset
        if let tier = playingItem?.musicNPAudioFormatTier, (0...5).contains(tier) {
            newTrait = MusicNPAudioTrait(rawValue: UInt8(truncatingIfNeeded: 0x80506040309 >> ((tier & 7) << 3))) ?? .unset
        }
        let singActive = nowPlaying?.tracklist?.musicNPSingActive ?? false

        let newIdentifier = playingItem?.contentItemIdentifier
        let oldIdentifier = previous?.tracklist?.playingItem?.contentItemIdentifier
        if newIdentifier != oldIdentifier, let playingItem, newIdentifier != nil {
            MusicNPPlayingItemChangeValues.log.log("Switched to playing item=\(playingItem.contentItemIdentifier ?? "", privacy: .private)")
            source.playingItemDidSwitch(controls: self)
        }

        source.updateQueueModeBadge(controls: self)
        source.updateShuffleAndRepeatButtons(controls: self)
        source.updateLyricsButton(controls: self)
        source.contextSystemButton(controls: self).isHidden = playingItem == nil
        source.updateAutoMixTransitionInformation(controls: self, from: previous)

        var traitHandled = true
        if let playingItem {
            let duration = playingItem.musicNPDuration
            if singActive {
                source.setPlayingItemAudioTrait(.unset, controls: self)
                source.performAfterPlayingItemAudioTraitWatchdog(controls: self, nil)
                traitHandled = false
            } else if duration.isIndefinite {
                source.setPlayingItemAudioTrait(.unset, controls: self)
                source.cancelPlayingItemAudioTraitWatchdog(controls: self)
                guard let button = playingItemAudioTraitButton else { fatalError() }
                if button.alpha == 0.0 {
                    source.playingItemAudioTraitButtonDidHide(controls: self)
                } else {
                    UIView.animate(withSpringTimingParameters: MusicNPPlayingItemChangeValues.spring, delay: 0, options: [], animations: { [self] in
                        source.playingItemAudioTraitButtonHideSpring(controls: self)
                    }, completion: nil)
                    UIView.animate(withTimingFunction: MusicNPPlayingItemChangeValues.curve, duration: MusicNPPlayingItemChangeValues.duration, delay: 0, options: [], animations: { [self] in
                        source.playingItemAudioTraitButtonHideFade(controls: self)
                    }, completion: { [weak self] _ in
                        guard let self else { return }
                        source.playingItemAudioTraitButtonDidHide(controls: self)
                    })
                }
                traitHandled = false
            } else if currentTrait != .unset, newTrait == .unset,
                      let traits = playingItem.musicNPSongAudioTraits, traits.contains(currentTrait) {
                let item = DispatchWorkItem { [weak self] in
                    guard let self else { return }
                    source.playingItemAudioTraitWatchdogFired(controls: self)
                }
                source.schedulePlayingItemAudioTraitWatchdog(item, controls: self)
                traitHandled = true
            } else {
                let trait = newTrait
                source.performAfterPlayingItemAudioTraitWatchdog(controls: self) { [self] in
                    source.setPlayingItemAudioTrait(trait, controls: self)
                }
                traitHandled = false
            }
        } else {
            source.performAfterPlayingItemAudioTraitWatchdog(controls: self) { [self] in
                source.setPlayingItemAudioTrait(newTrait, controls: self)
            }
            traitHandled = false
        }

        source.updateRouteControl(controls: self)

        let currentSing = nowPlaying?.tracklist?.musicNPSingActive
        let previousSing = previous?.tracklist?.musicNPSingActive ?? false
        let hideSingIndicator = previousSing && !(currentSing ?? false)
        if hideSingIndicator {
            if singIndicatorView == nil {
                source.removeSingIndicator(controls: self)
            } else {
                UIView.animate(withSpringTimingParameters: MusicNPPlayingItemChangeValues.spring, delay: 0, options: [], animations: { [self] in
                    source.singIndicatorHideSpring(controls: self)
                }, completion: nil)
                UIView.animate(withTimingFunction: MusicNPPlayingItemChangeValues.curve, duration: MusicNPPlayingItemChangeValues.duration, delay: 0, options: [], animations: { [self] in
                    source.singIndicatorHideFade(controls: self)
                }, completion: { [self] _ in
                    source.removeSingIndicator(controls: self)
                })
            }
        } else if currentSing == true && !previousSing {
            source.cancelPlayingItemAudioTraitWatchdog(controls: self)
            guard let button = playingItemAudioTraitButton else { fatalError() }
            if button.alpha == 0.0 {
                source.showSingIndicator(controls: self)
            } else {
                UIView.animate(withSpringTimingParameters: MusicNPPlayingItemChangeValues.spring, delay: 0, options: [], animations: { [self] in
                    source.playingItemAudioTraitButtonHideSpring(controls: self)
                }, completion: nil)
                UIView.animate(withTimingFunction: MusicNPPlayingItemChangeValues.curve, duration: MusicNPPlayingItemChangeValues.duration, delay: 0, options: [], animations: { [self] in
                    source.playingItemAudioTraitButtonHideFade(controls: self)
                }, completion: { [self] _ in
                    source.showSingIndicator(controls: self)
                })
            }
        } else if !traitHandled {
            source.updatePlayingItemAudioTraitButton(currentTrait, controls: self)
        }

        var didReachEnd = false
        var timeControlEnabled = false
        var durationSnapshot = MusicNPPlayingItemDurationSnapshot()
        if let tracklist = nowPlaying?.tracklist, let playingItem = tracklist.playingItem {
            let duration = playingItem.musicNPDuration
            let now = Date.timeIntervalSinceReferenceDate
            var elapsed = duration.elapsedTime + Double(duration.rate) * (now - duration.snapshotTime)
            if duration.duration <= elapsed { elapsed = duration.duration }
            if elapsed <= 0.0 { elapsed = 0 }
            didReachEnd = duration.duration <= elapsed || tracklist.musicNPTracklistStatus == 5
            durationSnapshot = playingItem.musicNPDuration
            let isLive = playingItem.isLiveContent
            if durationSnapshot.duration > 0.0, let current = playingItem.musicNPCurrentElapsedTime {
                source.updateTimeControlSlider(current / durationSnapshot.duration, isEmpty: false, controls: self)
            } else {
                source.updateTimeControlSlider(0.0, isEmpty: true, controls: self)
            }
            timeControlEnabled = !isLive
        }
        guard let timeControl else { fatalError() }
        timeControl.isEnabled = timeControlEnabled
        source.updateTimeControlDuration(durationSnapshot, controls: self)

        var hasNoVideo = true
        if let tracklist = nowPlaying?.tracklist, let indexPath = tracklist.playingItemIndexPath {
            guard view.window != nil || view != nil else { fatalError() }
            let style = playingItemNavigationStyle(tracklist: tracklist, indexPath: indexPath)
            source.setPlayingItemNavigationStyle(style, controls: self)
            source.updateGoToMenu(controls: self)
        } else {
            source.setPlayingItemNavigationStyle(nil, controls: self)
            source.updateGoToMenu(controls: self)
        }
        if let nowPlaying {
            nowPlaying.musicNPSetShowsPlaybackControls(presentingVideo)
            hasNoVideo = nowPlaying.musicNPVideoOutputHasPlayerViewController == nil
        }

        let stateName: String
        switch nowPlaying?.state ?? 0 {
        case 1: stateName = "MPCPlayerStateStopped"
        case 2: stateName = "MPCPlayerStatePlaying"
        case 3: stateName = "MPCPlayerStateBuffering"
        case 4: stateName = "MPCPlayerStatePaused"
        case 5: stateName = "MPCPlayerStateSeeking"
        case 6: stateName = "MPCPlayerStateInterrupted"
        default: stateName = "MPCPlayerStateUnknown"
        }
        MusicNPPlayingItemChangeValues.log.log("Updating UI with new response: isVideo=\(!hasNoVideo, privacy: .public), didReachEnd=\(didReachEnd, privacy: .public), state=\(stateName, privacy: .public)")

        let clearsVideo = hasNoVideo || (nowPlaying?.state != 2 && didReachEnd)
        if clearsVideo {
            source.clearVideoOutput(controls: self)
        }

        source.updateBindings(controls: self)
        source.updateFavoriting(controls: self, from: previous)
        if artworkView != nil {
            source.updateArtwork(controls: self)
        }
    }

    // 0x1003d5784
    func playingItemNavigationStyle(tracklist: any MusicNPPlayingItemChangeTracklist, indexPath: IndexPath?) -> MusicNPPlayingItemNavigationStyle? {
        guard let indexPath else { return nil }
        if let style = tracklist.musicNPRadioStationNavigationStyle(section: indexPath.section) {
            return style
        }
        return tracklist.musicNPNavigationStyle(indexPath: indexPath)
    }
}
