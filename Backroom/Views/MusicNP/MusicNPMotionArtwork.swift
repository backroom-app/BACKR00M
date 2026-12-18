import AVFoundation
import Combine
import Observation
import os
import SwiftUI
import UIKit

struct MusicNPVideoArtwork: Equatable, Sendable, CustomStringConvertible {
    var url: URL
    var flavor: MusicNPEditorialVideoArtworkFlavor

    var description: String { "\(flavor) \(url.lastPathComponent)" }
    var previewFrame: MusicNPVideoArtworkPreviewFrame { MusicNPVideoArtworkPreviewFrame(url: url) }
}

struct MusicNPVideoArtworkPreviewFrame: Sendable {
    var url: URL

    func image(width: CGFloat, height: CGFloat, pixelLength: CGFloat) async throws -> UIImage {
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: url.path)))
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: width, height: height)
        let frame = try await generator.image(at: .zero).image
        return UIImage(cgImage: frame, scale: 1 / pixelLength, orientation: .up)
    }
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
    // 0x1002d1684
    static let motionLogger = Logger(subsystem: "com.apple.amp.Music", category: "NowPlaying.Motion")
    let videoArtwork: MusicNPVideoArtwork
    let videoFlavor: MusicNPEditorialVideoArtworkFlavor
    @Published var keyframeData: MusicNPMotionKeyframeData?
    var keyframeSnapshot: UIView?
    var shouldSnapshotKeyframe: Bool
    var keyframeSnapshotSize: CGSize?
    let keyframeSize: CGSize
    var loadKeyframeDataTask: Task<Void, Never>?
    var keyframeSnapshotTask: Task<Void, Error>?

    // 0x10025a278
    init(window: UIWindow, videoArtwork: MusicNPVideoArtwork, videoFlavor: MusicNPEditorialVideoArtworkFlavor) {
        self.videoArtwork = videoArtwork
        self.videoFlavor = videoFlavor
        self.keyframeData = nil
        self.keyframeSnapshot = nil
        self.shouldSnapshotKeyframe = false
        self.keyframeSnapshotSize = nil
        self.loadKeyframeDataTask = nil
        self.keyframeSnapshotTask = nil
        let scale = window.traitCollection.displayScale
        let bounds = window.screen.bounds
        switch videoFlavor {
        case .motionDetailSquare:
            let side = min(bounds.width, bounds.height)
            self.keyframeSize = CGSize(width: scale * side, height: scale * side)
        case .motionDetailTall:
            self.keyframeSize = CGSize(width: scale * bounds.width, height: scale * (bounds.width * 4.0 / 3.0))
        }
    }

    convenience init(videoArtwork: MusicNPVideoArtwork) {
        self.init(window: UIApplication.shared.appKeyWindow ?? UIWindow(), videoArtwork: videoArtwork, videoFlavor: videoArtwork.flavor)
    }

    var squareMotionPresence: MusicNPSquareMotionPresence {
        guard let keyframeData else { return .none }
        if case .square = keyframeData { return .present }
        return .absent
    }

    // 0x10025a90c
    func loadKeyframeData() {
        guard loadKeyframeDataTask == nil else { return }
        loadKeyframeDataTask = Task { @MainActor in
            await self.fetchKeyframeData()
        }
    }

    // 0x10025af44
    func fetchKeyframeData() async {
        Self.motionLogger.log("Fetching keyframe data for \(self.videoArtwork.description, privacy: .public)")
        let artwork = videoArtwork.previewFrame
        do {
            let image = try await artwork.image(width: keyframeSize.width, height: keyframeSize.height,
                                                pixelLength: 1 / UITraitCollection.current.displayScale)
            keyframeData = videoFlavor == .motionDetailSquare ? .square(image) : .tall(image)
            snapshotKeyframeIfNeeded()
        } catch {
            Self.motionLogger.log("MotionData: MINP keyframe image download failed with error: \(error as NSError, privacy: .public).")
        }
    }

    // 0x10025bbb8
    func snapshotKeyframeIfNeeded() {
        guard shouldSnapshotKeyframe, let size = keyframeSnapshotSize, let keyframeData else {
            keyframeSnapshotTask?.cancel()
            keyframeSnapshotTask = nil
            return
        }
        if let keyframeSnapshot, keyframeSnapshot.frame.size == size { return }
        switch keyframeData {
        case .tall: guard videoFlavor == .motionDetailTall else { return }
        case .square: guard videoFlavor == .motionDetailSquare else { return }
        }
        let image = keyframeData.image
        keyframeSnapshotTask?.cancel()
        keyframeSnapshotTask = Task { @MainActor in
            try await self.snapshotKeyframe(image: image, size: size)
        }
    }

    // 0x10025c130
    func snapshotKeyframe(image: UIImage, size: CGSize) async throws {
        let ratio: MusicNPNowPlayingArtworkBackground.AspectRatio = image.size.width == image.size.height ? .square : .tall3x4
        // 0x10025e2bc
        let staticArt = Image(uiImage: image).resizable(capInsets: EdgeInsets(), resizingMode: .stretch)
        guard let background = MusicNPNowPlayingArtworkBackground.view(videoURL: nil, showsPlainMotion: false, maximumMotionSize: nil,
                                                                         artworkAspectRatio: ratio, staticArt: staticArt) else { return }
        let hostingView = _UIHostingView(rootView: background)
        hostingView.frame = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        let sizeDescription = MusicNPNowPlayingArtworkBackground.description(of: size)
        Self.motionLogger.log("Snapshotting keyframe for \(self.videoArtwork.description, privacy: .public) @ \(sizeDescription, privacy: .public)")
        do {
            try Task.checkCancellation()
            let snapshot = try await Self.mcuiSnapshot(of: hostingView.layer)
            try Task.checkCancellation()
            Self.motionLogger.log("Did snapshot keyframe for \(self.videoArtwork.description, privacy: .public) @ \(sizeDescription, privacy: .public)")
            let snapshotView = UIImageView(image: snapshot)
            snapshotView.frame = hostingView.frame
            keyframeSnapshot = snapshotView
        } catch is CancellationError {
            Self.motionLogger.log("Cancelled snapshot for \(self.videoArtwork.description, privacy: .public) @ \(sizeDescription, privacy: .public)")
        } catch {
            Self.motionLogger.error("Error with snapshot for \(self.videoArtwork.description, privacy: .public) @ \(sizeDescription, privacy: .public): \(error as NSError)")
        }
    }

    // 0x10025c3f8
    static func mcuiSnapshot(of layer: CALayer) async throws -> UIImage {
        guard let getter = PrivateSymbol.layerMCUI.resolved({ UnsafeRawPointer($0) }, absent: nil),
              let function = PrivateSymbol.layerSnapshotFunction.resolved({ UnsafeRawPointer($0) }, absent: nil) else {
            throw CancellationError() // guess
        }
        let namespace = MusicNPCallObjectGetter(getter, Unmanaged.passUnretained(layer).toOpaque())
        let snapshot = unsafeBitCast((function, namespace), to: (@MainActor () async throws -> UIImage).self)
        return try await snapshot()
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
    case concentric(Double)
    case rounded

    // 0x100d1feb8
    @MainActor
    static var large: MusicNPCorner {
        .radius(UIDevice.current.userInterfaceIdiom == .vision ? 16.0 : 10.0, -1)
    }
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
    func updateMotionPlayback(for controller: MusicNPNowPlayingViewController, animated: Bool, _ b: Bool)
    func refreshMotion(in contentView: MusicNPNowPlayingContentView)
    func didLayoutSquareArtwork(_ contentView: MusicNPNowPlayingContentView, for controller: MusicNPNowPlayingViewController)
}

