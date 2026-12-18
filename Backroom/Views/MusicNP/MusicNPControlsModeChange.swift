import UIKit

extension MusicNPMusicNowPlayingLyricsViewController {
    // 0x10069dcec
    var stateTag: UInt8 {
        switch state {
        case .none: 0
        case .loaded: 1
        }
    }

    // 0x10069dcec
    var statePayload: UInt8 {
        switch state {
        case .none: 0
        case .loaded(let isTimeSynced): isTimeSynced ? 0 : 2
        }
    }
}

extension MusicNPNowPlayingContentView {
    // 0x100771464
    func removeSquareMotionSnapshots() {
        squareMotionSnapshot?.removeFromSuperview()
        squareMotionKeyframeView?.removeFromSuperview()
        morphingMotionSnapshot?.removeFromSuperview()
    }

    // 0x100773214
    func updateSquareMotionContainer() {
        guard case .square? = motionData?.keyframeData else {
            squareMotionContainer = nil
            return
        }
        squareMotionContainer = nil // guess
    }

    // 0x1007717a8
    func installSquareMotionContainerView() {
        if traitCollection.userInterfaceIdiom == .pad, !source.isFeatureEnabled(0xd) { return }
        guard squareMotionContainer != nil, let containerView = squareMotionContainerView else { return } // guess
        let kind = mode.kind
        guard kind != 0, kind != 2 || mode.rawValue != 0x8000, !isBeingDonated else { return }
        artworkView.isHidden = true
        containerView.removeFromSuperview()
        containerView.frame = CGRect(origin: containerView.frame.origin, size: artworkView.sizeThatFits(bounds.size)) // 0x1007717a8
        addSubview(containerView)
    }

    func removeSquareMotionContainerAndShowArtwork() {
        squareMotionContainerView?.removeFromSuperview()
        artworkView.isHidden = false
    }
}

extension MusicNPNowPlayingViewController {
    // 0x1006c4a3c
    func controlsMode(forLayoutType layoutType: MusicNPLayoutType) -> UInt8 {
        let source = MusicNPLyricsPanelHooks.source
        let playingItemSupportsShowLyrics: () -> Bool = { [self] in
            guard let item = playingItem else { return false }
            return source?.playingItemSupportsShowLyrics(item) ?? false
        }
        let lyricsStateTag: (ModeData) -> UInt8 = { data in
            (data.viewController as? MusicNPMusicNowPlayingLyricsViewController)?.stateTag ?? 0
        }
        switch layoutType.rawValue {
        case 1:
            switch mode {
            case .queue: return 3
            case .lyrics(let data): return lyricsStateTag(data) != 0 ? 3 : 0
            case .regular: return 0
            }
        case 3:
            switch mode {
            case .queue: return 4
            case .lyrics: return playingItemSupportsShowLyrics() ? 4 : 0
            case .regular: return 0
            }
        default:
            switch mode {
            case .queue: return 2
            case .lyrics(let data):
                if didAppearOnce { return lyricsStateTag(data) != 0 ? 1 : 0 }
                return playingItemSupportsShowLyrics() ? 1 : 0
            case .regular: return 0
            }
        }
    }

