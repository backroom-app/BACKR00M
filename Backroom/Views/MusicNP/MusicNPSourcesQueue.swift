import SwiftUI
import UIKit
import os

@MainActor
final class MusicNPQueueSongArtwork: MusicNPQueueArtworkSource {
    private static let imageTag = 0x4D4E5051
    private let url: URL?
    private var generation = 0

    init(url: URL?) {
        self.url = url
    }

    func apply(to view: UIView) {
        let imageView: UIImageView
        if let existing = view.viewWithTag(Self.imageTag) as? UIImageView {
            imageView = existing
        } else {
            imageView = UIImageView(frame: view.bounds)
            imageView.tag = Self.imageTag
            imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.backgroundColor = UIColor.white.withAlphaComponent(0.1)
            view.addSubview(imageView)
        }
        imageView.image = nil
        generation += 1
        let mine = generation
        let url = url
        Task { @MainActor [weak self, weak imageView] in
            let image = await ArtworkLoader.uiImage(from: url)
            guard let self, let imageView, self.generation == mine else { return }
            imageView.image = image
        }
    }
}

@MainActor
final class MusicNPQueuePlayHandle: MusicNPQueuePlaySource {
    let name: String
    init(name: String) { self.name = name }
}

@MainActor
final class MusicNPQueueEmptyState: MusicNPQueueEmptyStateSource {
    private weak var controller: MusicNPNowPlayingQueueViewController?

    init(controller: MusicNPNowPlayingQueueViewController) {
        self.controller = controller
    }

    var emptyStateAttributedText: NSAttributedString {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        let font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .title3).pointSize, weight: .semibold)
        return NSAttributedString(string: "Nothing is queued. Add songs to play next.", attributes: [.font: font, .paragraphStyle: style])
    }

    var emptyStateAccessibilityText: String { "Nothing is queued. Add songs to play next." }
    // 0x1002d364c
    var emptyStateHeaderSpacing: CGFloat { 10 }
    var upNextSectionMinY: CGFloat { controller?.upNextSectionMinY ?? 0 }
    // 0x1002dadf0
    var traitBoolIsSet: Bool { MusicNPNowPlayingQueueViewControllerValues.FUN_10069c590(controller?.traitCollection[MusicNPLayoutTypeTrait.self] ?? 0) }
    var queueView: UIView { controller?.view ?? UIView() }
    var queueCollectionView: UICollectionView { controller?.collectionView ?? UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout()) }
    var layoutSectionSource: (any MusicNPQueueLayoutSectionSource)? { controller }

    func sectionKindDidChangeContentSize() {
        controller?.view.setNeedsLayout()
    }
}

@MainActor
final class MusicNPQueueSources: NSObject, MusicNPNowPlayingQueueSource, MusicNPPresentQueueSource, MusicNPQueueCellSource {
    static let shared = MusicNPQueueSources()

    private static let log = Logger(subsystem: "app.backroom", category: "MusicNPQueue")

    var historyItems: [MediaItem] {
        let played: [MediaItem]
        if let player = MusicNPSession.shared.player {
            played = Array(player.queue.prefix(max(0, min(player.queuePosition, player.queue.count))))
        } else {
            played = []
        }
        let inQueue = Set((MusicNPSession.shared.player?.queue ?? []).map(\.id))
        let earlier = PlayHistoryStore.shared.entries.reversed().map(\.item).filter { !inQueue.contains($0.id) }
        return earlier + played
    }

    func presentMusicPicker(with tracks: [MediaItem], playerResponse: PlaybackCoordinator) {
        guard !tracks.isEmpty else { return }
        AddToPlaylist.present(tracks)
    }

    func queueSectionDidChange(_ kind: Int, animated: Bool) {
        Self.log.debug("queue section \(kind, privacy: .public)")
    }

    // 0x1002d4288
    func queueDidScroll(offset: CGFloat) {
        guard let controller = MusicNPSession.shared.nowPlayingViewController, case .queue = controller.mode, !controller.isBeingPresented,
              let controls = controller.controlsViewController else { return }
        let previous = controls.artworkTopOffset
        controls.artworkTopOffset = offset
        if offset != previous { controls.updateTopViewsTransform() }
    }

    func artwork(for item: MediaItem) -> any MusicNPQueueArtworkSource {
        MusicNPQueueSongArtwork(url: item.artworkURL)
    }

    func makeEmptyState(for controller: MusicNPNowPlayingQueueViewController) -> MusicNPQueueEmptyState {
        MusicNPQueueEmptyState(controller: controller)
    }

    func makePlaySource() -> (any MusicNPQueuePlaySource)? {
        // guess
        let list = PlayOrigin.shared.current?.list ?? MusicNPSession.shared.player?.currentTrack?.albumTitle
        guard let list, !list.isEmpty else { return nil }
        return MusicNPQueuePlayHandle(name: list)
    }

    private static func topViewController() -> UIViewController? {
        var top = UIApplication.shared.appKeyWindow?.rootViewController
        while let next = top?.presentedViewController { top = next }
        return top
    }

    func makeQueueViewController(for controller: MusicNPNowPlayingViewController, bottomContentInset: CGFloat) -> UIViewController {
        let queue = MusicNPNowPlayingQueueViewController(playerResponse: controller.nowPlaying ?? MusicNPSession.shared.player)
        queue.delegate = self
        queue.bottomContentInset = bottomContentInset
        return queue
    }

