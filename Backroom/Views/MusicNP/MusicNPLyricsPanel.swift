import UIKit
import os

@MainActor
protocol MusicNPLyricsPanelSource: AnyObject {
    func playingItemSupportsShowLyrics(_ item: MediaItem) -> Bool
    var lyricsOptionNineEnabled: Bool { get }
    func usesAlternateLyricLook() -> Bool
    func updateMotionArtwork(controlsMode: UInt8)
    func controlsArtworkTopOffsetDidChange()
    func controlsRefreshQueueButton()
    func controlsRefreshButtonRow()
    func controlsRefreshLyricsButton()
    func controlsLyricsDidHide()
    func lyricsDidTearDown()
    func restoreArtworkAfterLyrics(_ artworkView: MusicNPNowPlayingContentView)
    func modeDidChange()
    var featureThirteenEnabled: Bool { get }
    func applyFeatureThirteenLayout()
    func lyricsState(of lyrics: MusicNPMusicNowPlayingLyricsViewController) -> (isSet: Bool, value: UInt8)
    func releaseLyricsState(of lyrics: MusicNPMusicNowPlayingLyricsViewController)
    func setBackdropBehindLyrics(_ behind: Bool)
    func setSyncedLyricsDelegate(_ lyrics: MusicNPMusicNowPlayingLyricsViewController)
    func lyricsNowPlayingDidChange(_ lyrics: MusicNPMusicNowPlayingLyricsViewController)
    func lyricsLayoutDidChange(_ lyrics: MusicNPMusicNowPlayingLyricsViewController, from old: Bool)
    func setLyricsCompositingFilter(_ lyrics: MusicNPMusicNowPlayingLyricsViewController, _ filter: String?)
    func setLyricsBottomInset(_ lyrics: MusicNPMusicNowPlayingLyricsViewController, _ inset: CGFloat)
    func lyricsContainerSizeDidChange(_ lyrics: MusicNPMusicNowPlayingLyricsViewController)
    func lyricsArtworkFrameDidChange(_ lyrics: MusicNPMusicNowPlayingLyricsViewController)
    func presentLyricsReversalDidComplete()
    func motionBackgroundUnavailable() -> Bool
    func motionBoundsAreEmpty(_ bounds: CGRect) -> Bool
    func motionDataState() -> Int8?
    func motionArtworkPrepare(_ content: MusicNPNowPlayingContentView)
    func motionArtworkAnimations(_ content: MusicNPNowPlayingContentView)
    func motionBackgroundPrepare(_ content: MusicNPNowPlayingContentView)
    func motionBackgroundAnimations(_ content: MusicNPNowPlayingContentView, flag: Bool, scale: CGFloat, radius: CGFloat)
    func contentTraitValue(_ traits: UITraitCollection) -> UInt8
    func placeBelowBackdrop(_ view: UIView, constraints: [NSLayoutConstraint])
    func presentQueue()
}

@MainActor
enum MusicNPLyricsPanelHooks {
    static weak var source: MusicNPLyricsPanelSource?
    static let log = Logger(subsystem: "com.apple.Music", category: "NowPlaying")
    static let panelKey = "MusicNPNowPlayingPanel"
    static let lastPanelKey = "MusicNPNowPlayingLastPanel"
    static let hasSeenTimeSyncedLyricsKey = "MusicNPHasSeenTimeSyncedLyrics"
}