    // 0x1006b9ed8
    func prepareMotionArtwork(forControlsMode controlsMode: UInt8) {
        guard let controls = controlsViewController else { return }
        if controls.motionArtworkAllowsSquareMotion() { return }
        guard let motionData = currentMotionData else { return }
        if !motionDataFits(motionData, size: view.bounds.size) {
            guard case .square? = motionData.keyframeData else { return }
            if controlsMode == 4 { return }
            guard let contentView = controls.artworkView else { return }
            if contentView.traitCollection.userInterfaceIdiom == .pad, !(MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) ?? false) { return }
            contentView.updateSquareMotionSnapshot()
            contentView.installSquareMotionSnapshot()
            if let snapshot = contentView.squareMotionSnapshot {
                UIView.animate(withDuration: 0.2, delay: 0.15, options: [], animations: {
                    snapshot.alpha = 0
                }, completion: nil)
            }
        } else if controlsMode != 4 {
            if !nowPlayingItemHidesAnimatedBackground() {
                animatedBackgroundView.alpha = 1.0
            }
            snapshotMorphingMotionArtwork(animated: false)
        }
    }

    // 0x1006b3d28
    func installSquareMotionContainerIfNeeded() {
        guard let controls = controlsViewController else { return }
        if controls.motionArtworkAllowsSquareMotion() { return }
        guard let motionData = currentMotionData else { return }
        if motionDataFits(motionData, size: view.bounds.size) { return }
        guard case .square? = motionData.keyframeData else { return }
        guard let contentView = controls.artworkView else { return }
        if let container = contentView.squareMotionContainerView, container.window != nil { return }
        contentView.installSquareMotionContainerView()
    }

    // 0x1006bbc4c
    func controlsCollapseAnimationDidFinish() {
        showMorphingMotionView(animated: false, false)
        installSquareMotionContainerIfNeeded()
        controlsViewController!.artworkView?.removeSquareMotionSnapshots()
        animatedBackgroundView.isHidden = false
    }

    // 0x1006bb4e4
    func applyControlsMode(hasPendingTimer: Bool, expands: Bool, modeData: ModeData) {
        let animator = UIViewPropertyAnimator(duration: 0.4, controlPoint1: CGPoint(x: 0.42, y: 0), controlPoint2: CGPoint(x: 0.58, y: 1.0), animations: nil)
        if expands {
            animator.addAnimations { modeData.containerView.alpha = 1.0 }
            let controls = controlsViewController!
            let target = controlsMode(forLayoutType: layoutType)
            if controls.mode == target {
                animator.startAnimation()
                return
            }
            if layoutType.rawValue != 3 { prepareMotionArtwork(forControlsMode: target) }
            controlsViewController!.setMode(target, animated: true)
            if layoutType.rawValue == 3 {
                animator.startAnimation()
                return
            }
            updateBackdropPause(animated: true)
            let featureEnabled = MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) ?? false
            if featureEnabled {
                if let contentView = controlsViewController!.artworkView {
                    contentView.removeSquareMotionContainerAndShowArtwork()
                }
            } else {
                morphingMotionArtworkContainer?.removeFromSuperview()
                showSquareArtwork(animated: false)
            }
            if let contentView = controlsViewController!.artworkView {
                if contentView.traitCollection.userInterfaceIdiom == .pad, !featureEnabled {
                    animator.startAnimation()
                    return
                }
                contentView.removeSquareMotionContainerAndShowArtwork()
            }
            animator.startAnimation()
            return
        }
        guard controlsViewController!.mode != 0 else { return }
        updateMotionBackgroundForPanel()
        animator.addAnimations { modeData.containerView.alpha = 0 }
        animator.addCompletion { [weak self] _ in
            self?.controlsCollapseAnimationDidFinish()
        }
        controlsViewController!.setMode(0, animated: true)
        animator.startAnimation()
    }

    // 0x1006bb2a8
    func scheduleControlsMode(hasPendingTimer: Bool, state: UInt8, modeData: ModeData) {
        if layoutType.rawValue == 3 {
            let delay: TimeInterval = state != 0 ? 1.0 : 1.5
            presentLyricsTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.applyControlsMode(hasPendingTimer: hasPendingTimer, expands: state != 0, modeData: modeData)
                }
            }
            return
        }
        applyControlsMode(hasPendingTimer: hasPendingTimer, expands: state != 0, modeData: modeData)
    }

    // 0x1006bbea0
    func cancelLyricsFullScreenTimer() {
        lyricsFullScreenTimer?.invalidate()
        lyricsFullScreenTimer = nil
        guard case .lyrics = mode, let source = MusicNPBackgroundHooks.source else { return }
        if source.syncedLyricsWantsFullScreen { setLyricsFullScreen(false) }
    }

    // 0x1006c5180
    func lyricsViewControllerStateDidChange(payload: UInt8, tag: UInt8) {
        let isTimeSynced = tag == 1 && payload != 2
        if isTimeSynced {
            startLyricsFullScreenTimer(interval: 4.0)
            FileDefaults.shared.set(true, forKey: "hasSeenTimeSyncedLyrics") // 0x1006c5180
        } else {
            cancelLyricsFullScreenTimer()
        }
        animatedBackgroundView.renderer?.isBehindLyrics = isTimeSynced
        guard case .lyrics(let data) = mode else { return }
        let hadTimer = presentLyricsTimer != nil
        presentLyricsTimer?.invalidate()
        presentLyricsTimer = nil
        scheduleControlsMode(hasPendingTimer: hadTimer, state: tag, modeData: data)
    }
}
