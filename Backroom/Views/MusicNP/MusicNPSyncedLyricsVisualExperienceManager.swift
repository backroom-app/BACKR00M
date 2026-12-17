import UIKit

@MainActor
final class MusicNPSyncedLyricsVisualExperienceManager {
    weak var delegate: MusicNPSyncedLyricsVisualExperienceManagerDelegate?
    var manager: MusicNPSyncedLyricsManager?
    var specs: MusicNPLyricsSpecs
    var lyrics: (any MusicNPSyncedLyricsSource)?
    var timingProvider: (any MusicNPSyncedLyricsTimingProvider)?
    var mode: MusicNPSyncedLyricsMode = .regular
    var allowAnimateToNextLineAfterScroll: Bool = true
    var lineViews: [MusicNPSyncedLyricsLineView] = []
    var selectedLineViews: [MusicNPSyncedLyricsLineView] = []
    var blurredLineViews: Set<MusicNPSyncedLyricsLineView> = []
    var hiddenLineViews: Set<MusicNPSyncedLyricsLineView> = []
    var instrumentalBreakVisibleView: MusicNPSyncedLyricsLineView?
    var needsTapHandling: Bool = false
    var lastTapDate: Date?
    var allowAnimateToNextLineAfterScrollTimer: Timer?
    weak var controller: MusicNPSyncedLyricsViewController?

    init(specs: MusicNPLyricsSpecs) {
        self.specs = specs
    }

    // 0x100ecff70
    func displayLinkFired() {
        guard let controller = controller else {
            return
        }
        for lineView in lineViews {
            guard let content = lineView.lineLayer.contentLayer as? MusicNPSBSTextContentLayer else {
                continue
            }
            guard let manager = manager, let provider = manager.elapsedTimeProvider else {
                continue
            }
            let now = provider()
            let offset = manager.isPlayingSpatial ? (lyrics?.spatialOffset ?? 0) : 0
            let progress = now - offset
            if progress == content.progress {
                continue
            }
            content.progress = progress
            if let textLayer = content.textLayer, textLayer.progress != progress {
                let behind = progress < textLayer.progress && textLayer.progress - progress < 0.5
                if !behind {
                    textLayer.progress = progress
                    textLayer.setProgress(progress, animated: true)
                }
            }
            if let background = content.backgroundTextLayer, background.progress != progress {
                let behind = progress < background.progress && background.progress - progress < 0.5
                if !behind {
                    background.progress = progress
                    background.setProgress(progress, animated: true)
                }
            }
        }
        if !controller.currentAnimators.isEmpty {
            return
        }
        if let pending = instrumentalBreakVisibleView {
            if let last = selectedLineViews.last {
                if !selectedLineViews.contains(pending) {
                    instrumentalBreakVisibleView = nil
                    _ = scrollUpdates(from: pending, to: last)
                    pending.lineLayer.startScrolling()
                }
            }
        }
        if manager != nil {
            manager?.update()
        }
    }

    // 0x100edaab4
    func scrollUpdates(from previous: MusicNPSyncedLyricsLineView, to current: MusicNPSyncedLyricsLineView) -> [MusicNPSyncedLyricsLineUpdate] {
        guard let controller = controller else {
            return []
        }
        let scrollView = controller.scrollView
        let previousLine = previous.lineLayer.line
        let currentLine = current.lineLayer.line
        let startIndex = previousLine?.index ?? 0
        let currentIndex = currentLine?.index ?? 0
        let visible = controller.visibleLineViews()
        var updates: [MusicNPSyncedLyricsLineUpdate] = []
        if startIndex != lineViews.count {
            var count = 0
            var index = startIndex
            var previousFrame: CGRect?
            while index != lineViews.count {
                let lineView = lineViews[index]
                let frame = targetFrame(for: lineView, selected: nil, previousFrame: previousFrame)
                if visible.contains(lineView) && currentIndex < startIndex {
                    let delay = specs.lineDelay * Double(count)
                    updates.append(MusicNPSyncedLyricsLineUpdate(lineView: lineView, frame: frame, delay: delay))
                    count += 1
                } else {
                    lineView.frame = frame
                    delegate?.visualExperienceManager(self, didUpdateLayoutOf: lineView)
                }
                previousFrame = frame
                index += 1
            }
        }
        if currentIndex < startIndex {
            let spring = MusicNPSyncedLyricsSpring(mass: specs.lineChangeSpringTimingParametersValues.mass, stiffness: specs.lineChangeSpringTimingParametersValues.stiffness, damping: specs.lineChangeSpringTimingParametersValues.damping, initialVelocity: 0, isEnabled: true)
            let descriptors = updates.map { update in
                let lineView = update.lineView
                let frame = update.frame
                return MusicNPSyncedLyricsAnimationDescriptor(curve: .spring(spring), views: [lineView], delay: update.delay, animations: [{ [weak self] in
                    lineView.frame = frame
                    if let self {
                        self.delegate?.visualExperienceManager(self, didUpdateLayoutOf: lineView)
                    }
                }], completionBlocks: update.completions)
            }
            controller.performLineUpdates(descriptors, tracksAnimators: false)
        } else {
            scrollView.contentOffset = CGPoint(x: scrollView.contentOffset.x, y: scrollView.contentOffset.y - (specs.instrumentalBreakViewHeight + specs.lineSpacing))
        }
        return updates
    }
}

