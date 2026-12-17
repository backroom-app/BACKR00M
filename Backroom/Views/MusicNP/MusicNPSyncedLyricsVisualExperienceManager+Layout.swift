import UIKit
import os

extension MusicNPSyncedLyricsVisualExperienceManager {
    // 0x100edb63c
    static let logger = Logger(subsystem: "com.apple.amp.Music", category: "SyncedLyricsVisualExperienceManager")

    // 0x100ed7808
    func targetFrame(for lineView: MusicNPSyncedLyricsLineView, selected: Bool?, previousFrame: CGRect?) -> CGRect {
        guard let controller = delegate else {
            return .zero
        }
        let margins = controller.view.layoutMargins
        let width = controller.scrollView.frame.width - margins.left - margins.right
        guard width > 0 else {
            return .zero
        }
        let line = lineView.lineLayer.line
        var factor: CGFloat = 1
        if line is any MusicNPSyncedLyricsTextLine {
            if lyrics == nil || lyrics?.vocalistsType != .single {
                factor = specs.vocalGroupWidthCoefficient
            }
        }
        let fittingWidth = width * factor
        var height: CGFloat
        let fitting = CGSize(width: fittingWidth, height: .infinity)
        if let selected {
            height = lineView.lineLayer.contentLayer?.size(selected: selected, fitting: fitting).height ?? 0
        } else {
            height = lineView.sizeThatFits(fitting).height
        }
        if let line, line is any MusicNPSyncedLyricsInstrumentalLine {
            height = 0
            if !specs.isStatic, let visible = instrumentalBreakVisibleView, visible.lineLayer.line?.index == line.index {
                height = specs.instrumentalBreakViewHeight
            }
        }
        var x: CGFloat
        switch lineView.lineLayer.alignment.rawValue {
        case 1:
            x = (width - fittingWidth) * 0.5
        case 2:
            x = width * (1 - factor)
        default:
            x = 0
        }
        var y: CGFloat
        let index = line?.index ?? 0
        if index != 0 {
            let previous = previousFrame ?? lineViews[index - 1].frame
            y = previous.maxY
            if previous.height > 0 {
                y += specs.lineSpacing
            }
            if specs.isStatic {
                if let text = line as? any MusicNPSyncedLyricsTextLine {
                    if text.isFirstLineOfParagraph, let lyrics, let original = lyrics.originalLines.first(where: { $0.startTime == text.startTime && $0.endTime == text.endTime && $0.text == text.text }), original.index > 0 {
                        y += specs.staticTopContentInset
                    }
                } else if line is any MusicNPSyncedLyricsSongwritersLine {
                    y += specs.staticTopContentInset
                }
            }
        } else if specs.anchorMode >> 6 >= 2 {
            y = abs(controller.contentOffset(forLineFrame: CGRect(x: 0, y: 0, width: fittingWidth, height: height)).y)
        } else {
            y = specs.firstLineStartingPosition
        }
        x += margins.left
        return CGRect(x: x, y: y, width: fittingWidth, height: height)
    }

