import UIKit

final class MusicNPBackroomSyncedLine: MusicNPSyncedLyricsLine {
    let startTime: Double
    let endTime: Double
    let index: Int
    let text: String
    let words: [LyricWord]

    init(startTime: Double, endTime: Double, index: Int, text: String, words: [LyricWord]) {
        self.startTime = startTime
        self.endTime = endTime
        self.index = index
        self.text = text
        self.words = words
    }
}

final class MusicNPBackroomInstrumentalLine: MusicNPSyncedLyricsInstrumentalLine {
    let startTime: Double
    let endTime: Double
    let index: Int

    init(startTime: Double, endTime: Double, index: Int) {
        self.startTime = startTime
        self.endTime = endTime
        self.index = index
    }
}

final class MusicNPBackroomSyncedLyrics: MusicNPSyncedLyricsSource {
    static let instrumentalGap: Double = 8 // guess
    static let lastLineLength: Double = 5 // guess

    let lines: [any MusicNPSyncedLyricsLine]
    let spatialOffset: Double = 0
    let backroomLyrics: Lyrics

    init(_ lyrics: Lyrics) {
        backroomLyrics = lyrics
        var timed: [(time: Double, line: LyricLine)] = []
        var previous: Double = 0
        for line in lyrics.lines {
            let time = line.time ?? previous
            previous = time
            timed.append((time, line))
        }
        var built: [any MusicNPSyncedLyricsLine] = []
        if let first = timed.first, first.time >= Self.instrumentalGap {
            built.append(MusicNPBackroomInstrumentalLine(startTime: 0, endTime: first.time, index: 0))
        }
        for (position, entry) in timed.enumerated() {
            let end = position + 1 < timed.count ? timed[position + 1].time : entry.time + Self.lastLineLength
            built.append(MusicNPBackroomSyncedLine(startTime: entry.time, endTime: end, index: built.count, text: entry.line.text, words: entry.line.words))
        }
        lines = built
    }

    func line(before time: Double, useOriginalLines: Bool) -> (any MusicNPSyncedLyricsLine)? {
        var found: (any MusicNPSyncedLyricsLine)?
        for line in lines {
            if line.startTime > time { break }
            found = line
        }
        return found
    }

    func line(after line: any MusicNPSyncedLyricsLine) -> (any MusicNPSyncedLyricsLine)? {
        let next = line.index + 1
        return next < lines.count ? lines[next] : nil
    }
}

final class MusicNPBackroomLyricsTiming: MusicNPSyncedLyricsTimingProvider {
    nonisolated var elapsedTime: Double {
        MainActor.assumeIsolated { MusicNPSession.shared.player?.currentTime ?? 0 }
    }

    nonisolated var isPaused: Bool {
        MainActor.assumeIsolated { !(MusicNPSession.shared.player?.isPlaying ?? false) }
    }
}

@MainActor
final class MusicNPLyricsSources: NSObject, MusicNPLyricsSource {
    // 0x100281cb8
    var translationButtonSide: CGFloat { 38 }
    // 0x100281cdc
    var vocalSliderTop: CGFloat { 18 }
    // 0x100281d24
    var storeLyricsSpacing: CGFloat { 12 }
    // 0x100281d00
    var controlsBottomSpacing: CGFloat { 32 }

    var isNetworkReachable: Bool { NetworkPath.isOnline ?? true }

    func lyrics(for song: MediaItem) async -> Lyrics? {
        let first = await LyricsService.lyrics(for: song)
        return await LyricsService.syncedLyrics(for: song, first: first) ?? first
    }

    func supportsLyrics(for song: MediaItem) -> Bool {
        LyricsService.cachedHasLyrics(for: song) != false || isNetworkReachable
    }

    func hasStoreLyrics(for song: MediaItem) -> Bool {
        LyricsService.cachedHasLyrics(for: song) == true
    }
}

@MainActor
final class MusicNPLyricsPanelSources: NSObject, MusicNPLyricsPanelSource, MusicNPSyncedLyricsViewControllerDelegate {
    let timing = MusicNPBackroomLyricsTiming()

    private var nowPlayingController: MusicNPNowPlayingViewController? { MusicNPSession.shared.nowPlayingViewController }
    private var controls: MusicNPMusicNowPlayingControlsViewController? { nowPlayingController?.controlsViewController }

    var lyricsOptionNineEnabled: Bool { false }
    var featureThirteenEnabled: Bool { false }

    func playingItemSupportsShowLyrics(_ item: MediaItem) -> Bool {
        LyricsService.cachedHasLyrics(for: item) != false
    }