extension MusicNPNowPlayingViewController {
    // 0x1006ad080
    @discardableResult
    func presentLyrics(animated: Bool) -> Bool {
        let source = MusicNPLyricsPanelHooks.source
        if case .lyrics = mode { return false }
        if animated && UIAccessibility.isReduceMotionEnabled {
            guard let controlsView = controlsViewController?.view else { return true }
            UIView.transition(with: controlsView, duration: 0.3, options: [.transitionCrossDissolve], animations: { [self] in
                presentLyrics(animated: false)
            }, completion: nil)
            return true
        }
        var controlsMode: UInt8 = 0
        if let item = playingItem, source?.playingItemSupportsShowLyrics(item) ?? false {
            controlsMode = UInt8(truncatingIfNeeded: 0x4010301 >> ((UInt32(layoutType.rawValue) & 3) << 3))
        }
        if let data = animationData, case .lyrics? = data.mode {
            MusicNPLyricsPanelHooks.log.log("presentLyrics reversing \(String(describing: data), privacy: .public)")
            let previous = mode
            if let reversing = data.mode { mode = reversing }
            applyMode(previous: previous)
            controlsViewController?.setMode(controlsMode, animated: animated)
            data.completionBlocks.append { [weak self] in
                guard self != nil else { return }
                source?.presentLyricsReversalDidComplete()
            }
            data.advance()
            return true
        }
        MusicNPLyricsPanelHooks.log.log("presentLyrics not reversing \(String(describing: self.animationData), privacy: .public)")
        let layout = layoutType.rawValue
        let sideMargin: CGFloat = layout < 3 ? 0.0 : 8.0
        var topConstant: CGFloat = 65.0 // 0x1006ad080
        if layout != 1 {
            topConstant = 0
            source?.updateMotionArtwork(controlsMode: controlsMode)
        }
        guard let controls = controlsViewController else { return true }
        let topOffset = controls.artworkTopOffset
        controls.artworkTopOffset = 0
        if topOffset != 0 {
            source?.controlsArtworkTopOffsetDidChange()
        }
        controls.setMode(controlsMode, animated: animated)
        let lyrics = MusicNPMusicNowPlayingLyricsViewController(lyricsSource: MusicNPSources.lyricsSource, player: MusicNPSession.shared.player)
        lyrics.view.translatesAutoresizingMaskIntoConstraints = false
        lyrics.delegate = self
        source?.setSyncedLyricsDelegate(lyrics)
        lyrics.nowPlaying = nowPlaying?.currentTrack
        source?.lyricsNowPlayingDidChange(lyrics)
        let oldLayout = lyrics.layout
        lyrics.layout = layout > 2
        source?.lyricsLayoutDidChange(lyrics, from: oldLayout)
        if !(source?.lyricsOptionNineEnabled ?? false) {
            let alternate = source?.usesAlternateLyricLook() ?? false
            source?.setLyricsCompositingFilter(lyrics, alternate ? nil : "plusL")
        }
        controls.addChild(lyrics)
        lyrics.didMove(toParent: controls)
        let container = MusicNPCustomMarginView()
        container.overrideLeadingMargin = layout != 1 ? 38.0 : nil
        container.preservesSuperviewLayoutMargins = true
        container.translatesAutoresizingMaskIntoConstraints = false
        container.clipsToBounds = true
        container.alpha = controls.mode != 0 ? 1.0 : 0.0
        container.addSubview(lyrics.view)
        let controlsView: UIView = controls.view
        controlsView.insertSubview(container, aboveSubview: controls.backdropView)
        let contentGuide = controls.contentLayoutGuide
        let containerConstraints: [NSLayoutConstraint] = [
            container.topAnchor.constraint(equalTo: contentGuide.topAnchor, constant: topConstant), // 0x1006ade80
            container.leadingAnchor.constraint(equalTo: contentGuide.leadingAnchor, constant: -sideMargin), // 0x1006aded0
            container.trailingAnchor.constraint(equalTo: contentGuide.trailingAnchor, constant: sideMargin), // 0x1006adf20
            container.bottomAnchor.constraint(equalTo: contentGuide.bottomAnchor), // 0x1006adf74
        ]
        var constraints: [NSLayoutConstraint] = [
            lyrics.view.topAnchor.constraint(equalTo: container.topAnchor),
            lyrics.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            lyrics.view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            lyrics.view.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ]
        constraints.append(contentsOf: containerConstraints)
        NSLayoutConstraint.activate(constraints)
        let controlsHeight = controlsView.frame.height
        let contentHeight = controls.contentLayoutGuide.layoutFrame.height
        source?.setLyricsBottomInset(lyrics, controlsHeight - contentHeight)
        let previous = mode
        mode = .lyrics(ModeData(viewController: lyrics, containerView: container, constraints: containerConstraints))
        applyMode(previous: previous)
        source?.setBackdropBehindLyrics(true)
        lyrics.containerSize = controlsView.frame.size
        source?.lyricsContainerSizeDidChange(lyrics)
        if animated {
            let data = queueAnimationData(for: lyrics.view, from: previous)
            data.mode = .lyrics(ModeData(viewController: lyrics, containerView: container, constraints: containerConstraints))
            animationData = data
            animationDataDidChange()
        }
        view.layoutIfNeeded()
        let artworkRect = controls.artworkView?.frame ?? .zero
        let converted = controlsView.convert(artworkRect, to: lyrics.view)
        let oldFrame = lyrics.artworkFrame
        lyrics.artworkFrame = converted
        if !converted.equalTo(oldFrame) && lyrics.isViewLoaded {
            source?.lyricsArtworkFrameDidChange(lyrics)
        }
        return true
    }