@MainActor
enum MusicNPMotionArtworkHooks {
    static weak var source: (any MusicNPMotionArtworkSource)?
    static var defaultSource: MusicNPDefaultMotionArtworkSource { MusicNPDefaultMotionArtworkSource.shared }
}

@MainActor
final class MusicNPDefaultMotionArtworkSource: MusicNPMotionArtworkSource { // guess
    static let shared = MusicNPDefaultMotionArtworkSource()
    weak var manager: MusicNPMotionArtworkManager?
    private(set) var currentResponse: [MusicNPMotionData] = []
    private var track: MediaItem?
    private var trackObserver: AnyCancellable?
    private var animatedCoversObserver: AnyCancellable?
    private var lookupTask: Task<Void, Never>?
    private var lookupKey: String?

    private var observedPlayer: PlaybackCoordinator?

    private func ensureObserving() {
        let player = (MusicNPSession.shared.player ?? MusicBackend.shared.player)
        guard observedPlayer !== player else { return }
        observedPlayer = player
        trackObserver = player.$currentTrack.sink { [weak self] track in
            MainActor.assumeIsolated {
                self?.track = track
                self?.refresh(track: track, animated: ModSettings.shared.animatedCovers)
            }
        }
        animatedCoversObserver = ModSettings.shared.$animatedCovers.sink { [weak self] animated in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.refresh(track: self.track, animated: animated)
            }
        }
    }

    func adopt(_ manager: MusicNPMotionArtworkManager) {
        ensureObserving()
        if self.manager !== manager {
            self.manager = manager
            manager.updateNowPlayingMotionData()
        }
        if manager.supportedNowPlayingArtworkFlavors.isEmpty {
            manager.supportedNowPlayingArtworkFlavors = [.motionDetailTall, .motionDetailSquare]
        }
    }

    private func refresh(track: MediaItem?, animated: Bool) {
        let album = track?.albumTitle ?? ""
        let artist = track?.coverArtist ?? ""
        let disc = track?.coverDisc ?? 1
        let key = TallCoverKey.of(album: album, artist: artist, disc: disc, animated: animated)
        guard key != lookupKey else { return }
        lookupKey = key
        lookupTask?.cancel()
        guard animated, let track, !album.isEmpty else {
            setResponse([])
            return
        }
        let tallNow = Covers.albumMotionNow(albumTitle: album, artist: artist, type: "tall", disc: track.coverDisc)
        let squareNow = Covers.albumMotionNow(albumTitle: album, artist: artist, type: "square", disc: track.coverDisc)
        setResponse(Self.response(tall: tallNow, square: squareNow, reusing: []))
        let storeID = track.appleStoreID
        lookupTask = Task { [weak self] in
            let tall = await Covers.albumMotion(albumTitle: album, artist: artist, type: "tall", storeID: storeID, disc: track.coverDisc)
            let square = await Covers.albumMotion(albumTitle: album, artist: artist, type: "square", storeID: storeID, disc: track.coverDisc)
            guard !Task.isCancelled, let self, self.lookupKey == key else { return }
            let response = Self.response(tall: tall, square: square, reusing: self.currentResponse)
            guard response.map(\.videoArtwork) != self.currentResponse.map(\.videoArtwork) else { return }
            self.setResponse(response)
        }
    }

    private static func response(tall: URL?, square: URL?, reusing current: [MusicNPMotionData]) -> [MusicNPMotionData] {
        let videos = [
            tall.map { MusicNPVideoArtwork(url: $0, flavor: .motionDetailTall) },
            square.map { MusicNPVideoArtwork(url: $0, flavor: .motionDetailSquare) },
        ].compactMap { $0 }
        return videos.map { video in
            current.first { $0.videoArtwork == video } ?? MusicNPMotionData(videoArtwork: video)
        }
    }

    private func setResponse(_ response: [MusicNPMotionData]) {
        response.forEach { $0.loadKeyframeData() }
        currentResponse = response
        manager?.updateNowPlayingMotionData()
    }

    func isFeatureEnabled(_ key: Int) -> Bool { false }
    var largeCornerRadius: Double { 10 }

    func motionArtworkManagerSupports(_ manager: MusicNPMotionArtworkManager, size: CGSize) -> Bool {
        adopt(manager)
        return manager.supportedNowPlayingArtworkFlavors.contains(.motionDetailTall) && size.height > size.width
    }

    func motionArtworkManager(_ manager: MusicNPMotionArtworkManager, hasMotionFor flavor: MusicNPEditorialVideoArtworkFlavor) -> Bool {
        adopt(manager)
        return currentResponse.contains { $0.videoFlavor == flavor }
    }

    func viewSupportsMotionBackground(size: CGSize) -> Bool {
        size.height > size.width
    }

    func controlsAvailableMotionData(_ controls: MusicNPMusicNowPlayingControlsViewController, contains flavor: MusicNPEditorialVideoArtworkFlavor) -> Bool {
        ensureObserving()
        return currentResponse.contains { $0.videoFlavor == flavor }
    }

    func motionTargetSize(for controller: MusicNPNowPlayingViewController, _ a: Bool, _ b: Bool, _ c: Bool) -> CGSize {
        controller.view.bounds.size
    }

    func updateMotionPlayback(for controller: MusicNPNowPlayingViewController, animated: Bool, _ b: Bool) {
        let playing = (MusicNPSession.shared.player ?? MusicBackend.shared.player).isPlaying
        controller.morphingMotionArtworkContainer?.state?.isMusicPlaying = playing
        controller.morphingMotionArtworkContainer?.state?.isMotionPlaying = playing
    }

    func refreshMotion(in contentView: MusicNPNowPlayingContentView) { contentView.setNeedsLayout() }

    func didLayoutSquareArtwork(_ contentView: MusicNPNowPlayingContentView, for controller: MusicNPNowPlayingViewController) {
        ensureObserving()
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
        var available: [MusicNPEditorialVideoArtworkFlavor: MusicNPMotionData] = [:]
        for motionData in response where motionData !== current { available[motionData.videoFlavor] = motionData }
        if let current { available[current.videoFlavor] = current }
        availableNowPlayingMotionData = available
    }
}