    func usesAlternateLyricLook() -> Bool { false }

    func updateMotionArtwork(controlsMode: UInt8) {
        guard let controls else { return }
        controls.allowsMotion = controlsMode == 3 ? !controls.shouldUseCollapsedModeInCompactExtended : (controlsMode & 0xfb) == 0
        nowPlayingController?.updateMotionBackgroundForPanel()
    }

    func setControlsMode(_ mode: UInt8, animated: Bool) {
        guard let controls else { return }
        controls.mode = mode
        controls.allowsMotion = mode == 3 ? !controls.shouldUseCollapsedModeInCompactExtended : (mode & 0xfb) == 0
        controls.view.setNeedsLayout()
        if animated {
            UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 0, options: [.beginFromCurrentState, .allowUserInteraction]) {
                controls.view.layoutIfNeeded()
            }
        } else {
            controls.view.layoutIfNeeded()
        }
    }

    func controlsArtworkTopOffsetDidChange() {
        guard let controls else { return }
        controls.updateTopViewsTransform()
        controls.view.setNeedsLayout()
    }

    func controlsRefreshQueueButton() {
        guard let controls, let nowPlayingController else { return }
        if case .queue = nowPlayingController.mode {
            controls.queueButton?.isSelected = true
        } else {
            controls.queueButton?.isSelected = false
        }
    }

    func controlsRefreshButtonRow() {
        controls?.view.setNeedsLayout()
    }

    func controlsRefreshLyricsButton() {
        guard let controls, let nowPlayingController else { return }
        controls.controlsSetupSource?.updateLyricsButton(controls: controls)
        if case .lyrics = nowPlayingController.mode {
            controls.lyricsButton?.isSelected = true
        } else {
            controls.lyricsButton?.isSelected = false
        }
    }

    func controlsLyricsDidHide() {
        guard let controls else { return }
        controls.artworkTopOffset = 0
        controls.view.setNeedsLayout()
    }

    func lyricsDidTearDown() {
        guard let controls, controls.areControlsHidden else { return }
        controls.setControlsHidden(false, animated: false)
    }

    func restoreArtworkAfterLyrics(_ artworkView: MusicNPNowPlayingContentView) {
        artworkView.isHidden = false
        artworkView.alpha = 1
        artworkView.transform = .identity
    }

    func modeDidChange() {
        controls?.view.setNeedsLayout()
        nowPlayingController?.view.setNeedsLayout()
    }

    func applyFeatureThirteenLayout() {}

    func lyricsState(of lyrics: MusicNPMusicNowPlayingLyricsViewController) -> (isSet: Bool, value: UInt8) {
        (false, 0)
    }

    func releaseLyricsState(of lyrics: MusicNPMusicNowPlayingLyricsViewController) {}

    func setBackdropBehindLyrics(_ behind: Bool) {
        guard behind else { return }
        controls?.backdropView.isHidden = false
    }

    func setSyncedLyricsDelegate(_ lyrics: MusicNPMusicNowPlayingLyricsViewController) {
        lyrics.loadViewIfNeeded()
        lyrics.syncedLyricsViewController?.delegate = self
        lyrics.syncedLyricsViewController?.timingProvider = timing
    }

    func lyricsNowPlayingDidChange(_ lyrics: MusicNPMusicNowPlayingLyricsViewController) {
        lyrics.syncedLyricsViewController?.timingProvider = timing
    }

    func lyricsLayoutDidChange(_ lyrics: MusicNPMusicNowPlayingLyricsViewController, from old: Bool) {
        if lyrics.layout == old { return }
        lyrics.loadViewIfNeeded()
        lyrics.syncedLyricsViewController?.isFullScreen = lyrics.layout
        lyrics.view.setNeedsLayout()
    }

    func setLyricsCompositingFilter(_ lyrics: MusicNPMusicNowPlayingLyricsViewController, _ filter: String?) {
        lyrics.lyricsCompositingFilter = filter
        lyrics.container?.layer.compositingFilter = filter
    }

    func setLyricsBottomInset(_ lyrics: MusicNPMusicNowPlayingLyricsViewController, _ inset: CGFloat) {
        lyrics.loadViewIfNeeded()
        lyrics.syncedLyricsViewController?.bottomTapAreaHeight = max(inset, 0)
        lyrics.view.setNeedsLayout()
    }

    func lyricsContainerSizeDidChange(_ lyrics: MusicNPMusicNowPlayingLyricsViewController) {
        lyrics.loadViewIfNeeded()
        lyrics.syncedLyricsViewController?.containerHeight = lyrics.containerSize.height
        lyrics.view.setNeedsLayout()
    }

    func lyricsArtworkFrameDidChange(_ lyrics: MusicNPMusicNowPlayingLyricsViewController) {
        lyrics.view.setNeedsLayout()
    }

    func makeAnimationData(view: UIView, previousMode: MusicNPNowPlayingViewController.Mode) -> MusicNPNowPlayingViewController.AnimationData {
        var toRegular = false
        if case .regular = previousMode { toRegular = true }
        let opacityAnimator = UIViewPropertyAnimator(
            duration: toRegular ? 0.3 : 0.18,
            controlPoint1: CGPoint(x: 0.42, y: 0),
            controlPoint2: CGPoint(x: 0.58, y: 1.0),
            animations: nil)
        let spring = UISpringTimingParameters(mass: 1.0, stiffness: 450, damping: 45, initialVelocity: .zero)
        let positionAnimator = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        let transform: CGAffineTransform
        if toRegular, nowPlayingController?.layoutType != .regularExtended, let controls {
            let height = controls.contentLayoutGuide.layoutFrame.height
            transform = CGAffineTransform(translationX: 0, y: height).scaledBy(x: 0.95, y: 0.95)
        } else {
            transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }
        let position = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: positionAnimator,
            setup: { view.transform = transform },
            animation: { view.transform = .identity },
            delay: toRegular ? 0 : 0.07,
            reversedDelay: 0)
        let opacity = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: opacityAnimator,
            setup: { view.alpha = 0 },
            animation: { view.alpha = 1.0 },
            delay: MusicNPPresentQueueHooks.opacityDelayTable[toRegular ? 0 : 1],
            reversedDelay: 0)
        return MusicNPNowPlayingViewControllerAnimationData(positionAnimationDescriptor: position, opacityAnimationDescriptor: opacity)
    }

    func makeDismissAnimationData(view: UIView, flag: Bool) -> MusicNPNowPlayingViewController.AnimationData? {
        guard flag else { return nil }
        let opacityAnimator = UIViewPropertyAnimator(
            duration: 0.18,
            controlPoint1: CGPoint(x: 0.42, y: 0),
            controlPoint2: CGPoint(x: 0.58, y: 1.0),
            animations: nil)
        let spring = UISpringTimingParameters(mass: 1.0, stiffness: 450, damping: 45, initialVelocity: .zero)
        let positionAnimator = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        let transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        let position = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: positionAnimator,
            setup: { view.transform = .identity },
            animation: { view.transform = transform },
            delay: 0,
            reversedDelay: 0)
        let opacity = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: opacityAnimator,
            setup: { view.alpha = 1.0 },
            animation: { view.alpha = 0 },
            delay: 0,
            reversedDelay: 0)
        return MusicNPNowPlayingViewControllerAnimationData(positionAnimationDescriptor: position, opacityAnimationDescriptor: opacity)
    }

    func startAnimationData() {
        nowPlayingController?.animationDataDidChange()
    }

    func reverse(_ data: MusicNPNowPlayingViewController.AnimationData) {
        data.advance()
    }

    func presentLyricsReversalDidComplete() {
        controls?.view.setNeedsLayout()
    }

    func motionBackgroundUnavailable() -> Bool {
        !(nowPlayingController?.viewSupportsMotionBackground ?? false)
    }

    func motionBoundsAreEmpty(_ bounds: CGRect) -> Bool {
        bounds.isEmpty
    }

    // 0x1006b65b0
    func motionDataState() -> Int8? {
        guard let data = nowPlayingController?.currentMotionData else { return nil }
        switch data.keyframeData {
        case .square: return 0
        case .tall: return 1
        case nil: return nil
        }
    }

    func motionArtworkPrepare(_ content: MusicNPNowPlayingContentView) {
        content.containerView.clipsToBounds = true
        content.needsSquareMotionUpdate = true
    }

    func motionArtworkAnimations(_ content: MusicNPNowPlayingContentView) {
        content.alpha = 1
        content.setNeedsLayout()
        content.layoutIfNeeded()
    }

    func motionBackgroundPrepare(_ content: MusicNPNowPlayingContentView) {
        content.nowPlayingShouldShowMotionBackground = true
        content.needsSquareMotionUpdate = true
    }

    func motionBackgroundAnimations(_ content: MusicNPNowPlayingContentView, flag: Bool, scale: CGFloat, radius: CGFloat) {
        content.containerView.layer.cornerRadius = radius
        content.containerView.layer.cornerCurve = .continuous
        content.setNeedsLayout()
        content.layoutIfNeeded()
    }

    // 0x1006b65b0
    func contentTraitValue(_ traits: UITraitCollection) -> UInt8 {
        traits[MusicNPLayoutTypeTrait.self]
    }

    func placeBelowBackdrop(_ view: UIView, constraints: [NSLayoutConstraint]) {
        guard let controls, let container = view.superview else { return }
        controls.view.insertSubview(container, belowSubview: controls.backdropView)
        NSLayoutConstraint.activate(constraints)
    }

    func presentQueue() {
        guard let nowPlayingController else { return }
        nowPlayingController.presentQueue(size: nowPlayingController.view.bounds.size, animated: true, persistsPreference: true)
    }

    func syncedLyricsViewControllerWillBeginUserScrolling(_ controller: MusicNPSyncedLyricsViewController) {
        nowPlayingController?.lyricsFullScreenTimer?.invalidate()
        nowPlayingController?.lyricsFullScreenTimer = nil
    }

    func syncedLyricsViewControllerDidScrollDown(_ controller: MusicNPSyncedLyricsViewController) {
        controls?.setControlsHidden(false, animated: true)
    }

    func syncedLyricsViewControllerDidScrollUp(_ controller: MusicNPSyncedLyricsViewController) {
        controls?.setControlsHidden(true, animated: true)
    }
}

