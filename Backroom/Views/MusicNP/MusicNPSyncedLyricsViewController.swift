import UIKit

@MainActor
final class MusicNPSyncedLyricsViewController: UIViewController, UIScrollViewDelegate, UIGestureRecognizerDelegate {
    var isPlayingSpatial: Bool = false
    var isFullScreen: Bool = false
    var bottomTapAreaHeight: CGFloat = 0
    var containerHeight: CGFloat = 0
    var ignoreTaps: Bool = false
    var _specs: MusicNPLyricsSpecs = MusicNPLyricsSpecs.defaultSpecs()
    weak var delegate: MusicNPSyncedLyricsViewControllerDelegate?
    var lyrics: (any MusicNPSyncedLyricsSource)?
    var timingProvider: (any MusicNPSyncedLyricsTimingProvider)? {
        didSet { timingProviderDidChange(from: oldValue) }
    }
    var seekHandler: ((Double) -> Void)?
    var bottomViewMetadata: BottomViewMetadata?
    var shareHandler: ((Any) -> Void)?
    var containerView: UIView = UIView()
    var scrollView: UIScrollView = UIScrollView()
    var menuRecognizer: UIGestureRecognizer?
    var currentTranslation: Any?
    var currentTransliteration: Any?
    var _manager: MusicNPSyncedLyricsVisualExperienceManager?
    var displayLink: UIUpdateLink?
    var tapFeedbackGenerator: UISelectionFeedbackGenerator = UISelectionFeedbackGenerator()
    var automaticallyCreatedDisclaimerLabel: UILabel?
    var timestampLabel: MusicNPSyncedLyricsTimestampLabel?
    var currentAnimators: [UIViewPropertyAnimator] = []
    var lineUpdateAnimationData: (animator: UIViewPropertyAnimator, updates: [MusicNPSyncedLyricsLineUpdate])?
    var previousBounds: CGRect = .zero
    var isBackgrounded: Bool = false
    var lastSeenLayoutMargins: UIEdgeInsets = .zero
    var isSettingLyrics: Bool = false

    // 0x100ee6c10
    var manager: MusicNPSyncedLyricsVisualExperienceManager {
        if let existing = _manager {
            return existing
        }
        let created = MusicNPSyncedLyricsVisualExperienceManager(specs: MusicNPLyricsSpecs.defaultSpecs())
        created.delegate = self
        _manager = created
        return created
    }

    // 0x100ee5354
    var mode: MusicNPSyncedLyricsMode { manager.mode }

    var specs: MusicNPLyricsSpecs {
        get { _specs }
        set { applySpecs(newValue) }
    }