extension MusicNPNowPlayingViewController {
    // 0x1006a0e8c
    func wireMotionObservers() {
        videoArtworksObserver = nil
        availableMotionDataObserver = nil
        guard let manager = motionArtworkManager else {
            let old = currentMotionData
            currentMotionData = nil
            currentMotionDataDidChange(old)
            availableMotionData = [:]
            return
        }
        videoArtworksObserver = manager.$currentNowPlayingMotionData
            .receive(on: DispatchQueue.main)
            .sink { [weak self] motionData in
                MainActor.assumeIsolated { self?.currentMotionDataDidPublish(motionData) }
            }
        _ = setAvailableMotionData(manager.availableNowPlayingMotionData)
        availableMotionDataObserver = manager.$availableNowPlayingMotionData
            .receive(on: DispatchQueue.main)
            .sink { [weak self] available in
                MainActor.assumeIsolated { self?.availableMotionDataDidPublish(available) }
            }
    }

    // 0x1006a17cc
    func currentMotionDataDidPublish(_ motionData: MusicNPMotionData?) {
        let old = currentMotionData
        switch (old, motionData) {
        case (nil, nil):
            return
        case let (old?, new?) where old.videoArtwork == new.videoArtwork:
            return
        default:
            break
        }
        currentMotionData = motionData
        currentMotionDataDidChange(old)
    }