    // 0x1006bdae4
    func showControlsBackdrop() {
        guard let controls = controlsViewController else { return }
        controls.backdropView.isHidden = false
    }

    // 0x1006b6a98 0x1006bac80
    func dismissLyrics(_ lyrics: MusicNPMusicNowPlayingLyricsViewController, container: MusicNPCustomMarginView, constraints: [NSLayoutConstraint], animated: Bool) {
        let source = MusicNPLyricsPanelHooks.source
        if animated && UIAccessibility.isReduceMotionEnabled {
            guard let controlsView = controlsViewController?.view else { return }
            UIView.transition(with: controlsView, duration: 0.3, options: [.transitionCrossDissolve], animations: { [self] in
                self.dismissLyrics(lyrics, container: container, constraints: constraints, animated: false)
            }, completion: nil)
            return
        }
        lyricsFullScreenTimer?.invalidate()
        lyricsFullScreenTimer = nil
        let finish: (Bool) -> Void = { [weak self] fromCompletion in
            guard let self else { return }
            container.removeFromSuperview()
            lyrics.removeFromParent()
            source?.controlsLyricsDidHide()
            if !fromCompletion {
                showMorphingMotionView(animated: true, true)
            } else if layoutType.rawValue != 1 {
                if !morphingMotionArtworkContainerIsVisible { showMorphingMotionView(animated: false, false) }
            }
            source?.lyricsDidTearDown()
            if let artworkView = controlsViewController?.artworkView {
                source?.restoreArtworkAfterLyrics(artworkView)
            }
            animatedBackgroundView.isHidden = false
            view.layoutIfNeeded()
        }
        if !animated {
            finish(false)
            return
        }
        if let data = animationData, case .lyrics? = data.mode {
            MusicNPLyricsPanelHooks.log.log("dismissLyrics reversing")
            data.completionBlocks.append { finish(true) }
            data.advance()
            return
        }
        guard let data = dismissAnimationData(for: lyrics.view, animated: animated) else { return }
        MusicNPLyricsPanelHooks.log.log("dismissLyrics")
        data.mode = .lyrics(ModeData(viewController: lyrics, containerView: container, constraints: constraints))
        data.completionBlocks.append { finish(true) }
        animationData = data
        animationDataDidChange()
    }

    // 0x1006b65b0
    func updateMotionBackgroundForPanel() {
        guard let source = MusicNPLyricsPanelHooks.source, let controls = controlsViewController else { return }
        if source.motionBackgroundUnavailable() { return }
        if currentMotionData == nil { return }
        let animations: () -> Void
        if !source.motionBoundsAreEmpty(view.bounds) {
            guard let state = source.motionDataState() else { return }
            if state == 1 { return }
            guard let content = controls.artworkView else { return }
            source.motionArtworkPrepare(content)
            animations = { source.motionArtworkAnimations(content) }
        } else if shouldShowMotionBackground {
            guard let content = controls.artworkView else { return }
            source.motionBackgroundPrepare(content)
            let scale = content.traitCollection.displayScale
            let contentMode = content.mode.rawValue
            var radius: CGFloat = 0
            switch contentMode >> 14 {
            case 0:
                radius = content.traitCollection.horizontalSizeClass == .regular ? 7.0 : 5.5
            case 1:
                if (contentMode ^ 0xffff) & 0x101 == 0 {
                    radius = source.contentTraitValue(content.traitCollection) & 0xfe == 2 ? 10.0 : 0
                } else {
                    radius = 10.0
                }
            default:
                radius = contentMode == 0x8000 ? 10.0 : 0
            }
            content.containerView.clipsToBounds = true
            UIView.animate(withDuration: 0.35, delay: 0, options: [.beginFromCurrentState], animations: {
                source.motionBackgroundAnimations(content, flag: true, scale: scale, radius: radius)
            }, completion: nil)
            return
        } else {
            guard let content = controls.artworkView else { return }
            source.motionArtworkPrepare(content)
            animations = { source.motionArtworkAnimations(content) }
        }
        UIView.animate(withDuration: 0.2, animations: animations)
    }