    // 0x100ee6c98
    override func viewDidLoad() {
        super.viewDidLoad()
        view.clipsToBounds = true
        view.insetsLayoutMarginsFromSafeArea = false
        containerView.frame = view.bounds
        containerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(containerView)
        scrollView.frame = view.bounds
        scrollView.clipsToBounds = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scrollView.delegate = self
        scrollView.decelerationRate = .normal
        scrollView.showsVerticalScrollIndicator = _specs.showsVerticalScrollIndicator
        scrollView.alwaysBounceVertical = true
        containerView.addSubview(scrollView)
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (self: Self, _) in
            self.applySpecs(self.specs)
        }
        registerForTraitChanges(UITraitCollection.systemTraitsAffectingColorAppearance) { (self: Self, _) in
            self.applySpecs(self.specs)
        }
        NotificationCenter.default.addObserver(forName: UIScene.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.isBackgrounded = true }
        }
        NotificationCenter.default.addObserver(forName: UIScene.willEnterForegroundNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.isBackgrounded = false }
        }
        let recognizer = UITapGestureRecognizer()
        if traitCollection.userInterfaceIdiom == .tv {
            recognizer.allowedPressTypes = [NSNumber(value: 5)]
            recognizer.delegate = self
            recognizer.addTarget(self, action: Selector(("menuHandler:")))
            scrollView.addGestureRecognizer(recognizer)
            menuRecognizer = recognizer
        } else {
            recognizer.delegate = self
            recognizer.addTarget(self, action: Selector(("tapHandler:")))
            view.addGestureRecognizer(recognizer)
        }
        applySpecs(MusicNPLyricsSpecs.defaultSpecs())
    }

    // 0x100ee9ee8
    func applySpecs(_ newValue: MusicNPLyricsSpecs) {
        let previous = _specs
        _specs = newValue.resolved(with: traitCollection)
        let visual = manager
        visual.specs = _specs
        scrollView.showsVerticalScrollIndicator = _specs.showsVerticalScrollIndicator
        guard isViewLoaded else {
            return
        }
        let layoutChanged = _specs.affectsLayout(comparedTo: previous)
        if layoutChanged {
            updateContentInsets()
        }
        for lineView in visual.lineViews {
            lineView.lineLayer.specs = _specs
            lineView.lineLayer.rasterizationScale = _specs.metric08
            (lineView.lineLayer.contentLayer as? MusicNPSBSTextContentLayer)?.specs = _specs
            if layoutChanged {
                lineView.frame = visual.targetFrame(for: lineView, selected: nil, previousFrame: nil)
                visual.delegate?.didUpdateLayout(of: lineView)
            }
        }
        if _specs.lineBlurEnabled != previous.lineBlurEnabled {
            if !_specs.lineBlurEnabled {
                visual.removeBlurFromLineViews()
            } else {
                visual.updateBlur(for: nil)
            }
        }
    }

    // 0x100eeb1c0
    func updateContentInsets() {
        let visual = manager
        if _specs.isStatic {
            scrollView.contentInset = UIEdgeInsets(top: _specs.staticTopContentInset, left: 0, bottom: 0, right: 0)
            return
        }
        var top = _specs.anchorValue
        let mode = _specs.anchorMode >> 6
        if mode != 0 {
            if mode == 1 {
                let height = containerHeight > 0 ? containerHeight : view.frame.height
                top = (height / 100.0) * _specs.anchorValue - _specs.titleFont.ascender
            } else if let first = visual.lineViews.first {
                top = abs(first.lineLayer.untransformedFrame.minY)
            } else {
                top = _specs.titleFont.lineHeight
            }
        }
        scrollView.contentInset = UIEdgeInsets(top: top, left: 0, bottom: 0, right: 0)
        if let first = visual.lineViews.first, scrollView.contentOffset.y <= -top {
            _ = first
            scrollView.contentOffset = CGPoint(x: scrollView.contentOffset.x, y: -top)
        }
    }

    // 0x100ef3900
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        if _specs.isStatic {
            return
        }
        let visual = manager
        if visual.mode != .scroll {
            if traitCollection.userInterfaceIdiom == .tv {
                visual.mode = .scroll
                delegate?.syncedLyricsViewControllerDidEnterScrollMode(self)
            }
        }
        visual.beginUserScrolling()
        if let current = timestampLabel?.line, visual.lineViews.indices.contains(current.index) {
            visual.lineViews[current.index].lineLayer.setFocused(false, animated: true)
        }
        UIView.animate(withDuration: 0.2) {
            self.timestampLabel?.alpha = 0
        }
    }

    // 0x100ef3c20
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        let visual = manager
        if !visual.specs.isStatic {
            nonisolated(unsafe) weak let weakVisual = visual
            visual.allowAnimateToNextLineAfterScrollTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
                MainActor.assumeIsolated { weakVisual?.allowAnimateToNextLineAfterScrollTimerFired() }
            }
        }
    }

    // 0x100ef3d58
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        if _specs.isStatic {
            return
        }
        let visual = manager
        if traitCollection.userInterfaceIdiom != .tv {
            if velocity.y > 0 {
                if visual.mode != .scroll {
                    visual.mode = .scroll
                    delegate?.syncedLyricsViewControllerDidEnterScrollMode(self)
                }
            } else if velocity.y < 0 {
                if visual.mode == .scroll {
                    visual.mode = .regular
                    delegate?.syncedLyricsViewControllerDidLeaveScrollMode(self)
                }
                delegate?.syncedLyricsViewControllerDidScrollUp(self)
            }
        }
        if !_specs.snapScrollToLines {
            return
        }
        if _specs.anchorMode >> 6 >= 2 || (_specs.anchorMode & 0x3f) == 1 {
            return
        }
        let inset = _specs.anchorValue
        let target = scrollView.frame
        let visible = visual.lineViews.filter { $0.frame.intersects(target) }
        if visible.isEmpty {
            return
        }
        var best: MusicNPSyncedLyricsLineView?
        var bestDistance = Double.infinity
        var snappedY = targetContentOffset.pointee.y
        for lineView in visible {
            if lineView.lineLayer.line is any MusicNPSyncedLyricsSongwritersLine {
                continue
            }
            let mid = lineView.frame.origin.y + lineView.frame.height * 0.5
            let distance = abs(mid - (inset + targetContentOffset.pointee.y))
            if distance < bestDistance {
                bestDistance = distance
                best = lineView
                snappedY = lineView.lineLayer.untransformedFrame.midY - inset
            }
        }
        guard let nearest = best else {
            return
        }
        var previousView: MusicNPSyncedLyricsLineView?
        if let current = timestampLabel?.line, visual.lineViews.indices.contains(current.index) {
            previousView = visual.lineViews[current.index]
        }
        let label = MusicNPSyncedLyricsTimestampLabel()
        let old = timestampLabel
        timestampLabel = label
        old?.removeFromSuperview()
        label.line = nearest.lineLayer.line
        label.updateText()
        label.alpha = 0
        repositionTimestampLabel()
        view.addSubview(label)
        previousView?.lineLayer.setFocused(false, animated: true)
        nearest.lineLayer.setFocused(true, animated: true)
        UIView.animate(withDuration: 0.2) {
            label.alpha = 1
        }
        targetContentOffset.pointee = CGPoint(x: 0, y: snappedY)
    }

    // 0x100eeca10
    func repositionTimestampLabel() {
        guard let label = timestampLabel, let line = label.line else {
            return
        }
        let visual = manager
        guard visual.lineViews.indices.contains(line.index) else {
            return
        }
        let lineView = visual.lineViews[line.index]
        let size = label.sizeThatFits(CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
        let frame = lineView.lineLayer.untransformedFrame
        var x = frame.minX
        if lineView.lineLayer.alignment == .right {
            x = frame.maxX - size.width
        }
        let converted = view.convert(CGPoint(x: x, y: frame.minY), from: scrollView)
        label.frame = CGRect(origin: converted, size: size)
    }
}

