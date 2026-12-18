import UIKit

extension MusicNPSyncedLyricsViewController {
    // 0x100ee9470
    func set(lyrics newLyrics: (any MusicNPSyncedLyricsSource)?, forceUpdate: Bool) {
        isSettingLyrics = true
        currentTranslation = nil
        currentTransliteration = nil
        if lyrics !== newLyrics {
            timestampLabel?.removeFromSuperview()
            timestampLabel = nil
        }
        lyrics = newLyrics
        manager.set(lyrics: newLyrics, forceUpdate: forceUpdate)
        isSettingLyrics = false
    }

    // 0x100ee5670
    func timingProviderDidChange(from old: (any MusicNPSyncedLyricsTimingProvider)?) {
        let visual = manager
        visual.timingProvider = timingProvider
        visual.timingProviderDidChange(from: old)
    }

    // 0x100ee8574
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if displayLink == nil {
            let link = UIUpdateLink(view: view)
            link.addAction(handler: { [weak self] _, _ in
                MainActor.assumeIsolated { self?._manager?.displayLinkFired() }
            }) // guess
            link.isEnabled = true
            displayLink = link
        }
        if isBackgrounded {
            manager.manager?.setElapsedTimeProvider(manager.elapsedTimeClosure(), needsUpdate: true)
            isBackgrounded = false
        }
        displayLinkResumeIfNeeded()
    }

    // 0x100ee8dac
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if view.window == nil {
            isBackgrounded = true
        }
    }

    // 0x100eed06c
    func displayLinkResumeIfNeeded() {
        displayLink?.isEnabled = !manager.shouldPauseDisplayLink()
    }

    // 0x100ee9024
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if view.bounds == previousBounds { return }
        manager.updateBlur(for: nil)
        if containerHeight == 0 {
            updateContentInsets()
        }
        if view.bounds.width != previousBounds.width {
            relayoutLineViews()
        }
        previousBounds = view.bounds
    }

    // 0x100ee9308
    override func viewLayoutMarginsDidChange() {
        super.viewLayoutMarginsDidChange()
        if view.layoutMargins != lastSeenLayoutMargins {
            relayoutLineViews()
        }
        lastSeenLayoutMargins = view.layoutMargins
    }

    // 0x100ed040c
    func relayoutLineViews() {
        let visual = manager
        UIView.performWithoutAnimation {
            var previous: CGRect?
            for lineView in visual.lineViews {
                let frame = visual.targetFrame(for: lineView, selected: nil, previousFrame: previous)
                lineView.setFrame(frame, animator: nil)
                didUpdateLayout(of: lineView)
                previous = frame
            }
        } // guess
    }

    @objc func tapHandler(_ recognizer: UITapGestureRecognizer) {} // guess

    // guess
    func lineViewTapped(_ lineView: MusicNPSyncedLyricsLineView) {
        guard let line = lineView.lineLayer.line, !ignoreTaps else { return }
        seekHandler?(line.startTime)
    }
}

extension MusicNPSyncedLyricsVisualExperienceManager {
    // 0x100eceb54
    func set(lyrics newLyrics: (any MusicNPSyncedLyricsSource)?, forceUpdate: Bool) {
        if !forceUpdate, lyrics === newLyrics {
            return
        }
        delegate?.cancelLineUpdateAnimations()
        lyrics = newLyrics
        selectedLineViews = []
        guard newLyrics != nil else {
            delegate?.displayLink?.isEnabled = false
            manager = nil
            return
        }
        if !specs.isStatic {
            createManager()
        }
        createLineViews()
        manager?.setElapsedTimeProvider(elapsedTimeClosure(), needsUpdate: true)
        delegate?.displayLink?.isEnabled = !shouldPauseDisplayLink()
    }

    func elapsedTimeClosure() -> () -> Double {
        { [weak self] in self?.timingProvider?.elapsedTime ?? 0 } // guess
    }

    // 0x100ecdf34
    func timingProviderDidChange(from old: (any MusicNPSyncedLyricsTimingProvider)?) {
        guard let provider = timingProvider else {
            manager?.setElapsedTimeProvider(nil, needsUpdate: false)
            delegate?.displayLink?.isEnabled = !shouldPauseDisplayLink()
            return
        }
        var needsUpdate = mode == .tracking || old == nil || abs((old?.elapsedTime ?? 0) - provider.elapsedTime) > 0.5
        if let tapped = lastTapDate, Date().timeIntervalSince(tapped) < 1.0 {
            needsUpdate = false
        } else {
            lastTapDate = nil
        }
        _ = needsUpdate
        manager?.setElapsedTimeProvider(elapsedTimeClosure(), needsUpdate: true)
        delegate?.displayLink?.isEnabled = !shouldPauseDisplayLink()
    }