    // 0x100ede670 // guess
    func scroll(to line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, animated: Bool) {
        guard let controller = delegate else {
            return
        }
        let lineView = lineViews[line.index]
        guard let lineData = lineView.lineLayer.line else {
            return
        }
        let target = controller.manager.lineViews[lineData.index]
        var offset = controller.contentOffset(forLineFrame: target.musicNP_anchoredFrame)
        let selected = selectedLineViews.contains(lineView)
        if mode == .tracking && !selected {
            controller.cancelLineUpdateAnimations()
            let views = controller.visibleLineViews()
            let jump = offset
            let actions: [() -> Void] = [{
                if let controller = self.delegate {
                    controller.scrollView.contentOffset = jump
                }
                for view in views {
                    view.frame = self.targetFrame(for: view, selected: nil, previousFrame: nil)
                    self.delegate?.didUpdateLayout(of: view)
                }
            }]
            if animated {
                select(lineData, curve: .linear(duration: 0.25), deselectingOthers: true, startsInstrumentalBreak: true)
            }
            controller.performLineUpdates([MusicNPSyncedLyricsAnimationDescriptor(curve: .linear(duration: 0.25), views: views, delay: 0, animations: actions, completionBlocks: [])], tracksAnimators: false)
            return
        }
        let scrollView = controller.scrollView
        var height = controller.containerHeight > 0 ? controller.containerHeight : controller.view.frame.height
        var visibleRect = CGRect(x: scrollView.contentOffset.x, y: scrollView.contentOffset.y, width: controller.view.frame.width, height: height)
        if visibleRect.intersects(target.frame), !(lineData is any MusicNPSyncedLyricsSongwritersLine), animated {
            controller.cancelLineUpdateAnimations()
            animate(to: line, at: elapsedTime, duration: nil)
            return
        }
        if let instrumental = lineData as? any MusicNPSyncedLyricsInstrumentalLine {
            let breakView = lineViews[instrumental.index]
            if let content = breakView.lineLayer.contentLayer as? MusicNPSyncedLyricsInstrumentalContentLayer {
                instrumentalBreakVisibleView = breakView
                if selected {
                    content.update(elapsedTime: elapsedTime)
                } else {
                    content.start(at: elapsedTime)
                }
            }
        }
        if !selected && animated {
            select(lineData, curve: nil, deselectingOthers: true, startsInstrumentalBreak: false)
        }
        let frame = targetFrame(for: target, selected: nil, previousFrame: nil)
        if frame.height != target.frame.height {
            for index in lineData.index..<lineViews.count {
                let view = lineViews[index]
                view.frame = targetFrame(for: view, selected: nil, previousFrame: nil)
                delegate?.didUpdateLayout(of: view)
            }
            offset = controller.contentOffset(forLineFrame: controller.manager.lineViews[lineData.index].musicNP_anchoredFrame)
        }
        controller.cancelLineUpdateAnimations()
        scrollView.contentOffset = offset
        for view in hiddenLineViews {
            view.alpha = 1
            hiddenLineViews.remove(view)
        }
        guard mode == .regular else {
            return
        }
        height = controller.containerHeight > 0 ? controller.containerHeight : controller.view.frame.height
        visibleRect = CGRect(x: scrollView.contentOffset.x, y: scrollView.contentOffset.y, width: controller.view.frame.width, height: height)
        let views = lineViews(around: lineData, in: visibleRect)
        updateBlur(for: views)
        if specs.hidePreviousLines {
            for view in views where (view.lineLayer.line?.index ?? 0) < line.index {
                view.alpha = 0
                hiddenLineViews.insert(view)
            }
        }
    }

    // 0x100ed8fa0 // guess
    func select(_ line: any MusicNPSyncedLyricsLine, curve: MusicNPLayerPropertyAnimator.AnimationCurve?, deselectingOthers: Bool, startsInstrumentalBreak: Bool) {
        let lineView = lineViews[line.index]
        if deselectingOthers {
            for selected in selectedLineViews where selected != lineView {
                if selected.isHighlighted {
                    selected.isHighlighted = false
                    selected.cancelTracking(with: nil)
                }
                selected.isSelected = false
                selected.lineLayer.setSelected(false, curve: curve)
            }
            selectedLineViews = []
        }
        if lineView.isHighlighted {
            lineView.isHighlighted = false
            lineView.cancelTracking(with: nil)
        }
        lineView.isSelected = true
        lineView.lineLayer.setSelected(true, curve: curve)
        updateProgress(of: lineView, animated: curve != nil)
        if let content = lineView.lineLayer.contentLayer as? MusicNPSyncedLyricsInstrumentalContentLayer {
            instrumentalBreakVisibleView = lineView
            if startsInstrumentalBreak {
                var elapsed: Double = 0
                if let manager, let provider = manager.elapsedTimeProvider {
                    elapsed = provider() - (manager.isPlayingSpatial ? (manager.lyrics?.spatialOffset ?? 0) : 0)
                }
                content.start(at: elapsed)
            }
        }
        setBlurRadius(0, of: lineView, animated: true)
        selectedLineViews.append(lineView)
        let message = "[SyncedLyricsDebug] selecting line \(line)"
        Self.logger.log("\(message, privacy: .public)")
    }

    // 0x100ed76cc
    func updateProgress(of lineView: MusicNPSyncedLyricsLineView, animated: Bool) {
        guard let content = lineView.lineLayer.contentLayer as? MusicNPSBSTextContentLayer else {
            return
        }
        guard let manager, let provider = manager.elapsedTimeProvider else {
            return
        }
        let elapsed = provider()
        let offset = manager.isPlayingSpatial ? (manager.lyrics?.spatialOffset ?? 0) : 0
        content.setProgress(elapsed - offset, animated: animated)
    }

    // 0x100ed9a58
    func setBlurRadius(_ radius: CGFloat, of lineView: MusicNPSyncedLyricsLineView, animated: Bool) {
        if !specs.lineBlurEnabled || delegate == nil || delegate?.traitCollection.accessibilityContrast == .high, radius > 0 {
            return
        }
        lineView.lineLayer.setBlurRadius(radius > 4 ? 4 : radius, animated: animated)
        if radius == 0 {
            blurredLineViews.remove(lineView)
        } else {
            blurredLineViews.insert(lineView)
        }
    }