@MainActor
final class MusicNPLayerAnimatorSources: NSObject, MusicNPLayerPropertyAnimatorSource {
    // 0x100e64968
    var animatableKeyPaths: [String] {
        ["position", "bounds.origin", "bounds.size", "transform", "anchorPoint", "opacity", "shadowOpacity", "backgroundColor"]
    }

    // 0x100e63418
    var additiveKeyPaths: Set<String> {
        ["position", "bounds.origin", "bounds.size", "transform", "anchorPoint", "opacity", "shadowOpacity"]
    }

    func add(_ value: NSObject, to base: NSObject, multipliedBy factor: Int32) -> NSObject? {
        let selector = NSSelectorFromString("CA_addValue:multipliedBy:")
        if base.responds(to: selector) {
            typealias Add = @convention(c) (AnyObject, Selector, AnyObject, Int32) -> AnyObject?
            let function = unsafeBitCast(base.method(for: selector), to: Add.self)
            if let result = function(base, selector, value, factor) as? NSObject {
                return result
            }
        }
        return Self.sum(base, value, Double(factor))
    }

    func setHighFrameRateReason(_ reason: UInt32, on animation: CAAnimation) {
        let selector = NSSelectorFromString("setHighFrameRateReason:")
        guard animation.responds(to: selector) else { return }
        typealias Setter = @convention(c) (AnyObject, Selector, UInt32) -> Void
        let function = unsafeBitCast(animation.method(for: selector), to: Setter.self)
        function(animation, selector, reason)
    }