extension MusicNPSyncedLyricsViewController: MusicNPSyncedLyricsVisualExperienceManagerDelegate {
    struct BottomViewMetadata {
        var view: UIView
        var insets: UIEdgeInsets
    }

    // 0x100eef2dc
    func didUpdateLayout(of lineView: MusicNPSyncedLyricsLineView) {
        let index = lineView.lineLayer.line?.index
        if let labelIndex = timestampLabel?.line?.index, labelIndex == index {
            repositionTimestampLabel()
        }
        if index == (lyrics.map { $0.lines.count - 1 } ?? -1) {
            layoutDisclaimer(after: lineView, previousFrame: nil)
        }
    }

    // 0x100eec33c
    func layoutDisclaimer(after lineView: MusicNPSyncedLyricsLineView?, previousFrame: CGRect?) {
        guard let last = lineView ?? manager.lineViews.last else {
            return
        }
        let width = scrollView.frame.width - (view.layoutMargins.left + view.layoutMargins.right)
        var frame = last.musicNP_anchoredFrame
        if let text = automaticallyCreatedDisclaimerText() {
            let label: UILabel
            if let existing = automaticallyCreatedDisclaimerLabel {
                label = existing
            } else {
                label = UILabel()
                label.numberOfLines = 0
                automaticallyCreatedDisclaimerLabel = label
            }
            label.attributedText = text
            let size = label.sizeThatFits(CGSize(width: width, height: .infinity))
            let target = MusicNPTrackTitleStackView.musicNP_applyingLayoutDirection(CGRect(x: view.layoutMargins.left, y: frame.maxY + _specs.lineSpacing, width: size.width, height: size.height), in: scrollView)
            if ((UIView.self as AnyObject).value(forKey: "_isInAnimationBlockWithAnimationsEnabled") as? Bool) == true, let previousFrame {
                // 0x100ef4c44
                UIView.performWithoutAnimation {
                    label.frame = CGRect(x: target.minX, y: previousFrame.maxY + self._specs.lineSpacing, width: target.width, height: target.height)
                    label.alpha = 0
                }
            }
            label.alpha = 1
            label.frame = target
            scrollView.addSubview(label)
            frame = label.frame
        } else {
            automaticallyCreatedDisclaimerLabel?.removeFromSuperview()
            automaticallyCreatedDisclaimerLabel = nil
        }
        if let metadata = bottomViewMetadata {
            let size = metadata.view.sizeThatFits(CGSize(width: width, height: .infinity))
            metadata.view.frame = CGRect(x: (scrollView.frame.width - size.width) * 0.5, y: metadata.insets.top + frame.maxY, width: size.width, height: size.height)
            scrollView.addSubview(metadata.view)
            let placed = metadata.view.frame
            frame = CGRect(x: placed.minX, y: placed.minY, width: placed.width, height: metadata.insets.bottom + placed.height)
        }
        scrollView.contentSize = CGSize(width: scrollView.frame.width, height: frame.maxY)
        var bottom: CGFloat
        if _specs.isStatic {
            bottom = _specs.staticBottomContentInset
        } else {
            bottom = scrollView.frame.height - (scrollView.contentInset.top + last.musicNP_anchoredFrame.height)
            if !(bottom > 0) {
                bottom = scrollView.contentInset.top
            }
        }
        var insets = scrollView.contentInset
        insets.bottom = bottom
        scrollView.contentInset = insets
    }