    // 0x100eddc74
    func animate(to line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, duration: Double?) {
        guard let controller = delegate else {
            return
        }
        let message = "[SyncedLyricsDebug] animating to \(line)"
        Self.logger.log("\(message, privacy: .public)")
        let lineView = lineViews[line.index]
        let scrollView = controller.scrollView
        let visibleRect = CGRect(x: scrollView.contentOffset.x, y: scrollView.contentOffset.y, width: controller.view.frame.width, height: controller.containerHeight > 0 ? controller.containerHeight : controller.view.frame.height)
        var needsJump = false
        if !visibleRect.intersects(lineView.frame) {
            needsJump = !selectedLineViews.contains { $0.frame.intersects(visibleRect) }
        }
        let tapped = needsTapHandling ? specs.snapScrollToLines : false
        if mode != .tracking, !(needsJump || (scrollView.isDragging && !tapped)), allowAnimateToNextLineAfterScroll {
            if tapped {
                controller.cancelLineUpdateAnimations()
            }
            guard let current = lineView.lineLayer.line else {
                return
            }
            let offset = controller.contentOffset(forLineFrame: controller.manager.lineViews[current.index].musicNP_anchoredFrame)
            animateLineChange(to: current, contentOffset: offset, at: elapsedTime, duration: duration, tapped: needsTapHandling, false)
            needsTapHandling = false
            return
        }
        let spring = lineChangeSpring(for: duration)
        select(line, curve: .spring(spring), deselectingOthers: true, startsInstrumentalBreak: true)
        let views = controller.visibleLineViews()
        // 0x100edc660
        let layout: () -> Void = {
            for view in views {
                _ = MusicNPLayerPropertyAnimator(delay: 0, layers: [], animationCurve: .spring(spring))
                view.frame = self.targetFrame(for: view, selected: nil, previousFrame: nil)
                self.delegate?.didUpdateLayout(of: view)
            }
        }
        controller.performLineUpdates([MusicNPSyncedLyricsAnimationDescriptor(curve: .spring(spring), views: views, delay: 0, animations: [layout], completionBlocks: [])], tracksAnimators: true)
    }

    // 0x100ed7580
    func lineChangeSpring(for duration: Double?) -> MusicNPSyncedLyricsSpring {
        if lyrics?.type == .timedWords {
            return specs.lineChangeSpring(for: duration)
        }
        let values = specs.lineChangeSpringTimingParametersValues
        let animation = CASpringAnimation()
        animation.mass = values.mass
        animation.stiffness = values.stiffness
        animation.damping = values.damping
        return MusicNPSyncedLyricsSpring(mass: values.mass, stiffness: values.stiffness, damping: values.damping, initialVelocity: 0, isEnabled: true, duration: animation.settlingDuration)
    }

    // 0x100ed96a4
    func lineViews(around line: any MusicNPSyncedLyricsLine, in rect: CGRect) -> [MusicNPSyncedLyricsLineView] {
        var views: [MusicNPSyncedLyricsLineView] = []
        let index = line.index
        var before = index
        while before >= 0 {
            let view = lineViews[before]
            guard view.frame.intersects(rect) else {
                break
            }
            views.append(view)
            before -= 1
        }
        var after = index + 1
        while after < lineViews.count {
            let view = lineViews[after]
            guard view.frame.intersects(rect) else {
                break
            }
            views.append(view)
            after += 1
        }
        return views.sorted { ($0.lineLayer.line?.index ?? 0) < ($1.lineLayer.line?.index ?? 0) }
    }
}

extension MusicNPLyricsSpecs {
    // 0x100ec9bf8
    func lineChangeSpring(for duration: Double?) -> MusicNPSyncedLyricsSpring {
        guard let duration else {
            let values = lineChangeSpringTimingParametersValues
            let animation = CASpringAnimation()
            animation.mass = values.mass
            animation.stiffness = values.stiffness
            animation.damping = values.damping
            return MusicNPSyncedLyricsSpring(mass: values.mass, stiffness: values.stiffness, damping: values.damping, initialVelocity: 0, isEnabled: true, duration: animation.settlingDuration)
        }
        var progress = ((duration > 0.75 ? 0.75 : duration) + -0.2) / 0.55
        progress = duration >= 0.2 ? progress : 0
        return MusicNPSyncedLyricsSpring(dampingRatio: (1 - progress) * 0.12 + 0.78, response: progress * 0.27 + 0.48)
    }
}