    func filter(ofType type: String) -> NSObject {
        CAFilter(type: type)
    }

    private static func sum(_ base: NSObject, _ value: NSObject, _ factor: Double) -> NSObject? {
        if let lhs = base as? NSNumber, let rhs = value as? NSNumber {
            return NSNumber(value: lhs.doubleValue + rhs.doubleValue * factor)
        }
        guard let lhs = base as? NSValue, let rhs = value as? NSValue else { return nil }
        let type = String(cString: lhs.objCType)
        if type.hasPrefix("{CGPoint") {
            let a = lhs.cgPointValue
            let b = rhs.cgPointValue
            return NSValue(cgPoint: CGPoint(x: a.x + b.x * factor, y: a.y + b.y * factor))
        }
        if type.hasPrefix("{CGSize") {
            let a = lhs.cgSizeValue
            let b = rhs.cgSizeValue
            return NSValue(cgSize: CGSize(width: a.width + b.width * factor, height: a.height + b.height * factor))
        }
        if type.hasPrefix("{CGRect") {
            let a = lhs.cgRectValue
            let b = rhs.cgRectValue
            return NSValue(cgRect: CGRect(x: a.minX + b.minX * factor, y: a.minY + b.minY * factor, width: a.width + b.width * factor, height: a.height + b.height * factor))
        }
        return nil
    }
}

extension MusicNPSources {
    static let lyricsSource = MusicNPLyricsSources()
    static let lyricsPanelSources = MusicNPLyricsPanelSources()
    static let layerAnimatorSources = MusicNPLayerAnimatorSources()

    static func installLyrics() {
        MusicNPLyricsPanelHooks.source = lyricsPanelSources
        MusicNPLayerPropertyAnimator.source = layerAnimatorSources
    }
}
