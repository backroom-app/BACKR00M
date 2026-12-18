import UIKit

struct MusicNPSyncedLyricsLinePositionAnimationDescriptor {
    var animationDescriptor: MusicNPSyncedLyricsAnimationDescriptor
    var lineView: MusicNPSyncedLyricsLineView
    var deltaY: CGFloat
}

extension MusicNPSyncedLyricsVisualExperienceManager {
    // 0x100ed3af8
    func animateLineChange(to line: any MusicNPSyncedLyricsLine, contentOffset: CGPoint, at elapsedTime: Double, duration: Double?, tapped: Bool, _ flag: Bool) {
        guard let controller = delegate else {
            return
        }
        if controller.lineUpdateAnimationData != nil {
            controller.cancelLineUpdateAnimations()
        }
        var target = contentOffset
        let scrollView = controller.scrollView
        let rect = CGRect(x: scrollView.contentOffset.x, y: scrollView.contentOffset.y, width: controller.view.frame.width, height: controller.containerHeight > 0 ? controller.containerHeight : controller.view.frame.height)
        var shift = target.y - scrollView.contentOffset.y
        let views = lineViews(around: line, in: rect.union(rect.offsetBy(dx: 0, dy: shift)))
        let lineView = lineViews[line.index]
        var spring: MusicNPSyncedLyricsSpring
        if duration != nil, lyrics?.type == .timedWords {
            spring = lineChangeSpring(for: duration)
        } else if tapped {
            let animation = CASpringAnimation()
            animation.mass = 2
            animation.stiffness = 260
            animation.damping = 50
            spring = MusicNPSyncedLyricsSpring(mass: 2, stiffness: 260, damping: 50, initialVelocity: 0, isEnabled: true, duration: animation.settlingDuration)
        } else {
            spring = lineChangeSpring(for: duration)
        }
        let endTime = line.endTime
        var checksBreak = true
        if tapped {
            checksBreak = !specs.snapScrollToLines
        } else {
            let end = endTime - specs.metricC0
            if end < elapsedTime + (spring.duration ?? 0) {
                Self.logger.log("[SyncedLyricsDebug] Yikes the duration hack has been used 🫣")
                spring.duration = end - elapsedTime
            }
        }
        var endedBreak = false
        if checksBreak, let visible = instrumentalBreakVisibleView, let content = visible.lineLayer.contentLayer as? MusicNPSyncedLyricsInstrumentalContentLayer, visible.lineLayer.line!.index + 1 == line.index {
            instrumentalBreakVisibleView = nil
            let breakFrame = targetFrame(for: visible, selected: nil, previousFrame: nil)
            let frame = targetFrame(for: lineView, selected: true, previousFrame: breakFrame)
            let offset = controller.contentOffset(forLineFrame: frame)
            if frame.height != lineView.frame.height && specs.anchorMode >> 6 == 2 {
                shift += (frame.height - lineView.frame.height) * 0.5
            }
            target = offset
            content.cancelAnimations()
            endedBreak = true
        }
        if abs(shift) < 1 {
            shift = 0
        }
        if line is any MusicNPSyncedLyricsInstrumentalLine {
            var updates: [MusicNPSyncedLyricsAnimationDescriptor] = []
            for (i, view) in views.enumerated() {
                let delay = specs.lineDelay * Double(max(i, 1) - 1)
                let deltaY = shift
                var descriptor = MusicNPSyncedLyricsAnimationDescriptor(curve: .spring(spring), views: [view], delay: delay, animations: [{
                    // 0x100ed9b8c
                    if line.index < (view.lineLayer.line?.index ?? 0) {
                        view.frame.origin.y += (self.specs.instrumentalBreakViewHeight + self.specs.lineSpacing) - deltaY
                    } else {
                        view.frame.origin.y -= deltaY
                    }
                    if self.specs.hidePreviousLines, (view.lineLayer.line?.index ?? 0) < line.index {
                        view.alpha = 0
                        self.hiddenLineViews.insert(view)
                    }
                }], completionBlocks: [])
                if view.lineLayer.line?.index == line.index {
                    select(line, curve: .spring(spring), deselectingOthers: true, startsInstrumentalBreak: false)
                    if let content = view.lineLayer.contentLayer as? MusicNPSyncedLyricsInstrumentalContentLayer {
                        descriptor.animations.append {
                            // 0x100ed9db4
                            view.frame = self.targetFrame(for: view, selected: nil, previousFrame: nil)
                            self.delegate?.didUpdateLayout(of: view)
                            if view.lineLayer.line?.index == 0 {
                                view.frame.origin.y -= deltaY
                            }
                        }
                        descriptor.completionBlocks = [{ content.start(at: elapsedTime) }]
                    }
                }
                if i == views.count - 1 {
                    let offset = target
                    descriptor.completionBlocks.append {
                        // 0x100ed9ecc
                        for each in views {
                            each.frame.origin.y += deltaY
                        }
                        for index in (view.lineLayer.line?.index ?? 0)..<self.lineViews.count {
                            let each = self.lineViews[index]
                            each.frame = self.targetFrame(for: each, selected: nil, previousFrame: nil)
                            self.delegate?.didUpdateLayout(of: each)
                        }
                        self.delegate?.scrollView.contentOffset = offset
                        let message = "[SyncedLyricsDebug] animateInstrumentalStart: scrolling to \(offset) for \(line)"
                        Self.logger.log("\(message, privacy: .public)")
                    }
                }
                updates.append(descriptor)
            }
            if let controller = delegate {
                controller.performLineUpdates(updates, tracksAnimators: true)
            }
            updateBlur(for: views)
            return
        }
        if endedBreak {
            var updates: [MusicNPSyncedLyricsAnimationDescriptor] = []
            for (i, view) in views.enumerated() {
                var nextShift = shift
                if view.lineLayer.line?.index == line.index {
                    let before = view.frame
                    select(line, curve: .spring(spring), deselectingOthers: true, startsInstrumentalBreak: true)
                    let frame = targetFrame(for: view, selected: nil, previousFrame: nil)
                    if frame.height != before.height {
                        view.frame = CGRect(x: view.frame.minX, y: view.frame.minY, width: view.frame.width, height: frame.height)
                        nextShift = shift - (frame.height - before.height)
                    }
                }
                let delay = specs.lineDelay * Double(max(i, 1) - 1)
                let deltaY = shift
                var descriptor = MusicNPSyncedLyricsAnimationDescriptor(curve: .spring(spring), views: [view], delay: delay, animations: [{
                    // 0x100eda470
                    var move = deltaY
                    if (view.lineLayer.line?.index ?? 0) < line.index {
                        move = deltaY - (self.specs.instrumentalBreakViewHeight + self.specs.lineSpacing)
                    }
                    view.frame.origin.y -= move
                }], completionBlocks: [])
                if i == views.count - 1 {
                    let offset = target
                    descriptor.completionBlocks.append {
                        // 0x100eda59c
                        for index in (views[0].lineLayer.line?.index ?? 0)..<self.lineViews.count {
                            let each = self.lineViews[index]
                            each.frame = self.targetFrame(for: each, selected: nil, previousFrame: nil)
                            self.delegate?.didUpdateLayout(of: each)
                        }
                        self.delegate?.scrollView.contentOffset = offset
                        let message = "[SyncedLyricsDebug] animateInstrumentalEnd: scrolling to \(offset) for \(line)"
                        Self.logger.log("\(message, privacy: .public)")
                    }
                }
                updates.append(descriptor)
                shift = nextShift
            }
            if let controller = delegate {
                controller.performLineUpdates(updates, tracksAnimators: true)
            }
            updateBlur(for: views)
            return
        }
        let frames = views.map(\.frame)
        var heightChanged = false
        var previousFrame: CGRect?
        var shifted = false
        var updates: [MusicNPSyncedLyricsAnimationDescriptor] = []
        var lineUpdates: [MusicNPSyncedLyricsLinePositionAnimationDescriptor] = []
        let fade = MusicNPLayerPropertyAnimator.AnimationCurve.timingFunction(c1x: 0.17, c1y: 0, c2x: 0.83, c2y: 1.0, duration: 0.28)
        for (i, view) in views.enumerated() {
            let fitted = targetFrame(for: view, selected: view == lineView, previousFrame: previousFrame)
            var frame = fitted
            if i == 0 {
                frame.origin.y = fitted.minY - shift
            }
            let viewIndex = view.lineLayer.line?.index ?? 0
            if frames[i].height != fitted.height {
                heightChanged = true
                if !flag {
                    shifted = shifted || viewIndex < line.index
                }
            }
            if !flag, viewIndex == line.index {
                if shifted {
                    controller.cancelLineUpdateAnimations()
                    frame.origin.y += shift
                    let offset = controller.contentOffset(forLineFrame: frame)
                    for index in 0..<i {
                        views[index].frame = frames[index]
                    }
                    animateLineChange(to: line, contentOffset: offset, at: elapsedTime, duration: duration, tapped: tapped, true)
                    updateBlur(for: views)
                    return
                }
            }
            var base = specs.lineDelay
            var step = i
            if shift < 0 {
                base = specs.lineDelay * 0.5
                step = (views.count - 1) - i
            }
            var lineUpdate: MusicNPSyncedLyricsAnimationDescriptor?
            if shifted {
                view.frame = frame
            } else {
                let delay = base * Double(max(step - 1, 0))
                let position = frame
                lineUpdate = MusicNPSyncedLyricsAnimationDescriptor(curve: .spring(spring), views: [view], delay: delay, animations: [{ [weak view] in
                    // 0x100ed6158
                    view?.frame.origin = position.origin
                }], completionBlocks: [])
                let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [], animationCurve: .spring(spring))
                animator.delay = delay
                view.setFrame(CGRect(origin: view.frame.origin, size: frame.size), animator: animator)
            }
            updates.append(MusicNPSyncedLyricsAnimationDescriptor(curve: fade, views: [view], delay: 0, animations: [{ [weak view] in
                // 0x100ed61e4
                guard let view, self.specs.hidePreviousLines, (view.lineLayer.line?.index ?? 0) < line.index else {
                    return
                }
                view.alpha = 0
                self.hiddenLineViews.insert(view)
            }], completionBlocks: []))
            if i == views.count - 1, lineUpdate != nil {
                let last = views.count - 1
                let deltaY = shift
                lineUpdate?.completionBlocks.append {
                    // 0x100ed6358
                    for each in views {
                        each.frame.origin.y += deltaY
                    }
                    if heightChanged {
                        let rest = self.lineViews[(last + 1)..<self.lineViews.count]
                        let message = "[SyncedLyricsDebug] animate(line: Adjusting \(rest.count) lines"
                        Self.logger.log("\(message, privacy: .public)")
                        for each in rest {
                            each.frame = self.targetFrame(for: each, selected: nil, previousFrame: nil)
                            self.delegate?.didUpdateLayout(of: each)
                        }
                    }
                    self.delegate?.scrollView.contentOffset = target
                    let message = "[SyncedLyricsDebug] animate(line: scrolling to \(target) for \(line)"
                    Self.logger.log("\(message, privacy: .public)")
                    if let visible = self.instrumentalBreakVisibleView {
                        self.instrumentalBreakVisibleView = nil
                        _ = self.scrollUpdates(from: visible, to: self.lineViews[line.index])
                    }
                }
            }
            if let lineUpdate {
                lineUpdates.append(MusicNPSyncedLyricsLinePositionAnimationDescriptor(animationDescriptor: lineUpdate, lineView: view, deltaY: shift))
            }
            previousFrame = frame
        }
        var curve: MusicNPLayerPropertyAnimator.AnimationCurve?
        if let index = views.firstIndex(of: lineView), index < lineUpdates.count {
            curve = fade
        }
        select(line, curve: curve, deselectingOthers: true, startsInstrumentalBreak: true)
        controller.performLineUpdates(updates, tracksAnimators: true)
        controller.performLinePositionUpdates(lineUpdates)
        controller.endScrollModeAfterLineChange()
        updateBlur(for: views)
    }
}

