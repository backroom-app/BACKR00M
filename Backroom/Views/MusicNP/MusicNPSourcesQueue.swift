import SwiftUI
import UIKit
import os

struct MusicNPQueueLayoutFlagTrait: UITraitDefinition {
    static let defaultValue = false
    static let affectsColorAppearance = false
}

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
final class MusicNPQueuePlayHandle: MusicNPQueuePlaySource {}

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
    var emptyStateHeaderSpacing: CGFloat { 16 } // guess
    var upNextSectionMinY: CGFloat { controller?.upNextSectionMinY ?? 0 }
    var traitBoolIsSet: Bool { controller?.traitCollection[MusicNPQueueLayoutFlagTrait.self] ?? false }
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
        guard let player = MusicNPSession.shared.player else { return [] }
        let end = max(0, min(player.queuePosition, player.queue.count))
        return Array(player.queue.prefix(end))
    }

    func presentMusicPicker(with tracks: [MediaItem], playerResponse: PlaybackCoordinator) {
        guard !tracks.isEmpty, let presenter = Self.topViewController() else { return }
        let host = UIHostingController(rootView: AddToPlaylistSheet(items: tracks))
        presenter.present(host, animated: true)
    }

    func queueSectionDidChange(_ kind: Int, animated: Bool) {
        Self.log.debug("queue section \(kind, privacy: .public)")
    }

    func artwork(for item: MediaItem) -> any MusicNPQueueArtworkSource {
        MusicNPQueueSongArtwork(url: item.artworkURL)
    }

    func makeEmptyState(for controller: MusicNPNowPlayingQueueViewController) -> MusicNPQueueEmptyState {
        MusicNPQueueEmptyState(controller: controller)
    }

    func makePlaySource() -> any MusicNPQueuePlaySource {
        MusicNPQueuePlayHandle()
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

    func applyQueueLayout(controller: MusicNPNowPlayingViewController, data: MusicNPNowPlayingViewControllerQueueModeData) {
        data.topBackdropHeightConstraint.constant = controller.view.safeAreaInsets.top
        data.bottomBackdropView.isEnabled = !motionBackgroundIsBlocked(controller: controller)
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

    var DAT_1014d3030: CGFloat { 48 } // guess
    var DAT_1014d3038: CGFloat { 0 } // guess
    var DAT_1014d3040: CGFloat { 12 } // guess
    var DAT_1014d3048: CGFloat { 6 } // guess
    var DAT_1014d3050: Bundle { .main }
    var DAT_1014d2da0: UIColor { .white } // guess
    var DAT_1014d2da8: UIColor { UIColor.white.withAlphaComponent(0.6) } // guess
    var DAT_1014d2db0: UIColor { UIColor.white.withAlphaComponent(0.15) } // guess
    var explicitSymbol: String { "E" } // guess
    var explicitAccessibilityLabel: String { "Explicit" }

    func trait_10131a360(_ traits: UITraitCollection) -> Bool {
        traits.accessibilityContrast == .high // guess
    }

    func trait_10131a380(_ traits: UITraitCollection) -> Bool {
        traits[MusicNPQueueLayoutFlagTrait.self]
    }

    var traitDefinition_10131a360: any UITraitDefinition.Type { UITraitAccessibilityContrast.self }
    var traitDefinition_10131a380: any UITraitDefinition.Type { MusicNPQueueLayoutFlagTrait.self }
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