struct MusicNPSyncedLyricsAnimationDescriptor {
    var curve: MusicNPLayerPropertyAnimator.AnimationCurve
    var views: [MusicNPSyncedLyricsLineView]
    var delay: Double
    var animations: [() -> Void]
    var completionBlocks: [() -> Void]
}

struct MusicNPSyncedLyricsLineUpdate {
    var lineView: MusicNPSyncedLyricsLineView
    var frame: CGRect
    var delay: Double
    var completions: [() -> Void] = []
}

extension MusicNPSyncedLyricsVisualExperienceManager {
    // 0x100ed34a8
    func removeBlurFromLineViews() {
        for lineView in blurredLineViews {
            let layer = lineView.lineLayer
            if layer.blurRadius != 0 {
                layer.shouldRasterize = false
                let animator = MusicNPLayerPropertyAnimator(delay: 0, layers: [], animationCurve: .timingFunction(c1x: 0.33, c1y: 0, c2x: 0.2, c2y: 0.1, duration: 0.12))
                animator.addAnimations(to: layer, keyPath: MusicNPSyncedLyricsLineLayer.blurKeyPath) {
                    layer.setValue(NSNumber(value: 0.0), forKeyPath: MusicNPSyncedLyricsLineLayer.blurKeyPath)
                }
                animator.addCompletion {
                    layer.shouldRasterize = true
                }
                animator.startAnimation(afterDelay: nil)
                layer.blurRadius = 0
            }
            blurredLineViews.remove(lineView)
        }
        for lineView in lineViews {
            lineView.lineLayer.isScrolling = true
            (lineView.lineLayer.contentLayer as? MusicNPSBSTextContentLayer)?.isScrolling = lineView.lineLayer.isScrolling
        }
    }

    // 0x100ed6cb0
    func beginUserScrolling() {
        if specs.isStatic {
            return
        }
        removeBlurFromLineViews()
        controller?.cancelLineUpdateAnimations()
        allowAnimateToNextLineAfterScroll = false
        allowAnimateToNextLineAfterScrollTimer?.invalidate()
        allowAnimateToNextLineAfterScrollTimer = nil
        for lineView in hiddenLineViews {
            lineView.alpha = 1
            hiddenLineViews.remove(lineView)
        }
    }

    // 0x100ed6f44
    func allowAnimateToNextLineAfterScrollTimerFired() {
        allowAnimateToNextLineAfterScroll = true
        guard specs.autoSnapAfterScroll else {
            return
        }
        guard let first = selectedLineViews.first, let timingProvider, !timingProvider.isPaused, let controller else {
            return
        }
        guard !controller.scrollView.isDragging, let manager, let line = first.lineLayer.line else {
            return
        }
        var elapsed: Double = 0
        if let provider = manager.elapsedTimeProvider {
            elapsed = provider() - (manager.isPlayingSpatial ? (lyrics?.spatialOffset ?? 0) : 0)
        }
        scroll(to: line, at: elapsed, animated: true)
        if mode == .scroll {
            mode = .regular
            controller.delegate?.syncedLyricsViewControllerDidScrollUp(controller)
        }
    }
}
