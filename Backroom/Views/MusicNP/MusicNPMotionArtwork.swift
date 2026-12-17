import AVFoundation
import Combine
import Observation
import os
import SwiftUI
import UIKit

struct MusicNPVideoArtwork: Equatable, Sendable {
    var url: URL
    var flavor: MusicNPEditorialVideoArtworkFlavor
}

enum MusicNPMotionKeyframeData {
    case square(UIImage)
    case tall(UIImage)

    var image: UIImage {
        switch self {
        case .square(let image), .tall(let image): return image
        }
    }
}

@MainActor
final class MusicNPMotionData: ObservableObject, MusicNPNowPlayingContentMotionData {
    let videoArtwork: MusicNPVideoArtwork
    let videoFlavor: MusicNPEditorialVideoArtworkFlavor
    @Published var keyframeData: MusicNPMotionKeyframeData?
    var keyframeSnapshot: UIImage?
    var shouldSnapshotKeyframe: Bool
    var keyframeSnapshotSize: CGSize?
    var keyframeSize: CGSize?
    var loadKeyframeDataTask: Task<Void, Never>?
    var keyframeSnapshotTask: Task<Void, Never>?

    init(videoArtwork: MusicNPVideoArtwork, shouldSnapshotKeyframe: Bool = false) {
        self.videoArtwork = videoArtwork
        self.videoFlavor = videoArtwork.flavor
        self.keyframeData = nil
        self.keyframeSnapshot = nil
        self.shouldSnapshotKeyframe = shouldSnapshotKeyframe
        self.keyframeSnapshotSize = nil
        self.keyframeSize = nil
        self.loadKeyframeDataTask = nil
        self.keyframeSnapshotTask = nil
    }

    var squareMotionPresence: MusicNPSquareMotionPresence {
        guard let keyframeData else { return .none }
        if case .square = keyframeData { return .present }
        return .absent
    }

    func loadKeyframeData() { // guess
        guard keyframeData == nil, loadKeyframeDataTask == nil else { return }
        let source = videoArtwork.url
        let flavor = videoFlavor
        loadKeyframeDataTask = Task { [weak self] in
            guard source.isFileURL else { return }
            let asset = AVURLAsset(url: URL(fileURLWithPath: source.path))
            let generator = AVAssetImageGenerator(asset: asset)
            generator.appliesPreferredTrackTransform = true
            guard let frame = try? await generator.image(at: .zero).image else { return }
            let image = UIImage(cgImage: frame)
            guard let self else { return }
            self.keyframeSize = image.size
            self.keyframeData = flavor == .motionDetailTall ? .tall(image) : .square(image)
            self.loadKeyframeDataTask = nil
        }
    }

    deinit {
        loadKeyframeDataTask?.cancel()
        keyframeSnapshotTask?.cancel()
    }
}

struct MusicNPArtworkTransitionData: Equatable, Sendable {
    var rawValue: UInt32

    var low: UInt8 { UInt8(rawValue & 0xff) }
    var middle: UInt8 { UInt8((rawValue >> 8) & 0xff) }
    var high: UInt8 { UInt8((rawValue >> 16) & 0xff) }

    static let initial = MusicNPArtworkTransitionData(rawValue: 0x0200)
}

enum MusicNPCorner: Equatable, Sendable {
    case radius(Double, Int)
    case large
}

@MainActor
protocol MusicNPMotionArtworkSource: AnyObject {
    func isFeatureEnabled(_ key: Int) -> Bool
    var currentResponse: [MusicNPMotionData] { get }
    var largeCornerRadius: Double { get }
    func motionArtworkManagerSupports(_ manager: MusicNPMotionArtworkManager, size: CGSize) -> Bool
    func motionArtworkManager(_ manager: MusicNPMotionArtworkManager, hasMotionFor flavor: MusicNPEditorialVideoArtworkFlavor) -> Bool
    func viewSupportsMotionBackground(size: CGSize) -> Bool
    func controlsAvailableMotionData(_ controls: MusicNPMusicNowPlayingControlsViewController, contains flavor: MusicNPEditorialVideoArtworkFlavor) -> Bool
    func motionTargetSize(for controller: MusicNPNowPlayingViewController, _ a: Bool, _ b: Bool, _ c: Bool) -> CGSize
    func resetMotionArtwork(for controller: MusicNPNowPlayingViewController, _ a: Bool, _ b: Bool)
    func updateMotionPlayback(for controller: MusicNPNowPlayingViewController, animated: Bool, _ b: Bool)
    func prepareSquareArtwork(for controller: MusicNPNowPlayingViewController, animated: Bool)
    func updateSquareMotion(in contentView: MusicNPNowPlayingContentView, _ a: Bool, _ b: Bool)
    func refreshMotion(in contentView: MusicNPNowPlayingContentView)
    func didLayoutSquareArtwork(_ contentView: MusicNPNowPlayingContentView, for controller: MusicNPNowPlayingViewController)
}

