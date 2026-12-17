import os
import SwiftUI
import UIKit

@MainActor
@Observable
final class MusicNPMorphingMotionArtworkState {
    var showsPlainMotion: Bool
    var corner: MusicNPCorner?
    var isMusicPlaying: Bool
    var isMotionPlaying: Bool
    var size: CGSize?
    var shrinkFactor: Double

    init(showsPlainMotion: Bool = false, corner: MusicNPCorner? = nil, isMusicPlaying: Bool = false) {
        self.showsPlainMotion = showsPlainMotion
        self.corner = corner
        self.isMusicPlaying = isMusicPlaying
        isMotionPlaying = true
        size = nil
        shrinkFactor = 1.0
    }
}

struct MusicNPMorphingMotionArtwork: View {
    var videoURL: URL?
    var keyframeImage: UIImage
    var maximumMotionSize: CGSize?
    var state: MusicNPMorphingMotionArtworkState?
    @State private var isShrunk = false

    private var shrunkTarget: Bool {
        guard let state, state.showsPlainMotion else { return false }
        return !state.isMusicPlaying
    }

    private var aspectRatio: MusicNPNowPlayingArtworkBackground.AspectRatio {
        keyframeImage.size.width == keyframeImage.size.height ? .square : .tall3x4
    }

    private var staticArt: Image {
        Image(uiImage: keyframeImage).resizable(capInsets: EdgeInsets(), resizingMode: .stretch)
    }

    // 0x1006c1458
    @ViewBuilder
    var body: some View {
        if let state, let maximumMotionSize {
            let playing = MusicNPNowPlayingArtworkBackground.motionCollection(
                videoURL: videoURL, showsPlainMotion: state.showsPlainMotion, maximumMotionSize: maximumMotionSize,
                artworkAspectRatio: aspectRatio, staticArt: staticArt, isMotionPlaying: state.isMotionPlaying)
                ?? MusicNPNowPlayingArtworkBackground.view(
                    videoURL: videoURL, showsPlainMotion: state.showsPlainMotion, maximumMotionSize: maximumMotionSize,
                    artworkAspectRatio: aspectRatio, staticArt: staticArt)
            let corner = state.corner ?? .radius(0, -1)
            (playing ?? AnyView(EmptyView()))
                .corner(corner)
                .border(state.showsPlainMotion ? .artwork : .clear, corner: corner)
                .frame(width: state.size?.width, height: state.size?.height, alignment: .center)
                .scaleEffect(isShrunk ? state.shrinkFactor : 1.0, anchor: .center)
                .ignoresSafeArea(.all, edges: .all)
                .onAppear { setShrunkWithoutAnimation() }
                .onChange(of: state.isMusicPlaying, initial: false) { _, _ in musicPlayingDidChange() }
                .onChange(of: state.showsPlainMotion, initial: false) { _, newValue in showsPlainMotionDidChange(newValue) }
        } else {
            (MusicNPNowPlayingArtworkBackground.view(videoURL: nil, showsPlainMotion: false, maximumMotionSize: nil,
                                                     artworkAspectRatio: aspectRatio, staticArt: staticArt) ?? AnyView(EmptyView()))
        }
    }

    // 0x1006c2594
    private func setShrunkWithoutAnimation() {
        let target = shrunkTarget
        if isShrunk != target { isShrunk = target }
    }

    // 0x1006c26e4
    private func musicPlayingDidChange() {
        let target = shrunkTarget
        guard isShrunk != target else { return }
        let animation: Animation = target
            ? .interpolatingSpring(mass: 5.0, stiffness: 500.0, damping: 1000.0, initialVelocity: 0)
            : .interpolatingSpring(mass: 2.0, stiffness: 300.0, damping: 28.0, initialVelocity: 0)
        withAnimation(animation) { isShrunk = target }
    }

