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
                MainActor.assumeIsolated { self?.manager.displayLinkFired() }
            })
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
            manager.relayoutLineViews()
        }
        previousBounds = view.bounds
    }

    // 0x100ee9308
    override func viewLayoutMarginsDidChange() {
        super.viewLayoutMarginsDidChange()
        if view.layoutMargins != lastSeenLayoutMargins {
            manager.relayoutLineViews()
        }
        lastSeenLayoutMargins = view.layoutMargins
    }

    // 0x100ee8254
    @objc func tapHandler(_ recognizer: UITapGestureRecognizer) {
        handleBottomTap(recognizer)
    }

    // 0x100ee80c0
    func handleBottomTap(_ recognizer: UITapGestureRecognizer) {
        guard isFullScreen, manager.mode == .regular, bottomTapAreaHeight > 0 else { return }
        let location = recognizer.location(in: view)
        if view.frame.height - bottomTapAreaHeight < location.y {
            delegate?.syncedLyricsViewControllerDidRequestControlsShown(self)
        }
    }

    // 0x100eef128
    func seek(to line: any MusicNPSyncedLyricsLine) {
        let visual = manager
        var spatial: Double = 0
        if let source = visual.manager, source.isPlayingSpatial {
            spatial = source.lyrics?.spatialOffset ?? 0
        }
        seekHandler?(line.startTime + spatial)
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

    // 0x100ee1a4c
    func elapsedTimeClosure() -> () -> Double {
        { [weak self] in self?.timingProvider?.elapsedTime ?? 0 } // 0x100eceed0
    }

    // 0x100ed040c
    func relayoutLineViews() {
        guard let controller = delegate else { return }
        if controller.currentAnimators.isEmpty {
            guard delegate != nil else { return }
            UIView.performWithoutAnimation {
                relayoutLineViews(in: controller)
            }
        } else {
            controller.currentAnimators.last?.addCompletion { [self] _ in
                relayoutLineViewsAfterAnimation()
            }
        }
    }

    // 0x100ed0720
    func relayoutLineViewsAfterAnimation() {
        guard let controller = delegate else { return }
        UIView.performWithoutAnimation {
            relayoutLineViews(in: controller)
        }
    }

    // 0x100ed08ac
    func relayoutLineViews(in controller: MusicNPSyncedLyricsViewController) {
        let hadSelected = !selectedLineViews.isEmpty
        let selectedFrame = selectedLineViews.first?.frame ?? .zero
        for lineView in lineViews {
            lineView.frame = targetFrame(for: lineView, selected: nil, previousFrame: nil)
            delegate?.didUpdateLayout(of: lineView)
        }
        guard hadSelected, let selected = selectedLineViews.first else { return }
        guard !selected.frame.equalTo(selectedFrame), let line = selected.lineLayer.line else { return }
        let target = controller.manager.lineViews[line.index]
        let offset = controller.contentOffset(forLineFrame: target.musicNP_anchoredFrame)
        controller.scrollView.setContentOffset(offset, animated: false)
    }

    // 0x100ecf0a0
    func lineViewTapped(_ lineView: MusicNPSyncedLyricsLineView) {
        delegate?.displayLink?.isEnabled = false
        needsTapHandling = true
        allowAnimateToNextLineAfterScrollTimer?.invalidate()
        allowAnimateToNextLineAfterScrollTimer = nil
        allowAnimateToNextLineAfterScroll = true
        if let content = lineView.lineLayer.contentLayer as? MusicNPSBSTextContentLayer, let textLayer = content.textLayer {
            for line in textLayer.lines {
                line.ignoreProgress = true
                DispatchQueue.main.asyncAfter(deadline: .now() + specs.metric2E0) { [weak line] in
                    line?.ignoreProgress = false
                }
                guard line.animationKind != 1, let gradient = line.layer?.gradientLayer else {
                    continue
                }
                let font = specs.titleFont as CTFont
                let lineHeight = (CTFontGetAscent(font) + CTFontGetDescent(font)) * specs.metric108 + specs.metric238 * 2
                let pad = abs(lineHeight - line.frame.height) * 0.5
                let x = line.direction == 1 ? pad + line.frame.width : -pad
                gradient.frame = CGRect(x: x, y: -pad, width: pad, height: pad * 2 + line.maxSublayerHeight)
            }
        }
        guard let tapped = lineView.lineLayer.line else { return }
        let previous = timingProvider
        var spatial: Double = 0
        if let source = manager, source.isPlayingSpatial {
            spatial = source.lyrics?.spatialOffset ?? 0
        }
        let provider = StaticTimingProvider(elapsedTime: tapped.startTime + spatial, isPaused: previous?.isPaused ?? true)
        let replaced = timingProvider
        timingProvider = provider
        timingProviderDidChange(from: replaced)
        lastTapDate = Date()
        delegate?.seek(to: tapped)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [self] in
            restoreTimingProvider(previous, ifStill: provider)
        }
    }

    // 0x100ecfc30
    func restoreTimingProvider(_ previous: (any MusicNPSyncedLyricsTimingProvider)?, ifStill provider: StaticTimingProvider) {
        guard let current = timingProvider as? StaticTimingProvider, current === provider else { return }
        let replaced = timingProvider
        timingProvider = previous
        timingProviderDidChange(from: replaced)
    }

    final class StaticTimingProvider: MusicNPSyncedLyricsTimingProvider {
        let elapsedTime: Double
        let isPaused: Bool

        init(elapsedTime: Double, isPaused: Bool) {
            self.elapsedTime = elapsedTime
            self.isPaused = isPaused
        }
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
                if controller.traitCollection.userInterfaceIdiom != .tv {
                    lineView.addAction(UIAction { [weak controller, weak lineView] _ in
                        guard let controller, let lineView else { return }
                        controller.manager.lineViewTapped(lineView)
                    }, for: .touchUpInside)
                }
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
    // 0x100ede670
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didSetTo line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, selected: Bool) {
        guard line.index < lineViews.count else { return }
        scroll(to: line, at: elapsedTime, animated: selected)
    }

    // 0x100ee03fc
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didEnterInstrumentalLine line: any MusicNPSyncedLyricsInstrumentalLine, at elapsedTime: Double) {
        guard line.index < lineViews.count else { return }
        (lineViews[line.index].lineLayer.contentLayer as? MusicNPSyncedLyricsInstrumentalContentLayer)?.update(elapsedTime: elapsedTime)
    }

    // 0x100edc888
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didBegin line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, delay: Double, immediate: Bool) {
        animate(to: line, at: elapsedTime, duration: immediate ? nil : delay)
    }

    // 0x100ee0824
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didRemoveFirstSelectedLine line: any MusicNPSyncedLyricsLine) {
        let lineView = lineViews[line.index]
        if let position = selectedLineViews.firstIndex(of: lineView) {
            selectedLineViews.remove(at: position)
        }
        let spring = lineChangeSpring(for: nil)
        if lineView.isHighlighted {
            lineView.isHighlighted = false
            lineView.cancelTracking(with: nil)
        }
        lineView.isSelected = false
        lineView.lineLayer.setSelected(false, curve: .spring(spring))
        setBlurRadius(3, of: lineView, animated: true)
        guard let first = selectedLineViews.first, let controller = delegate, let firstLine = first.lineLayer.line else {
            return
        }
        let offset = controller.contentOffset(forLineFrame: controller.manager.lineViews[firstLine.index].musicNP_anchoredFrame)
        let scrollView = controller.scrollView
        let height = controller.containerHeight > 0 ? controller.containerHeight : controller.view.frame.height
        let size = CGSize(width: controller.view.frame.width, height: height)
        let rect = CGRect(origin: scrollView.contentOffset, size: size).union(CGRect(origin: offset, size: size))
        let views = lineViews(around: firstLine, in: rect)
        // 0x100ee106c
        let update: () -> Void = { [weak self] in
            self?.updateBlur(for: views)
            controller.scrollView.contentOffset = offset
        }
        controller.performLineUpdates([MusicNPSyncedLyricsAnimationDescriptor(curve: .spring(spring), views: views, delay: 0, animations: [update], completionBlocks: [])], tracksAnimators: false)
    }

    func syncedLyricsManagerDidFinishSelectedLine(_ manager: MusicNPSyncedLyricsManager) {} // guess

    // 0x100edc8c0
    func syncedLyricsManagerDidClearSelectedLines(_ manager: MusicNPSyncedLyricsManager) {
        let message = "[SyncedLyricsDebug] deselecting all"
        Self.logger.log("\(message, privacy: .public)")
        guard mode == .regular, let controller = delegate, !controller.scrollView.isDragging else {
            return
        }
        for lineView in selectedLineViews {
            let spring = specs.lineChangeSpring(for: nil)
            if lineView.isHighlighted {
                lineView.isHighlighted = false
                lineView.cancelTracking(with: nil)
            }
            lineView.isSelected = false
            lineView.lineLayer.setSelected(false, curve: .spring(spring))
            setBlurRadius(3, of: lineView, animated: true)
        }
        selectedLineViews = []
    }
}