@MainActor
enum MusicNPMotionArtworkHooks {
    static weak var source: (any MusicNPMotionArtworkSource)?
    static var defaultSource: MusicNPDefaultMotionArtworkSource?
}

@MainActor
final class MusicNPDefaultMotionArtworkSource: MusicNPMotionArtworkSource { // guess
    weak var manager: MusicNPMotionArtworkManager?
    private(set) var currentResponse: [MusicNPMotionData] = []
    private var trackObserver: AnyCancellable?
    private var lookupTask: Task<Void, Never>?
    private var lookupKey: String?

    init(player: PlaybackCoordinator, manager: MusicNPMotionArtworkManager) {
        self.manager = manager
        trackObserver = player.$currentTrack.sink { [weak self] track in
            MainActor.assumeIsolated { self?.trackDidChange(track) }
        }
    }

    private func trackDidChange(_ track: MediaItem?) {
        let album = track?.albumTitle ?? ""
        let artist = track?.coverArtist ?? ""
        let key = "\(album)|\(artist)"
        guard key != lookupKey else { return }
        lookupKey = key
        lookupTask?.cancel()
        currentResponse = []
        manager?.updateNowPlayingMotionData()
        guard let track, !album.isEmpty else { return }
        let storeID = track.appleStoreID
        lookupTask = Task { [weak self] in
            var found: [MusicNPMotionData] = []
            let service = AnimatedArtworkService.shared
            if let tall = await service.albumMotionVideo(albumTitle: album, artist: artist, type: "tall", storeID: storeID) {
                found.append(MusicNPMotionData(videoArtwork: MusicNPVideoArtwork(url: tall, flavor: .motionDetailTall)))
            }
            if let square = await service.albumMotionVideo(albumTitle: album, artist: artist, type: "square", storeID: storeID) {
                found.append(MusicNPMotionData(videoArtwork: MusicNPVideoArtwork(url: square, flavor: .motionDetailSquare)))
            }
            guard !Task.isCancelled, let self, self.lookupKey == key else { return }
            found.forEach { $0.loadKeyframeData() }
            self.currentResponse = found
            self.manager?.updateNowPlayingMotionData()
        }
    }

    func isFeatureEnabled(_ key: Int) -> Bool { false }
    var largeCornerRadius: Double { 10 }

    func motionArtworkManagerSupports(_ manager: MusicNPMotionArtworkManager, size: CGSize) -> Bool {
        manager.supportedNowPlayingArtworkFlavors.contains(.motionDetailTall) && size.height > size.width
    }

    func motionArtworkManager(_ manager: MusicNPMotionArtworkManager, hasMotionFor flavor: MusicNPEditorialVideoArtworkFlavor) -> Bool {
        currentResponse.contains { $0.videoFlavor == flavor }
    }

    func viewSupportsMotionBackground(size: CGSize) -> Bool {
        size.height > size.width
    }

    func controlsAvailableMotionData(_ controls: MusicNPMusicNowPlayingControlsViewController, contains flavor: MusicNPEditorialVideoArtworkFlavor) -> Bool {
        currentResponse.contains { $0.videoFlavor == flavor }
    }

    func motionTargetSize(for controller: MusicNPNowPlayingViewController, _ a: Bool, _ b: Bool, _ c: Bool) -> CGSize {
        controller.view.bounds.size
    }

