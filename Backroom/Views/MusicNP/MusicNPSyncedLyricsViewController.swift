import UIKit

protocol MusicNPSyncedLyricsLine: AnyObject {
    var startTime: Double { get }
    var endTime: Double { get }
    var index: Int { get }
}

protocol MusicNPSyncedLyricsTextLine: MusicNPSyncedLyricsLine {
    var text: String { get }
    var isFirstLineOfParagraph: Bool { get }
}

protocol MusicNPSyncedLyricsSongwritersLine: MusicNPSyncedLyricsLine {}

protocol MusicNPSyncedLyricsInstrumentalLine: MusicNPSyncedLyricsLine {}

enum MusicNPLyricsVocalistsType: UInt8 {
    case single = 0
    case duet = 1
    case group = 2
}

protocol MusicNPSyncedLyricsSource: AnyObject {
    var lines: [any MusicNPSyncedLyricsLine] { get }
    var originalLines: [any MusicNPSyncedLyricsTextLine] { get }
    var vocalistsType: MusicNPLyricsVocalistsType { get }
    var spatialOffset: Double { get }
    func line(before time: Double, useOriginalLines: Bool) -> (any MusicNPSyncedLyricsLine)?
    func line(after line: any MusicNPSyncedLyricsLine) -> (any MusicNPSyncedLyricsLine)?
}

typealias MusicNPLyrics = MusicNPSyncedLyricsSource

protocol MusicNPSyncedLyricsTimingProvider: AnyObject {
    var elapsedTime: Double { get }
    var isPaused: Bool { get }
}

enum MusicNPSyncedLyricsMode: UInt8 {
    case regular = 0
    case scroll = 1
    case tracking = 2
}

@MainActor
protocol MusicNPSyncedLyricsViewControllerDelegate: AnyObject {
    func syncedLyricsViewControllerWillBeginUserScrolling(_ controller: MusicNPSyncedLyricsViewController)
    func syncedLyricsViewControllerDidScrollDown(_ controller: MusicNPSyncedLyricsViewController)
    func syncedLyricsViewControllerDidScrollUp(_ controller: MusicNPSyncedLyricsViewController)
}

@MainActor
protocol MusicNPSyncedLyricsManagerDelegate: AnyObject {
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didProgressTo elapsedTime: Double)
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didEnterInstrumentalLine line: any MusicNPSyncedLyricsInstrumentalLine, at elapsedTime: Double)
    func syncedLyricsManager(_ manager: MusicNPSyncedLyricsManager, didBegin line: any MusicNPSyncedLyricsLine, at elapsedTime: Double, delay: Double, immediate: Bool)
    func syncedLyricsManagerDidRemoveFirstSelectedLine(_ manager: MusicNPSyncedLyricsManager)
    func syncedLyricsManagerDidFinishSelectedLine(_ manager: MusicNPSyncedLyricsManager)
    func syncedLyricsManagerDidClearSelectedLines(_ manager: MusicNPSyncedLyricsManager)
}

@MainActor
protocol MusicNPSyncedLyricsVisualExperienceManagerDelegate: AnyObject {
    func visualExperienceManager(_ manager: MusicNPSyncedLyricsVisualExperienceManager, didUpdateLayoutOf lineView: MusicNPSyncedLyricsLineView)
}

struct MusicNPSyncedLyricsManagerConfiguration {
    var transitionDuration: (Double) -> Double
    var lookahead: Double
    var endTolerance: Double
}

@MainActor
final class MusicNPSyncedLyricsManager {
    var lyrics: (any MusicNPSyncedLyricsSource)?
    var configuration: MusicNPSyncedLyricsManagerConfiguration
    weak var delegate: MusicNPSyncedLyricsManagerDelegate?
    var selectedLines: [any MusicNPSyncedLyricsLine] = []
    var isPlayingSpatial: Bool = false
    var elapsedTimeProvider: (() -> Double)?
    var nextLine: (any MusicNPSyncedLyricsLine)?

    init(lyrics: (any MusicNPSyncedLyricsSource)?, configuration: MusicNPSyncedLyricsManagerConfiguration) {
        self.lyrics = lyrics
        self.configuration = configuration
    }

    // 0x100ecc1f4
    func setElapsedTimeProvider(_ provider: (() -> Double)?, needsUpdate: Bool) {
        elapsedTimeProvider = provider
        if !needsUpdate {
            return
        }
        guard let provider = elapsedTimeProvider else {
            update()
            return
        }
        let now = provider()
        let spatial = isPlayingSpatial ? (lyrics?.spatialOffset ?? 0) : 0
        let elapsed = now - spatial
        var candidate = lyrics?.line(before: elapsed + 0.1, useOriginalLines: false)
        if candidate == nil {
            candidate = lyrics?.lines.first
        }
        guard let line = candidate else {
            update()
            return
        }
        if line.startTime < elapsed || abs(elapsed - line.startTime) <= 0.1 {
            nextLine = lyrics?.line(after: line)
            selectedLines = [line]
            delegate?.syncedLyricsManager(self, didProgressTo: elapsed)
        } else {
            nextLine = line
            selectedLines = []
            delegate?.syncedLyricsManagerDidClearSelectedLines(self)
            delegate?.syncedLyricsManager(self, didProgressTo: elapsed)
        }
    }