    // 0x1006a1cc8
    func availableMotionDataDidPublish(_ available: [MusicNPEditorialVideoArtworkFlavor: MusicNPMotionData]) {
        _ = setAvailableMotionData(available)
        updateMotionKeyframeObservation()
        splaweArtworkActiveStateDidChange()
    }

    // 0x1006a1714
    @discardableResult
    func setAvailableMotionData(_ available: [MusicNPEditorialVideoArtworkFlavor: MusicNPMotionData]) -> Bool {
        availableMotionData = available
        guard Self.source?.isFeatureEnabled(13) == true, let controls = controlsViewController else { return true }
        controls.availableMotionData = available
        if !controls.shouldShowSmartTransition {
            controls.splaweArtworkView.availableMotionData = available
        }
        return false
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
            hideMorphingMotionArtwork(animated: true, removesContainer: true)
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
                artworkView.hideSquareMotion(animated: false, clearsContainer: true)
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
            hideMorphingMotionView(animated: true)
            return showSquareArtwork(animated: true)
        }
        if let artworkView = controls.artworkView {
            artworkView.hideSquareMotion(animated: true, clearsContainer: false)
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
        if morphingMotionArtwork != nil, morphingMotionArtwork?.videoURL != currentMotionData?.videoArtwork.url { return false }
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
        Self.motionLogger.log("| 🫥😐 – Showing square artwork")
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

extension MusicNPNowPlayingViewController {
    // 0x1006b9c90
    func snapshotMorphingMotionArtwork(animated: Bool) {
        let controls = controlsViewController!
        if controls.motionArtworkAllowsSquareMotion() { return }
        guard let container = morphingMotionArtworkContainer else { return }
        let rect: CGRect
        if shouldShowMotionBackground || container.state?.isMusicPlaying == true {
            rect = container.bounds
        } else if let artworkView = controls.artworkView {
            let bounds = container.bounds
            let scale = artworkView.squareMotionPausedScale()
            let inset = bounds.width * ((1 - scale) * 0.5)
            rect = CGRect(x: inset, y: inset, width: bounds.width * scale, height: bounds.height * scale)
        } else {
            rect = .zero
        }
        guard let snapshot = container.resizableSnapshotView(from: rect, afterScreenUpdates: false, withCapInsets: .zero) else { return }
        controlsViewController!.artworkView?.setMorphingMotionSnapshot(snapshot, animated: animated)
    }

    // 0x1006a4944
    func hideMorphingMotionArtwork(animated: Bool, removesContainer: Bool) {
        updateBackdropPause(animated: true)
        if MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) ?? false {
            controlsViewController!.artworkView?.hideSquareMotion(animated: animated, clearsContainer: removesContainer)
            return
        }
        hideMorphingMotionView(animated: animated)
        showSquareArtwork(animated: animated)
        guard removesContainer else { return }
        morphingMotionArtwork = nil
        morphingMotionArtworkContainer = nil
    }

    // 0x1006b3ec4
    func hideMorphingMotionView(animated: Bool) {
        guard let container = morphingMotionArtworkContainer else { return }
        guard animated else {
            container.removeFromSuperview()
            return
        }
        let frame = container.frame
        NSLayoutConstraint.deactivate(morphingMotionContainerViewConstraints)
        container.translatesAutoresizingMaskIntoConstraints = true
        container.frame = frame
        guard shouldShowSmartTransition else {
            // 0x1001d10c0, 0x1006c55ac
            UIView.animate(withDuration: shouldShowSmartTransition ? 3.0 : 0.15) {
                container.alpha = 0
            } completion: { _ in
                container.removeFromSuperview()
            }
            return
        }
        if let state = container.state, !state.showsPlainMotion {
            container.frame = view!.bounds
            container.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            Self.motionLogger.log("| 🫥😐 – Hiding morphingMotionView: full-screen mode")
            let extensionView = MusicNPBackgroundExtensionView(contentView: container)
            let controls = controlsViewController!
            let reference: UIView
            if shouldShowMotionBackground {
                reference = animatedBackgroundViewContainer
            } else {
                reference = controls.artworkView ?? animatedBackgroundViewContainer
            }
            controls.view.insertSubview(extensionView, aboveSubview: reference)
            let width = view!.bounds.width * (4.0 / 3.0)
            let height = view!.bounds.height * (4.0 / 3.0)
            extensionView.frame = CGRect(x: (view!.frame.width - width) * 0.5, y: (view!.frame.height - height) * 0.5,
                                         width: width, height: height)
            container.frame = CGRect(x: abs(extensionView.frame.origin.x), y: abs(extensionView.frame.origin.y),
                                     width: view!.bounds.width, height: view!.bounds.height)
            if let mask = MusicNPArtworkSmartTransitionMask(style: .fadeOut, view: extensionView) {
                mask.metalView.frame = CGRect(x: 0, y: 0, width: width, height: height)
                // 0x1006c5668
                mask.completionHandler = { [weak self] in
                    self?.morphingMotionFadeOutDidComplete()
                }
                artworkViewMask = mask
                mask.metalView.isPaused = true
                mask.metalView.draw()
                mask.metalView.isPaused = false
            }
            let oldOutgoingArtwork = outgoingArtwork
            outgoingArtwork = extensionView
            if let oldOutgoingArtwork, oldOutgoingArtwork !== extensionView { oldOutgoingArtwork.removeFromSuperview() }
            MusicNPArtworkSmartTransitionValues.addTransformAnimation(outgoing: true, to: extensionView)
        } else {
            Self.motionLogger.log("| 🫥😐 – Hiding morphingMotionView: plain motion mode")
            let oldOutgoingArtwork = outgoingArtwork
            outgoingArtwork = container
            if oldOutgoingArtwork !== container { oldOutgoingArtwork?.removeFromSuperview() }
        }
        morphingMotionArtworkContainer?.state = nil
        morphingMotionContainerViewConstraints = []
    }

    // 0x1006b5c78
    func morphingMotionFadeOutDidComplete() {
        let oldOutgoingArtwork = outgoingArtwork
        outgoingArtwork = nil
        oldOutgoingArtwork?.removeFromSuperview()
        artworkViewMask = nil
    }
}

extension MusicNPNowPlayingContentView {
    // 0x100771cc0
    func setMorphingMotionSnapshot(_ snapshot: UIView, animated: Bool) {
        let oldSnapshot = morphingMotionSnapshot
        morphingMotionSnapshot = snapshot
        if let oldSnapshot, oldSnapshot != snapshot { oldSnapshot.removeFromSuperview() }
        installMorphingMotionSnapshot(animated: animated)
        if let window {
            let bounds = window.bounds
            if nowPlayingShouldShowMotionBackground { frame = bounds }
        }
        if nowPlayingShouldShowMotionBackground { artworkView.alpha = 0 }
        if animated { return }
        if nowPlayingShouldShowMotionBackground {
            let displayCornerRadius = traitCollection.displayCornerRadius
            let radius: CGFloat
            switch mode.kind {
            case 0:
                radius = traitCollection.horizontalSizeClass == .regular ? 7.0 : 5.5
            case 1:
                if mode.flag0 && mode.flag8 {
                    radius = Self.layoutFlag(source.boolTrait(traitCollection)) ? 10.0 : 0.0
                } else {
                    radius = 10.0
                }
            default:
                radius = mode.rawValue == 0x8000 ? 10.0 : 0.0
            }
            containerView.clipsToBounds = true
            // 0x1006c7a0c
            UIView.animate(withDuration: 0.35, delay: 0, options: .beginFromCurrentState) {
                self.setContainerCornerRadius(continuous: false, displayCornerRadius, radius)
            }
        }
        guard let snapshot = morphingMotionSnapshot else { return }
        // 0x100776c9c, 0x10077800c
        UIView.animate(withDuration: 0.2, delay: 0.1, options: []) {
            self.artworkView.alpha = 1
            snapshot.alpha = 0
        } completion: { _ in
            snapshot.removeFromSuperview()
        }
    }