    func resetMotionArtwork(for controller: MusicNPNowPlayingViewController, _ a: Bool, _ b: Bool) {}
    func updateMotionPlayback(for controller: MusicNPNowPlayingViewController, animated: Bool, _ b: Bool) {}
    func prepareSquareArtwork(for controller: MusicNPNowPlayingViewController, animated: Bool) {}
    func updateSquareMotion(in contentView: MusicNPNowPlayingContentView, _ a: Bool, _ b: Bool) {}
    func refreshMotion(in contentView: MusicNPNowPlayingContentView) { contentView.setNeedsLayout() }
    func didLayoutSquareArtwork(_ contentView: MusicNPNowPlayingContentView, for controller: MusicNPNowPlayingViewController) {}
}

@MainActor
@Observable
final class MusicNPMorphingMotionArtworkState {
    var showsPlainMotion: Bool = false
    var corner: MusicNPCorner? = .large
    var isMusicPlaying: Bool = false
    var isMotionPlaying: Bool = false
    var size: CGSize?
    var shrinkFactor: Double = 0.73
}

struct MusicNPMorphingMotionArtwork: View { // guess
    var videoURL: URL?
    var state: MusicNPMorphingMotionArtworkState
    var largeCornerRadius: Double

    private var cornerRadius: Double {
        switch state.corner {
        case .radius(let radius, _): return radius
        case .large: return largeCornerRadius
        case nil: return 0
        }
    }