    // 0x100eeb814
    func automaticallyCreatedDisclaimerText() -> NSAttributedString? {
        MusicNPSyncedLyricsDisclaimer.automaticallyCreatedDisclaimerText(
            currentTranslation: currentTranslation as? any MusicNPLyricsAutomaticallyCreatedContent,
            currentTransliteration: currentTransliteration as? any MusicNPLyricsAutomaticallyCreatedContent,
            lyricsCurrentTranslation: (lyrics as? MusicNPBackroomSyncedLyrics)?.currentTranslation,
            lyricsCurrentTransliteration: (lyrics as? MusicNPBackroomSyncedLyrics)?.currentTransliteration,
            specs: _specs
        )
    }
}

extension MusicNPSyncedLyricsViewController {
    // 0x100eef544
    func performLineUpdates(_ descriptors: [MusicNPSyncedLyricsAnimationDescriptor], tracksAnimators: Bool) {
        for descriptor in descriptors {
            let animator: UIViewPropertyAnimator
            switch descriptor.curve {
            case .spring(let parameters):
                let timing = UISpringTimingParameters(mass: parameters.mass, stiffness: parameters.stiffness, damping: parameters.damping, initialVelocity: .zero)
                if let duration = parameters.duration {
                    timing.setValue(false, forKey: "implicitDuration")
                    animator = UIViewPropertyAnimator(duration: duration, timingParameters: timing)
                } else {
                    animator = UIViewPropertyAnimator(duration: 0, timingParameters: timing)
                }
            case .easeInOut(let duration):
                animator = UIViewPropertyAnimator(duration: duration, curve: .easeInOut, animations: nil)
            case .easeIn(let duration):
                animator = UIViewPropertyAnimator(duration: duration, curve: .easeIn, animations: nil)
            case .easeOut(let duration):
                animator = UIViewPropertyAnimator(duration: duration, curve: .easeOut, animations: nil)
            case .linear(let duration):
                animator = UIViewPropertyAnimator(duration: duration, curve: .linear, animations: nil)
            case .timingFunction(let c1x, let c1y, let c2x, let c2y, let duration):
                let timing = UICubicTimingParameters(controlPoint1: CGPoint(x: c1x, y: c1y), controlPoint2: CGPoint(x: c2x, y: c2y))
                animator = UIViewPropertyAnimator(duration: duration, timingParameters: timing)
            }
            let animations = descriptor.animations
            animator.addAnimations {
                for animation in animations {
                    animation()
                }
            }
            let completionBlocks = descriptor.completionBlocks
            animator.addCompletion { _ in
                for completion in completionBlocks {
                    completion()
                }
                if let index = self.currentAnimators.firstIndex(of: animator) {
                    self.currentAnimators.remove(at: index)
                }
            }
            animator.startAnimation(afterDelay: descriptor.delay)
            if tracksAnimators && !currentAnimators.contains(animator) {
                currentAnimators.append(animator)
            }
        }
    }