    // 0x10077419c
    func installMorphingMotionSnapshot(animated: Bool) {
        guard let snapshot = morphingMotionSnapshot else { return }
        snapshot.contentMode = .scaleAspectFill
        if nowPlayingShouldShowMotionBackground {
            snapshot.translatesAutoresizingMaskIntoConstraints = false
            containerView.addSubview(snapshot)
            if let windowSize {
                NSLayoutConstraint.activate([
                    snapshot.topAnchor.constraint(equalTo: containerView.topAnchor),
                    snapshot.leftAnchor.constraint(equalTo: containerView.leftAnchor),
                    snapshot.rightAnchor.constraint(equalTo: containerView.rightAnchor),
                    snapshot.heightAnchor.constraint(equalTo: snapshot.widthAnchor, multiplier: windowSize.height / windowSize.width),
                ])
            }
        } else {
            snapshot.translatesAutoresizingMaskIntoConstraints = false
            artworkView.addSubview(snapshot)
            NSLayoutConstraint.activate([
                snapshot.topAnchor.constraint(equalTo: artworkView.topAnchor),
                snapshot.bottomAnchor.constraint(equalTo: artworkView.bottomAnchor),
                snapshot.leftAnchor.constraint(equalTo: artworkView.leftAnchor),
                snapshot.rightAnchor.constraint(equalTo: artworkView.rightAnchor),
            ])
            snapshot.layer.masksToBounds = true
            if artworkView.alpha < 1 { artworkView.alpha = 1 }
            if !animated {
                var radius = artworkView.effectiveRadius(corner: .allCorners)
                if radius > 0 {
                    if !squareMotionState.isPlaying { radius *= squareMotionPausedScale() }
                    snapshot.layer.cornerRadius = radius
                    snapshot.layer.cornerCurve = .continuous
                }
            }
        }
        layoutIfNeeded()
    }

    // 0x100773f38
    func setContainerCornerRadius(continuous: Bool, _ continuousRadius: CGFloat, _ radius: CGFloat) {
        containerView.layer.cornerRadius = continuous ? continuousRadius : radius
        containerView.layer.cornerCurve = continuous ? .continuous : .circular
    }

    // 0x100770b58
    func hideSquareMotion(animated: Bool, clearsContainer: Bool) {
        if traitCollection.userInterfaceIdiom == .pad, !source.isFeatureEnabled(0xd) { return }
        if let squareMotionContainerView {
            if animated {
                if squareMotionContainerView.alpha != 0 {
                    // 0x1001d10c0, 0x1006c55ac
                    UIView.animate(withDuration: motionAnimationDuration) {
                        squareMotionContainerView.alpha = 0
                    } completion: { _ in
                        squareMotionContainerView.removeFromSuperview()
                    }
                }
            } else {
                squareMotionContainerView.removeFromSuperview()
            }
        }
        artworkView.isHidden = false
        if clearsContainer { squareMotionContainer = nil }
    }
}