    // 0x1006c289c
    private func showsPlainMotionDidChange(_ newValue: Bool) {
        let target = shrunkTarget
        guard isShrunk != target else { return }
        let duration = UIView.inheritedAnimationDuration
        let animation = Animation.easeInOut(duration: duration * 0.6).delay(newValue ? duration * 0.2 : 0)
        withAnimation(animation) { isShrunk = target }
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

extension MusicNPNowPlayingViewController {
    private static let morphingLogger = Logger(subsystem: "com.apple.Music", category: "NowPlaying")

    // 0x10025a19c
    static func motionFlavor(for size: CGSize) -> MusicNPEditorialVideoArtworkFlavor? {
        let ratio = size.height / size.width
        if ratio <= 1.75 {
            if size.height <= 1000.0 {
                if ratio < 1.4 { return nil }
            } else if ratio < 1.3 {
                return nil
            }
            return .motionDetailSquare
        }
        if 2.2 < ratio { return nil }
        return .motionDetailTall
    }

    // 0x1006b34b8
    func makeMorphingMotionArtwork() -> MusicNPMorphingMotionArtworkState? {
        guard let motionData = currentMotionData, let keyframe = motionData.keyframeData,
              let screenSize = view.window?.windowScene?.screen.bounds.size else {
            morphingMotionArtwork = nil
            return nil
        }
        let shows = shouldShowMotionBackground
        let state = MusicNPMorphingMotionArtworkState(showsPlainMotion: !shows, corner: shows ? nil : .large,
                                                      isMusicPlaying: nowPlayingState == 2)
        let width = min(screenSize.width, screenSize.height)
        var height = width
        if Self.motionFlavor(for: screenSize) == .motionDetailTall { height = width * 4.0 / 3.0 }
        morphingMotionArtwork = MusicNPMorphingMotionArtwork(
            videoURL: motionData.videoArtwork.url, keyframeImage: keyframe.image,
            maximumMotionSize: CGSize(width: width, height: height), state: state)
        return state
    }

    // 0x1006b4a70
    func morphingMotionApplyArtworkAlphas(controls: MusicNPMusicNowPlayingControlsViewController) {
        guard !controls.motionArtworkAllowsSquareMotion(), controls.allowsMotion, let artworkView = controls.artworkView else { return }
        if shouldShowMotionBackground {
            artworkView.alpha = 0
            artworkView.artworkView.isHidden = false
            artworkView.artworkView.alpha = 1.0
        } else if !(MusicNPMotionArtworkHooks.source?.isFeatureEnabled(0xd) ?? false) {
            artworkView.alpha = 1.0
            artworkView.artworkView.alpha = 0
        }
    }

    // 0x1006b4f08
    func morphingMotionDidShow() {
        guard shouldShowMotionBackground, let controls = controlsViewController else { return }
        let was = controls.nowPlayingShouldShowMotionBackground
        controls.nowPlayingShouldShowMotionBackground = true
        if !was {
            controls.artworkView?.nowPlayingShouldShowMotionBackground = true
            view.setNeedsLayout()
        }
    }

    // 0x1006b510c
    func morphingMotionDidTransition() {
        guard let controls = controlsViewController, !controls.motionArtworkAllowsSquareMotion(),
              let container = morphingMotionArtworkContainer else { return }
        container.alpha = 1.0
        if let state = container.state, !state.isMotionPlaying { state.isMotionPlaying = true }
    }

    // 0x1006a4ae4
    func morphingMotionHideOutgoingSquareArtwork(controls: MusicNPMusicNowPlayingControlsViewController, container: UIView) {
        let outgoingView: UIView
        var completion: (() -> Void)?
        if let existing = outgoingArtwork as? MusicNPMorphingMotionArtworkContainer {
            outgoingView = existing
            completion = { existing.removeFromSuperview() }
        } else if let artworkView = controls.artworkView {
            outgoingView = artworkView
            controls.deferArtworkModeUpdates = true
            completion = { [weak self] in
                self?.controlsViewController?.deferArtworkModeUpdates = false
                artworkView.freezeSquareMotion = false
                if artworkView.needsSquareMotionUpdate {
                    artworkView.squareMotionKeyframeView?.removeFromSuperview()
                    artworkView.squareMotionKeyframeView = nil
                    artworkView.squareMotionSnapshot?.removeFromSuperview()
                    artworkView.squareMotionSnapshot = nil
                    artworkView.hideSquareMotion(animated: false, clearsContainer: true)
                }
                artworkView.alpha = 0
                artworkView.transform = .identity
                self?.controlsViewController?.reattachArtworkView()
            }
        } else {
            return
        }
        guard let mask = MusicNPArtworkSmartTransitionMask(style: .fadeIn, view: container) else { return }
        container.superview?.insertSubview(outgoingView, belowSubview: container)
        outgoingView.translatesAutoresizingMaskIntoConstraints = true
        outgoingView.transform = .identity
        outgoingView.frame = controls.artworkLayoutGuide.layoutFrame
        mask.metalView.frame = view!.bounds
        mask.completionHandler = { [weak self] in
            completion?()
            self?.artworkViewMask = nil
            let outgoing = self?.outgoingArtwork
            self?.outgoingArtwork = nil
            outgoing?.removeFromSuperview()
        }
        artworkViewMask = mask
        MusicNPArtworkSmartTransitionValues.addTransformAnimation(outgoing: true, to: outgoingView)
        Self.morphingLogger.log("| 🫥😐 – Hiding square artwork")
    }

    // 0x1006b4ffc
    func morphingMotionKeyframeStep(controls: MusicNPMusicNowPlayingControlsViewController) {
        guard let artworkView = controls.artworkView else { return }
        artworkView.updateSquareMotionKeyframeView()
        artworkView.installSquareMotionKeyframeView()
        UIView.animate(withDuration: 0.2) {
            artworkView.squareMotionKeyframeView?.alpha = 1
        }
    }

    // 0x1006b4be8
    func morphingMotionClearOutgoing() {
        artworkViewMask = nil
        let outgoing = outgoingArtwork
        outgoingArtwork = nil
        outgoing?.removeFromSuperview()
    }

    // 0x1006a4ae4
    func showMorphingMotionView(animated: Bool, _ animatesIn: Bool) {
        let source = MusicNPMotionArtworkHooks.source
        if source?.isFeatureEnabled(0xd) ?? false {
            if let artworkView = controlsViewController!.artworkView, case .square? = artworkView.motionData?.keyframeData {
                artworkView.updateSquareMotionContainer()
                artworkView.installSquareMotionContainerView()
            }
            return
        }
        let nextURL = currentMotionData?.videoArtwork.url
        if let existing = morphingMotionArtwork, existing.videoURL == nextURL, morphingMotionArtworkContainerIsVisible { return }
        guard let controls = controlsViewController, let state = makeMorphingMotionArtwork(),
              let artwork = morphingMotionArtwork else { return }
        guard controls.allowsMotion, let artworkView = controls.artworkView, !artworkView.isBeingDonated else { return }
        let previousContainer = morphingMotionArtworkContainer
        hideMorphingMotionView(animated: animated)
        let hostingView = MusicNPMusicNowPlayingControlsViewController.forAutolayout(_UIHostingView(rootView: artwork))
        let container = MusicNPMorphingMotionArtworkContainer()
        morphingMotionArtworkContainer = container
        container.state = state
        container.addSubview(hostingView)
        UIView.performWithoutAnimation {
            container.alpha = (!animated && !self.isViewTransitioning) ? 1.0 : 0
        }
        container.translatesAutoresizingMaskIntoConstraints = false
        let controlsView = controls.view!
        if !shouldShowMotionBackground, controls.artworkView != nil {
            controlsView.insertSubview(container, aboveSubview: artworkView)
        } else {
            controlsView.insertSubview(container, aboveSubview: animatedBackgroundViewContainer)
        }
        let guideConstraints = [
            container.leadingAnchor.constraint(equalTo: morphingMotionLayoutGuide.leadingAnchor),
            container.topAnchor.constraint(equalTo: morphingMotionLayoutGuide.topAnchor),
            container.trailingAnchor.constraint(equalTo: morphingMotionLayoutGuide.trailingAnchor),
            container.bottomAnchor.constraint(equalTo: morphingMotionLayoutGuide.bottomAnchor),
        ]
        morphingMotionContainerViewConstraints = guideConstraints
        let hostConstraints = [
            hostingView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            hostingView.topAnchor.constraint(equalTo: container.topAnchor),
            hostingView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            hostingView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ]
        NSLayoutConstraint.activate(hostConstraints + guideConstraints)
        animateMotionBackground(duration: 0, false, false, true)
        if shouldShowSmartTransition {
            container.alpha = 1.0
            let data = artworkTransitionData
            if data.rawValue & 0xff00 == 0x200 || data.low != 0 || shouldShowMotionBackground {
                MusicNPArtworkSmartTransitionValues.addTransformAnimation(outgoing: false, to: container)
                Self.morphingLogger.log("| 🫥😐 – Showing morphingMotionView: full-screen mode")
                if data.rawValue & 0xff00 != 0x200, data.rawValue & 0xff == 1 {
                    morphingMotionHideOutgoingSquareArtwork(controls: controls, container: container)
                }
            } else {
                Self.morphingLogger.log("| 🫥😐 – Showing morphingMotionView: plain motion mode")
                if let mask = MusicNPArtworkSmartTransitionMask(style: .fadeIn, view: container) {
                    if let previousContainer {
                        controlsView.insertSubview(container, aboveSubview: previousContainer)
                    }
                    mask.metalView.frame = controls.artworkLayoutGuide.layoutFrame
                    mask.completionHandler = { [weak self] in
                        self?.morphingMotionClearOutgoing()
                    }
                    artworkViewMask = mask
                }
            }
        } else if !animatesIn {
            if isViewTransitioning {
                viewTransitionCompletions.append { [weak self] in
                    self?.morphingMotionApplyArtworkAlphas(controls: controls)
                }
            } else {
                morphingMotionApplyArtworkAlphas(controls: controls)
            }
        } else {
            UIView.animate(withDuration: 0.15) {
                self.morphingMotionApplyArtworkAlphas(controls: controls)
            }
        }
        if animated, !shouldShowSmartTransition {
            UIView.animate(withDuration: 0.15) {
                self.morphingMotionArtworkContainer?.alpha = 1.0
            } completion: { [weak self] _ in
                self?.morphingMotionDidShow()
            }
            return
        }
        if isViewTransitioning {
            UIView.performWithoutAnimation {
                self.morphingMotionKeyframeStep(controls: controls)
            }
            state.isMotionPlaying = false
            viewTransitionCompletions.append { [weak self] in
                self?.morphingMotionDidTransition()
            }
        } else {
            morphingMotionDidShow()
        }
    }
}