    // 0x100ee7db0
    func cancelLineUpdateAnimations() {
        let animators = currentAnimators
        let visual = manager
        if let data = lineUpdateAnimationData {
            if let index = currentAnimators.firstIndex(of: data.animator) {
                currentAnimators.remove(at: index)
            }
            for update in data.updates {
                update.lineView.cancelLayoutAnimations()
            }
        } else {
            for lineView in visibleLineViews() {
                lineView.cancelLayoutAnimations()
            }
        }
        for animator in animators where animator.state == .active {
            animator.stopAnimation(false)
            animator.finishAnimation(at: .end)
        }
    }
}

extension MusicNPSyncedLyricsViewController {
    // 0x100eee3fc
    func visibleLineViews() -> [MusicNPSyncedLyricsLineView] {
        let offset = scrollView.contentOffset
        let width = view.frame.width
        let height = containerHeight > 0 ? containerHeight : view.frame.height
        let visibleRect = CGRect(x: offset.x, y: offset.y, width: width, height: height)
        return manager.lineViews.filter { $0.frame.intersects(visibleRect) }
    }

    // 0x100ee82bc
    func contentOffset(forLineFrame frame: CGRect) -> CGPoint {
        let tag = _specs.anchorMode
        guard tag >> 6 >= 2 else {
            return CGPoint(x: 0, y: frame.minY - scrollView.contentInset.top)
        }
        let hasRect = (tag & 0x3f) != 1
        let rect = hasRect ? CGRect(x: _specs.anchorValue, y: _specs.metric20, width: _specs.metric28, height: _specs.metric30) : scrollView.frame
        let centering = (rect.height - frame.height) * 0.5
        let rectTop = hasRect ? rect.minY : 0
        let y = frame.minY - centering - rectTop
        return CGPoint(x: 0, y: frame.minY < y ? frame.minY : y)
    }
}

extension UIView {
    // 0x100e30c54
    var musicNP_anchoredFrame: CGRect {
        let anchor = layer.anchorPoint
        return CGRect(
            x: center.x - bounds.width * anchor.x,
            y: center.y - bounds.height * anchor.y,
            width: bounds.width,
            height: bounds.height
        )
    }
}

extension MusicNPSyncedLyricsLineView {
    // 0x100ee2670
    func cancelLayoutAnimations() {
        if let animator = layoutAnimator {
            for layer in animator.layers {
                for key in animator.layerAnimationMap[layer] ?? [] where layer.animation(forKey: key) is CABasicAnimation {
                    layer.removeAnimation(forKey: key)
                }
            }
            for completion in animator.completionHandlers {
                completion()
            }
            animator.reset()
        }
        lineLayer.contentLayer?.cancelAnimations()
    }
}