    func prepareForQueue(controller: MusicNPNowPlayingViewController) {
        controller.controlsViewController?.backdropView.isHidden = false
    }

    func motionBackgroundIsBlocked(controller: MusicNPNowPlayingViewController) -> Bool {
        UIAccessibility.isReduceMotionEnabled
    }

    func refreshSquareMotion(controller: MusicNPNowPlayingViewController, layout: UInt32) {
        controller.view.setNeedsLayout()
    }

    func applyMode(controller: MusicNPNowPlayingViewController, previous: MusicNPNowPlayingViewController.Mode) {
        controller.view.setNeedsLayout()
    }

    func controlsUpdateLayout(controls: MusicNPMusicNowPlayingControlsViewController, layout: UInt32, animated: Bool) {
        controls.view.setNeedsLayout()
        if animated {
            UIView.animate(withDuration: 0.3) { controls.view.layoutIfNeeded() }
        }
    }

    func controlsContentViewDidChange(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.view.setNeedsLayout()
    }

    func controlsPanelButtonsDidChange(controls: MusicNPMusicNowPlayingControlsViewController, includesLyrics: Bool) {
        if includesLyrics { controls.updateLyricsButton() }
        controls.updateQueueButton()
        controls.view.setNeedsLayout()
    }

    func controlsDidRemovePanelContent(controls: MusicNPMusicNowPlayingControlsViewController) {
        controls.backdropView.isHidden = true
        controls.view.setNeedsLayout()
    }

    func restoreArtworkAfterPanel(controller: MusicNPNowPlayingViewController) {
        controller.view.setNeedsLayout()
    }

    func lyricsBackgroundView(controller: MusicNPNowPlayingViewController) -> UIView? {
        nil
    }

    func updateMotionBackdropForPanel(controller: MusicNPNowPlayingViewController) {
        controller.view.setNeedsLayout()
    }

    func makeDismissAnimationData(controller: MusicNPNowPlayingViewController, view: UIView, animated: Bool) -> MusicNPNowPlayingViewControllerAnimationData? {
        guard animated else { return nil }
        let opacityAnimator = UIViewPropertyAnimator(
            duration: 0.18,
            controlPoint1: CGPoint(x: 0.42, y: 0),
            controlPoint2: CGPoint(x: 0.58, y: 1.0),
            animations: nil)
        let spring = UISpringTimingParameters(mass: 1.0, stiffness: 450, damping: 45, initialVelocity: .zero)
        let positionAnimator = UIViewPropertyAnimator(duration: 0, timingParameters: spring)
        let position = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: positionAnimator,
            setup: {},
            animation: { view.transform = CGAffineTransform(scaleX: 0.9, y: 0.9) },
            delay: 0,
            reversedDelay: 0)
        let opacity = MusicNPNowPlayingViewControllerAnimationDescriptor(
            animator: opacityAnimator,
            setup: {},
            animation: { view.alpha = 0 },
            delay: 0,
            reversedDelay: 0)
        return MusicNPNowPlayingViewControllerAnimationData(positionAnimationDescriptor: position, opacityAnimationDescriptor: opacity)
    }

    // 0x1005e98cc
    var DAT_1014d3030: CGFloat { 48 }
    // 0x1005e9958
    var DAT_1014d3038: CGFloat { DAT_1014d3030 + DAT_1014d3040 }
    // 0x1005e9914
    var DAT_1014d3040: CGFloat { 12 }
    // 0x1005e9938
    var DAT_1014d3048: CGFloat { 5 }
    var DAT_1014d3050: Bundle { .main }
    // 0x1005c444c
    var DAT_1014d2da0: UIColor { UIColor.white.withAlphaComponent(0.94) }
    // 0x1005c45b8
    var DAT_1014d2da8: UIColor { UIColor.white.withAlphaComponent(0.45) }
    // 0x1005c46fc
    var DAT_1014d2db0: UIColor {
        // 0x1005c4724
        UIColor { traits in
            UIColor.label.withAlphaComponent(traits[MusicNPMotionBackgroundTrait.self] ? 0.08 : 0.7)
        }
    }
    var explicitSymbol: String { "E" }
    var explicitAccessibilityLabel: String { "Explicit" }

    func trait_10131a360(_ traits: UITraitCollection) -> Bool {
        traits[MusicNPMotionBackgroundTrait.self]
    }

    func trait_10131a380(_ traits: UITraitCollection) -> Bool {
        (traits[MusicNPLayoutTypeTrait.self] & 0xfe) == 2
    }

    var traitDefinition_10131a360: any UITraitDefinition.Type { MusicNPMotionBackgroundTrait.self }
    var traitDefinition_10131a380: any UITraitDefinition.Type { MusicNPLayoutTypeTrait.self }
}

extension MusicNPQueueSources {
    static func artwork(for item: MediaItem) -> any MusicNPQueueArtworkSource {
        shared.artwork(for: item)
    }
}

extension MusicNPSources {
    static func installQueue() {
        let sources = MusicNPQueueSources.shared
        MusicNPQueueValues.source = sources
        MusicNPPresentQueueHooks.source = sources
    }

    static func artwork(for item: MediaItem) -> any MusicNPQueueArtworkSource {
        MusicNPQueueSources.artwork(for: item)
    }
}