extension MusicNPSyncedLyricsViewController {
    // 0x100eefabc
    func performLinePositionUpdates(_ updates: [MusicNPSyncedLyricsLinePositionAnimationDescriptor]) {
        var descriptors: [MusicNPSyncedLyricsAnimationDescriptor] = []
        for update in updates {
            var descriptor = update.animationDescriptor
            descriptor.animations.append {
                // 0x100ef0024
                if let label = self.timestampLabel, let line = label.line, line.index == update.lineView.lineLayer.line?.index {
                    label.frame.origin.y -= update.deltaY
                    label.alpha = 0
                }
                if let disclaimer = self.automaticallyCreatedDisclaimerLabel, update.lineView.lineLayer.line?.index == self.manager.lineViews.count - 1 {
                    disclaimer.frame.origin.y -= update.deltaY
                }
            }
            if let disclaimer = automaticallyCreatedDisclaimerLabel, update.lineView.lineLayer.line?.index == manager.lineViews.count - 1 {
                descriptor.completionBlocks.append {
                    // 0x100ef5008
                    disclaimer.frame.origin.y += update.deltaY
                }
            }
            descriptors.append(descriptor)
        }
        performLineUpdates(descriptors, tracksAnimators: true)
    }

    // 0x100eef074
    func endScrollModeAfterLineChange() {
        if manager.mode == .scroll {
            manager.mode = .regular
            delegate?.syncedLyricsViewControllerDidLeaveScrollMode(self)
        }
    }
}

extension MusicNPSyncedLyricsLineView {
    // 0x100ee2118
    func setFrame(_ frame: CGRect, animator: MusicNPLayerPropertyAnimator?) {
        if let animator {
            layoutAnimator = animator
            animator.addAnimations(to: lineLayer) { [self] in
                lineLayer.musicNPSetUntransformedFrame(CGRect(x: 0, y: 0, width: frame.width, height: frame.height))
                _ = lineLayer.perform(NSSelectorFromString("layoutBelowIfNeeded"))
            }
            animator.addCompletion { [weak self] in
                if self?.layoutAnimator === animator {
                    self?.layoutAnimator = nil
                }
            }
            animator.startAnimation(afterDelay: nil)
        } else {
            lineLayer.musicNPSetUntransformedFrame(CGRect(x: 0, y: 0, width: frame.width, height: frame.height))
            _ = lineLayer.perform(NSSelectorFromString("layoutBelowIfNeeded"))
        }
        self.frame = frame
    }
}

extension MusicNPLayerPropertyAnimator {
    // 0x100e64538
    func addAnimations(to layer: CALayer, _ animation: @escaping () -> Void) {
        addAnimations(for: [layer], animation)
    }
}