    // 0x100ed1e64
    func shouldPauseDisplayLink() -> Bool {
        guard lyrics != nil, let controller = delegate, !controller.isBackgrounded else {
            return true
        }
        guard let provider = timingProvider else {
            return true
        }
        return provider.isPaused ? true : (mode == .tracking)
    }

    // 0x100ed73a8
    func createManager() {
        let created = MusicNPSyncedLyricsManager(
            lyrics: lyrics,
            configuration: MusicNPSyncedLyricsManagerConfiguration(
                transitionDuration: { [weak self] value in self?.lineChangeSpring(for: value).duration ?? 0 },
                lookahead: specs.metric2E8,
                endTolerance: specs.metricC0))
        created.delegate = self
        created.isPlayingSpatial = delegate?.isPlayingSpatial ?? false
        manager = created
    }

    // 0x100ed83c8
    func createLineViews() {
        guard let lyrics, let controller = delegate else { return }
        let lines = lyrics.lines
        var previous: CGRect?
        for (index, line) in lines.enumerated() {
            let lineView: MusicNPSyncedLyricsLineView
            let isNew = index >= lineViews.count
            if isNew {
                lineView = MusicNPSyncedLyricsLineView(lineLayer: MusicNPSyncedLyricsLineLayer(specs: specs, line: line))
            } else {
                lineView = lineViews[index]
            }
            let alignment: NSTextAlignment
            if lyrics.vocalistsType == .single && !specs.flag60 {
                alignment = NSTextAlignment(rawValue: Int(specs.metric58)) ?? .natural
            } else {
                alignment = .natural // guess
            }
            let layer = lineView.lineLayer
            layer.transliteratedLine = nil
            layer.translatedLine = (line as? MusicNPBackroomSyncedLine).flatMap { source in
                source.translation.map { MusicNPBackroomSyncedLine(startTime: source.startTime, endTime: source.endTime, index: source.index, text: $0, words: []) }
            }
            layer.line = line
            layer.alignment = alignment
            layer.isScrolling = true
            let frame = targetFrame(for: lineView, selected: nil, previousFrame: previous)
            lineView.setFrame(frame, animator: nil)
            controller.didUpdateLayout(of: lineView)
            previous = frame
            if isNew {
                controller.scrollView.addSubview(lineView)
                lineViews.append(lineView)
                lineView.addAction(UIAction { [weak controller, weak lineView] _ in
                    guard let controller, let lineView else { return }
                    controller.lineViewTapped(lineView)
                }, for: .touchUpInside)
                if specs.isStatic {
                    lineView.isUserInteractionEnabled = false
                }
            }
        }
        while lineViews.count > lines.count {
            lineViews.removeLast().removeFromSuperview()
        }
        updateBlur(for: nil)
        controller.updateContentInsets()
        if specs.isStatic {
            controller.scrollView.contentOffset = CGPoint(x: 0, y: -controller.scrollView.contentInset.top)
        }
    }
}

extension MusicNPSyncedLyricsVisualExperienceManager: MusicNPSyncedLyricsManagerDelegate {
    // 0x100ede670 // guess
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didSetTo line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, selected: Bool) {
        guard line.index < lineViews.count else { return }
        scroll(to: line, at: elapsedTime, animated: selected)
    }

    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didEnterInstrumentalLine line: any MusicNPSyncedLyricsInstrumentalLine, at elapsedTime: Double) {
        guard line.index < lineViews.count else { return }
        instrumentalBreakVisibleView = lineViews[line.index] // guess
    }

    // 0x100ed3af8
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didBegin line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, delay: Double, immediate: Bool) {
        guard line.index < lineViews.count else { return }
        animate(to: line, at: elapsedTime, duration: immediate ? nil : delay) // guess
    }

    func syncedLyricsManagerDidRemoveFirstSelectedLine(_ manager: MusicNPSyncedLyricsManager) {
        if !selectedLineViews.isEmpty { selectedLineViews.removeFirst() } // guess
    }

    func syncedLyricsManagerDidFinishSelectedLine(_ manager: MusicNPSyncedLyricsManager) {} // guess

    func syncedLyricsManagerDidClearSelectedLines(_ manager: MusicNPSyncedLyricsManager) {
        selectedLineViews = [] // guess
    }
}