    // 0x1006b26c0
    func applyMode(previous: MusicNPNowPlayingViewController.Mode) {
        let source = MusicNPLyricsPanelHooks.source
        var panel = 0
        var isLyrics = false
        var isShown = true
        switch mode {
        case .queue: panel = 1
        case .lyrics: panel = 2; isLyrics = true
        default: panel = 0; isShown = false
        }
        FileDefaults.shared.set(panel, forKey: MusicNPLyricsPanelHooks.panelKey)
        if isShown || layoutType.rawValue == 3 {
            FileDefaults.shared.set(panel, forKey: MusicNPLyricsPanelHooks.lastPanelKey)
        }
        if isLyrics {
            startLyricsFullScreenTimer(interval: 4.0)
        }
        source?.modeDidChange()
        if source?.featureThirteenEnabled ?? false {
            source?.applyFeatureThirteenLayout()
        }
        var behind = false
        if case .lyrics(let data) = mode, let lyrics = data.viewController as? MusicNPMusicNowPlayingLyricsViewController, lyrics.stateTag == 1 {
            behind = lyrics.statePayload != 2
        }
        if let renderer = animatedBackgroundView.renderer {
            renderer.isBehindLyrics = behind
        }
    }

    // 0x1006b2d8c
    func dismissQueue(animated: Bool) {
        let source = MusicNPLyricsPanelHooks.source
        let previous = mode
        if animated {
            updateMotionBackgroundForPanel()
            if case .queue(let data) = previous {
                placeQueueContainerBelowControls(data)
            }
        }
        mode = .regular
        applyMode(previous: previous)
        controlsViewController?.setMode(0, animated: animated)
        controlsViewController?.queueButton?.isSelected = false
        source?.controlsRefreshQueueButton()
        source?.controlsRefreshButtonRow()
        if case .queue(let data) = previous {
            dismissQueue(data, animated: animated)
        }
    }

    // 0x1006b2fd8
    func dismissLyrics(animated: Bool) {
        let source = MusicNPLyricsPanelHooks.source
        presentLyricsTimer?.invalidate()
        presentLyricsTimer = nil
        let previous = mode
        if animated {
            updateMotionBackgroundForPanel()
            if layoutType.rawValue == 3, case .lyrics(let data) = previous {
                source?.placeBelowBackdrop(data.viewController.view, constraints: data.constraints)
            }
        }
        mode = .regular
        applyMode(previous: previous)
        controlsViewController?.setMode(0, animated: animated)
        controlsViewController?.lyricsButton?.isSelected = false
        source?.controlsRefreshLyricsButton()
        if case .lyrics(let data) = previous, let lyrics = data.viewController as? MusicNPMusicNowPlayingLyricsViewController, let container = data.containerView as? MusicNPCustomMarginView {
            dismissLyrics(lyrics, container: container, constraints: data.constraints, animated: animated)
        }
    }

    // 0x1006b324c
    func restoreSavedPanel() {
        let source = MusicNPLyricsPanelHooks.source
        let saved = savedPanel()
        if saved == 1 {
            controlsViewController?.queueButton?.isSelected = true
            controlsViewController?.lyricsButton?.isSelected = false
            source?.controlsRefreshQueueButton()
            source?.controlsRefreshButtonRow()
            source?.controlsRefreshLyricsButton()
            source?.presentQueue()
        } else if saved == 2 {
            controlsViewController?.lyricsButton?.isSelected = true
            controlsViewController?.queueButton?.isSelected = false
            source?.controlsRefreshQueueButton()
            source?.controlsRefreshLyricsButton()
            source?.controlsRefreshButtonRow()
            presentLyrics(animated: false)
        }
        FileDefaults.shared.set(0, forKey: MusicNPLyricsPanelHooks.panelKey)
    }

    // 0x1006b33fc
    private func savedPanel() -> Int {
        guard let value = FileDefaults.shared.object(forKey: MusicNPLyricsPanelHooks.lastPanelKey) as? Int else { return 2 }
        if value == 0 { return 0 }
        return value == 1 ? 1 : 2
    }
}

extension MusicNPNowPlayingViewController: MusicNPMusicNowPlayingLyricsViewControllerDelegate {}

final class MusicNPCustomMarginView: UIView {
    var overrideLeadingMargin: CGFloat? {
        didSet { setNeedsLayout() }
    }

    override var layoutMargins: UIEdgeInsets {
        get {
            var margins = super.layoutMargins
            guard let overrideLeadingMargin else { return margins }
            if effectiveUserInterfaceLayoutDirection == .rightToLeft {
                margins.right = overrideLeadingMargin
            } else {
                margins.left = overrideLeadingMargin
            }
            return margins
        }
        set { super.layoutMargins = newValue }
    }
}
