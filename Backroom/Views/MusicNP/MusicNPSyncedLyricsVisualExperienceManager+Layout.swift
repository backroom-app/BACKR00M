import UIKit

extension MusicNPSyncedLyricsVisualExperienceManager {
    // 0x100ed7808 // guess
    func targetFrame(for lineView: MusicNPSyncedLyricsLineView, selected: Bool?, previousFrame: CGRect?) -> CGRect {
        guard let controller else {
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
        var height = (lineView.lineLayer.contentLayer as? MusicNPSBSTextContentLayer)?.fittedSize(width: fittingWidth).height ?? 0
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
        guard let controller else {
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
                if let controller = self.controller {
                    controller.scrollView.contentOffset = jump
                }
                for view in views {
                    view.frame = self.targetFrame(for: view, selected: nil, previousFrame: nil)
                    self.delegate?.visualExperienceManager(self, didUpdateLayoutOf: view)
                }
            }]
            if animated {
                select(lineData, curve: .linear(duration: 0.25), animated: true, scrolls: true)
            }
            controller.performLineUpdates([MusicNPSyncedLyricsAnimationDescriptor(curve: .linear(duration: 0.25), views: views, delay: 0, animations: actions, completionBlocks: [])], tracksAnimators: false)
            return
        }
        let scrollView = controller.scrollView
        var height = controller.containerHeight > 0 ? controller.containerHeight : controller.view.frame.height
        var visibleRect = CGRect(x: scrollView.contentOffset.x, y: scrollView.contentOffset.y, width: controller.view.frame.width, height: height)
        if visibleRect.intersects(target.frame), !(lineData is any MusicNPSyncedLyricsSongwritersLine), animated {
            controller.cancelLineUpdateAnimations()
            animate(to: line, at: elapsedTime, curve: nil, animated: true)
            return
        }
        if !selected && animated {
            select(lineData, curve: nil, animated: true, scrolls: false)
        }
        let frame = targetFrame(for: target, selected: nil, previousFrame: nil)
        if frame.height != target.frame.height {
            for index in lineData.index..<lineViews.count {
                let view = lineViews[index]
                view.frame = targetFrame(for: view, selected: nil, previousFrame: nil)
                delegate?.visualExperienceManager(self, didUpdateLayoutOf: view)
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
    func select(_ line: any MusicNPSyncedLyricsLine, curve: MusicNPLayerPropertyAnimator.AnimationCurve?, animated: Bool, scrolls: Bool) {
        guard lineViews.indices.contains(line.index) else {
            return
        }
        let lineView = lineViews[line.index]
        if !selectedLineViews.contains(lineView) {
            selectedLineViews.append(lineView)
        }
        lineView.lineLayer.setSelected(true)
    }

    // 0x100eddc74 // guess
    func animate(to line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, curve: MusicNPLayerPropertyAnimator.AnimationCurve?, animated: Bool) {
        guard let controller, lineViews.indices.contains(line.index) else {
            return
        }
        let offset = controller.contentOffset(forLineFrame: lineViews[line.index].musicNP_anchoredFrame)
        controller.scrollView.setContentOffset(offset, animated: animated)
    }

    // 0x100ed96a4 // guess
    func lineViews(around line: any MusicNPSyncedLyricsLine, in rect: CGRect) -> [MusicNPSyncedLyricsLineView] {
        lineViews.filter { $0.frame.intersects(rect) }
    }
}