    // 0x100ecc5e4
    func update() {
        guard let next = nextLine else {
            return
        }
        guard let provider = elapsedTimeProvider else {
            return
        }
        let spatial = isPlayingSpatial ? (lyrics?.spatialOffset ?? 0) : 0
        let elapsed = provider() - spatial
        var gap: Double
        if let last = selectedLines.last {
            gap = configuration.transitionDuration(next.startTime - last.endTime)
        } else {
            gap = configuration.transitionDuration(0)
        }
        if let last = selectedLines.last as? any MusicNPSyncedLyricsInstrumentalLine {
            delegate?.syncedLyricsManager(self, didEnterInstrumentalLine: last, at: elapsed)
        }
        let sorted = selectedLines.sorted { $0.endTime < $1.endTime }
        let allEnded = linesHaveEnded(at: elapsed + configuration.lookahead, gap: gap, next: next, sorted: sorted)
        if allEnded {
            for _ in selectedLines {
                delegate?.syncedLyricsManagerDidFinishSelectedLine(self)
            }
        } else if selectedLines.count > 1 {
            let first = selectedLines[0]
            if first.endTime < elapsed + gap {
                selectedLines.removeFirst()
                delegate?.syncedLyricsManagerDidRemoveFirstSelectedLine(self)
            }
        }
        if elapsed + gap < next.startTime {
            return
        }
        guard let last = sorted.last else {
            beginLine(next, at: elapsed, delay: 0, immediate: true)
            return
        }
        let nextStart = next.startTime
        let lastEnd = last.endTime
        let tolerance = configuration.endTolerance
        if !(next is any MusicNPSyncedLyricsInstrumentalLine) && !(last is any MusicNPSyncedLyricsInstrumentalLine) {
            if next.index > last.index && elapsed > nextStart {
                selectNext(next)
                return
            }
        }
        if elapsed <= lastEnd - tolerance {
            if last is any MusicNPSyncedLyricsInstrumentalLine, lastEnd - tolerance < elapsed {
                beginLine(next, at: elapsed, delay: nextStart - gap, immediate: false)
            }
        } else {
            beginLine(next, at: elapsed, delay: nextStart - gap, immediate: false)
        }
    }

    func linesHaveEnded(at time: Double, gap: Double, next: any MusicNPSyncedLyricsLine, sorted: [any MusicNPSyncedLyricsLine]) -> Bool {
        guard let last = sorted.last else {
            return false
        }
        return time > last.endTime + gap && next.startTime <= time
    }

    func beginLine(_ line: any MusicNPSyncedLyricsLine, at elapsed: Double, delay: Double, immediate: Bool) {
        selectedLines.append(line)
        nextLine = lyrics?.line(after: line)
        delegate?.syncedLyricsManager(self, didBegin: line, at: elapsed, delay: delay, immediate: immediate)
    }

    func selectNext(_ line: any MusicNPSyncedLyricsLine) {
        selectedLines.append(line)
        nextLine = lyrics?.line(after: line)
    }
}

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

@MainActor
final class MusicNPSyncedLyricsTimestampLabel: UIView {
    var containerView: UIView = UIView()
    var label: UILabel = UILabel()
    var secondsFormatter: DateComponentsFormatter = DateComponentsFormatter()
    var minutesFormatter: DateComponentsFormatter = DateComponentsFormatter()
    var line: (any MusicNPSyncedLyricsLine)?
    var isInFocusedState: Bool = true

    static let focusedShadowOpacity: Float = 0.25

    override init(frame: CGRect) {
        super.init(frame: frame)
        secondsFormatter.zeroFormattingBehavior = .pad
        secondsFormatter.allowedUnits = [.minute, .second]
        label.font = UIFont.preferredFont(forTextStyle: .caption2)
        addSubview(containerView)
        containerView.addSubview(label)
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 2.0, height: 8.0)
        updateBackground()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // 0x100ee384c
    func updateBackground() {
        if isInFocusedState {
            containerView.backgroundColor = UIColor.white
        } else {
            containerView.backgroundColor = UIColor.systemFill
        }
        layer.shadowOpacity = isInFocusedState ? Self.focusedShadowOpacity : 0
    }

    // 0x100ee2b3c
    func updateText() {
        guard let line = line else {
            label.text = nil
            return
        }
        let time = line.startTime
        if time >= 60.0 {
            label.text = minutesFormatter.string(from: time)
        } else {
            var components = DateComponents()
            components.second = Int(time)
            label.text = secondsFormatter.string(from: components)
        }
    }
}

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
    var timingProvider: (any MusicNPSyncedLyricsTimingProvider)?
    var bottomViewMetadata: Any?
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
        created.controller = self
        _manager = created
        return created
    }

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
                visual.delegate?.visualExperienceManager(visual, didUpdateLayoutOf: lineView)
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
                delegate?.syncedLyricsViewControllerWillBeginUserScrolling(self)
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
                    delegate?.syncedLyricsViewControllerDidScrollDown(self)
                }
            } else if velocity.y < 0 {
                if visual.mode == .scroll {
                    visual.mode = .regular
                    delegate?.syncedLyricsViewControllerDidScrollUp(self)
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
        (lineLayer.contentLayer as? MusicNPSBSTextContentLayer)?.cancelAnimations()
    }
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