    var body: some View {
        let size = state.size ?? .zero
        ZStack {
            if let videoURL {
                LoopingVideoView(url: videoURL)
                    .aspectRatio(contentMode: .fill)
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .allowsHitTesting(false)
    }
}

@MainActor
final class MusicNPMorphingMotionArtworkContainer: UIView {
    var state: MusicNPMorphingMotionArtworkState?

    // 0x1006c302c
    override init(frame: CGRect) {
        state = MusicNPMorphingMotionArtworkState()
        super.init(frame: frame)
    }

    // 0x1006c30a8
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func install(_ artwork: MusicNPMorphingMotionArtwork) {
        subviews.forEach { $0.removeFromSuperview() }
        let host = UIHostingController(rootView: artwork)
        host.view.backgroundColor = .clear
        host.view.frame = bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(host.view)
    }

    // 0x1006c2fe4
    override func layoutSubviews() {
        super.layoutSubviews()
        layoutMorphingState()
    }

    // 0x1006c2c20
    func layoutMorphingState() {
        let frameSize = frame.size
        if let state, let size = state.size, frameSize.width == size.width, frameSize.height == size.height {
            return
        }
        if UIView.inheritedAnimationDuration == 0 {
            guard let state else { return }
            let bounds = bounds.size
            if let size = state.size, size.width == bounds.width, size.height == bounds.height {
                return
            }
            state.size = bounds
        } else {
            let duration = UIView.inheritedAnimationDuration
            withAnimation(.easeInOut(duration: duration)) {
                self.applyBoundsSize()
            }
        }
    }

    // 0x1006c2e8c
    func applyBoundsSize() {
        state?.size = bounds.size
    }
}

extension MusicNPMotionArtworkManager {
    // 0x1002cf088
    func updateNowPlayingMotionData() {
        guard let source = MusicNPMotionArtworkHooks.source else { return }
        let response = source.currentResponse
        let flavors = supportedNowPlayingArtworkFlavors
        let current = response.first { $0.videoFlavor == .motionDetailTall && flavors.contains(.motionDetailTall) }
            ?? response.first { flavors.contains($0.videoFlavor) }
        currentNowPlayingMotionData = current
        availableNowPlayingMotionData = response.filter { $0 !== current } + (current.map { [$0] } ?? [])
    }
}

extension MusicNPMusicNowPlayingControlsViewController {
    // 0x100198444
    func motionArtworkAllowsSquareMotion() -> Bool {
        guard let source = MusicNPMotionArtworkHooks.source, source.isFeatureEnabled(0xd) else { return false }
        guard source.controlsAvailableMotionData(self, contains: .motionDetailTall) else { return false }
        if isAnimatingDismissal { return false }
        if !source.isFeatureEnabled(0xd) { return false }
        if UIAccessibility.isReduceMotionEnabled { return false }
        if UIAccessibility.isInvertColorsEnabled { return false }
        if traitCollection.accessibilityContrast == .high { return false }
        return splaweArtworkView.state.allowsMotion
    }
}

extension MusicNPNowPlayingViewController {
    private static let motionLogger = Logger(subsystem: "com.apple.Music", category: "NowPlaying")

    // 0x10025ac18
    func motionDataFits(_ motionData: MusicNPMotionData, size: CGSize) -> Bool {
        let ratio = size.height / size.width
        let flavor: MusicNPEditorialVideoArtworkFlavor
        if ratio <= 1.75 {
            if size.height <= 1000.0 {
                if ratio < 1.4 { return false }
            } else if ratio < 1.3 {
                return false
            }
            flavor = .motionDetailSquare
        } else {
            if 2.2 < ratio { return false }
            flavor = .motionDetailTall
        }
        guard let keyframe = motionData.keyframeData else { return false }
        let isTall: Bool
        if case .tall = keyframe { isTall = true } else { isTall = false }
        if flavor == .motionDetailSquare { return !isTall }
        return isTall
    }

    // 0x10069d53c
    func updateArtworkTransitionData() {
        guard isViewLoaded else {
            needsUpdateArtworkTransitionData = true
            return
        }
        guard let source = MusicNPMotionArtworkHooks.source else { return }
        let size = view.bounds.size
        let managerFits: Bool
        if let manager = motionArtworkManager {
            managerFits = source.motionArtworkManagerSupports(manager, size: size)
        } else {
            managerFits = false
        }
        var kind: UInt32 = 0
        if !source.isFeatureEnabled(0xd) {
            let showing = shouldShowMotionBackground
            if managerFits && source.viewSupportsMotionBackground(size: size) {
                kind = showing ? 3 : 1
            } else {
                kind = showing ? 2 : 0
            }
        } else if let controls = controlsViewController {
            let hasContent = controls.motionArtworkAllowsSquareMotion() && controls.splaweArtworkView.content != nil
            if UIAccessibility.isReduceMotionEnabled
                || UIAccessibility.isInvertColorsEnabled
                || traitCollection.accessibilityContrast == .high {
                kind = hasContent ? 2 : 0
            } else if controls.splaweArtworkView.state.allowsMotion, let manager = motionArtworkManager,
                      source.motionArtworkManager(manager, hasMotionFor: .motionDetailTall) {
                kind = hasContent ? 3 : 1
            } else {
                kind = hasContent ? 2 : 0
            }
        }
        var square: UInt32 = 0
        var middle: UInt32 = 0
        var reachesMotion = false
        if let motion = currentMotionData {
            if motionDataFits(motion, size: size) {
                reachesMotion = true
            } else if let keyframe = motion.keyframeData, case .square = keyframe {
                reachesMotion = true
            }
        }
        if reachesMotion {
            if managerFits {
                square = 0x10000
            } else if let manager = motionArtworkManager {
                square = source.motionArtworkManager(manager, hasMotionFor: .motionDetailSquare) ? 0x10000 : 0
            }
            middle = 0x100
        } else if managerFits {
            square = 0x10000
        } else if let manager = motionArtworkManager {
            square = source.motionArtworkManager(manager, hasMotionFor: .motionDetailSquare) ? 0x10000 : 0
        }
        artworkTransitionData = MusicNPArtworkTransitionData(rawValue: square | kind | middle)
    }

    // 0x1006a26b4
    func currentMotionDataDidChange(_ motionData: MusicNPMotionData?) {
        previousMotionVideoArtwork = motionData?.videoArtwork
        if let motionData {
            previousMotionBackgroundDataWasReady = motionDataFits(motionData, size: view.bounds.size)
        } else {
            previousMotionBackgroundDataWasReady = false
        }
        updateMotionKeyframeObservation()
    }

    // 0x1006a1d30
    func updateMotionKeyframeObservation() {
        guard let motionData = currentMotionData else {
            _ = updateMotionBackground(true, false, returnIfAnimated: false)
            motionKeyframeObserver = nil
            observedMotionData = nil
            return
        }
        if motionData.keyframeData == nil {
            if observedMotionData === motionData { return }
            observedMotionData = motionData
            motionKeyframeObserver = motionData.$keyframeData
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in
                    MainActor.assumeIsolated { self?.updateMotionKeyframeObservation() }
                }
        } else {
            guard controlsViewController != nil else { return }
            _ = updateMotionBackground(true, false, returnIfAnimated: false)
            motionKeyframeObserver = nil
            observedMotionData = nil
        }
    }

    // 0x1006a28bc
    @discardableResult
    func updateMotionBackground(_ first: Bool, _ second: Bool, returnIfAnimated: Bool) -> Bool {
        guard let controls = controlsViewController else { return false }
        let source = MusicNPMotionArtworkHooks.source
        if controls.motionArtworkAllowsSquareMotion() { return false }
        let animated = animateMotionBackground(duration: 0)
        if returnIfAnimated && animated { return animated }
        guard let motionData = currentMotionData, let keyframe = motionData.keyframeData else {
            source?.resetMotionArtwork(for: self, true, true)
            guard let artworkView = controls.artworkView else { return false }
            artworkView.motionData = nil
            source?.refreshMotion(in: artworkView)
            return false
        }
        if !motionDataFits(motionData, size: view.bounds.size) {
            if case .tall = keyframe { return false }
        }
        let previous = previousMotionVideoArtwork
        let next = currentMotionData?.videoArtwork
        if previous == nil && next == nil { return false }
        if let previous, let next, previous == next { return false }
        if let artworkView = controls.artworkView {
            var frozen = false
            if artworkTransitionData.rawValue & 0xff00 == 0x200 {
                artworkView.freezeSquareMotion = false
            } else {
                frozen = artworkTransitionData.low == 1
                artworkView.freezeSquareMotion = frozen
            }
            if !frozen && artworkView.needsSquareMotionUpdate {
                let keyframeView = artworkView.squareMotionKeyframeView
                artworkView.squareMotionKeyframeView = nil
                keyframeView?.removeFromSuperview()
                let snapshot = artworkView.squareMotionSnapshot
                artworkView.squareMotionSnapshot = nil
                snapshot?.removeFromSuperview()
                source?.updateSquareMotion(in: artworkView, false, true)
            }
        }
        if let artworkView = controls.artworkView {
            artworkView.motionData = currentMotionData
            source?.refreshMotion(in: artworkView)
        }
        source?.updateMotionPlayback(for: self, animated: first, second)
        guard case .lyrics = mode else { return false }
        guard (1...2).contains(Int(controls.mode)) else { return false }
        updateBackdropPause(animated: true)
        if !(source?.isFeatureEnabled(0xd) ?? false) {
            source?.prepareSquareArtwork(for: self, animated: true)
            return showSquareArtwork(animated: true)
        }
        if let artworkView = controls.artworkView {
            source?.updateSquareMotion(in: artworkView, true, false)
        }
        return false
    }

    // 0x1006a31f0
    func updateMorphingMotionLayoutGuideConstraints() {
        if shouldShowMotionBackground {
            NSLayoutConstraint.deactivate(morphingMotionLayoutGuideDynamicConstraints)
            NSLayoutConstraint.activate(morphingMotionLayoutGuideFullScreenConstraints)
        } else {
            NSLayoutConstraint.deactivate(morphingMotionLayoutGuideFullScreenConstraints)
            NSLayoutConstraint.activate(morphingMotionLayoutGuideDynamicConstraints)
        }
        view.setNeedsLayout()
    }

    // 0x1006a0e1c
    var morphingMotionArtworkContainerIsVisible: Bool {
        guard let container = morphingMotionArtworkContainer, container.superview != nil else { return false }
        guard container.alpha == 1.0 else { return false }
        return !container.isHidden
    }

    // 0x1006a3314
    @discardableResult
    func animateMotionBackground(duration t: Double, _ a: Bool = false, _ b: Bool = false, _ c: Bool = true) -> Bool {
        guard let controls = controlsViewController else { return false }
        let source = MusicNPMotionArtworkHooks.source
        if controls.motionArtworkAllowsSquareMotion() { return false }
        let oldShouldShow = shouldShowMotionBackground
        let size = source?.motionTargetSize(for: self, a, b, c) ?? view.bounds.size
        viewSupportsMotionBackground = source?.viewSupportsMotionBackground(size: size) ?? false
        var shouldShow = false
        if let motionData = currentMotionData, motionDataFits(motionData, size: size) {
            shouldShow = viewSupportsMotionBackground
        }
        shouldShowMotionBackground = shouldShow
        updateMorphingMotionLayoutGuideConstraints()
        let controlsOld = controls.nowPlayingShouldShowMotionBackground
        controls.nowPlayingShouldShowMotionBackground = shouldShow
        if shouldShow != controlsOld {
            controls.artworkView?.nowPlayingShouldShowMotionBackground = shouldShow
            controls.view.setNeedsLayout()
        }
        if morphingMotionArtworkContainerIsVisible {
            if !(source?.isFeatureEnabled(0xd) ?? false) && !shouldShowMotionBackground {
                controls.artworkView?.alpha = 1.0
                controls.artworkView?.artworkView.alpha = 0
            } else {
                controls.artworkView?.alpha = 0
                controls.artworkView?.artworkView.alpha = 1.0
            }
        }
        if oldShouldShow == shouldShowMotionBackground { return false }
        if let artwork = morphingMotionArtwork {
            let nextURL = currentMotionData?.videoArtwork.url
            if artwork.videoURL != nextURL, let container = morphingMotionArtworkContainer, let state = container.state {
                let next = MusicNPMorphingMotionArtwork(videoURL: nextURL, state: state,
                                                        largeCornerRadius: source?.largeCornerRadius ?? 10)
                morphingMotionArtwork = next
                container.install(next)
            }
        }
        let animation = Animation.easeInOut(duration: t * 0.7)
            .delay(viewSupportsMotionBackground ? 0 : t * 0.3)
        let displayCornerRadius = traitCollection.displayCornerRadius
        if let state = morphingMotionArtworkContainer?.state {
            let corner: MusicNPCorner = oldShouldShow ? .radius(displayCornerRadius, -1) : .large
            if state.corner != corner { state.corner = corner }
        }
        withAnimation(animation, completionCriteria: .removed) {
            self.morphingMotionArtworkContainer?.state?.showsPlainMotion = !self.shouldShowMotionBackground
        } completion: {}
        updateBackdropPause(animated: false)
        guard controls.isViewLoaded else { return false }
        UIView.animate(withDuration: t, delay: 0, options: []) {
            self.view.layoutIfNeeded()
        }
        return true
    }

    // 0x1006b5290
    @discardableResult
    func showSquareArtwork(animated: Bool) -> Bool {
        guard let controls = controlsViewController, let contentView = controls.artworkView else { return false }
        if contentView.alpha != 0 && contentView.artworkView.alpha != 0 && !contentView.artworkView.isHidden {
            return false
        }
        if !animated {
            UIView.performWithoutAnimation {
                contentView.alpha = 1.0
                contentView.artworkView.alpha = 1.0
            }
            return false
        }
        if !shouldShowSmartTransition {
            UIView.animate(withDuration: shouldShowSmartTransition ? 3.0 : 0.15) {
                contentView.alpha = 1.0
                contentView.artworkView.alpha = 1.0
            }
        }
        Self.motionLogger.log("Showing square artwork")
        contentView.alpha = 1.0
        contentView.artworkView.alpha = 1.0
        let controlsView = controls.view!
        let reference: UIView?
        if let container = morphingMotionArtworkContainer {
            reference = container
        } else if !shouldShowMotionBackground && controls.artworkView != nil {
            reference = nil
        } else {
            reference = animatedBackgroundViewContainer
        }
        if let reference, reference.superview === controlsView {
            controlsView.insertSubview(contentView, aboveSubview: reference)
        } else {
            controlsView.addSubview(contentView)
        }
        if artworkTransitionData.rawValue & 0xff00 != 0x200 && artworkTransitionData.low == 0 {
            contentView.translatesAutoresizingMaskIntoConstraints = false
            let guide = controls.artworkLayoutGuide
            NSLayoutConstraint.activate([
                contentView.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
                contentView.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
                contentView.topAnchor.constraint(equalTo: guide.topAnchor),
                contentView.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            ])
            return true
        }
        contentView.translatesAutoresizingMaskIntoConstraints = true
        contentView.frame = controls.artworkLayoutGuide.layoutFrame
        MusicNPMotionArtworkHooks.source?.didLayoutSquareArtwork(contentView, for: self)
        return true
    }
}
