import SwiftUI

/// Native Now Playing (the rebuild of the open/close the way Apple's MediaCoreUI does it:
/// docs/NOW-PLAYING-FLIGHT-SPEC.md). Off by default; LNPopup stays the live path until the
/// owner signs off. Turn on with `AMR_NATIVE_NP=1` at launch (also persisted, so a home-screen
/// launch keeps it) and off with `AMR_NATIVE_NP=0`.
enum NativeNowPlaying {
    private static let key = "AMRNativeNowPlaying"

    static let enabled: Bool = {
        if let v = ProcessInfo.processInfo.environment["AMR_NATIVE_NP"] {
            UserDefaults.standard.set(v == "1", forKey: key)
        }
        return UserDefaults.standard.bool(forKey: key)
    }()
}

/// Apple's `NowPlayingViewModel.PlayerStyle`: the one Now Playing view draws the mini
/// layout or the full layout; flipping it inside the sheet spring is the open/close morph.
enum NativePlayerStyle { case mini, fullScreen }

/// Apple's `NowPlayingViewModel.Lifecycle.TransitionPhase` (raw values match MediaCoreUI).
enum NativeTransitionPhase: Int {
    case expanding, expandingAfterCancelledDismissal, expanded, dismissingInteractively,
         collapsing, collapsed
}

@Observable final class NativeMorphState {
    var style: NativePlayerStyle = .mini
    var phase: NativeTransitionPhase = .collapsed
    /// Height of the accessory slot (the mini layout's height inside the one hosting view).
    var miniHeight: CGFloat = 48
    /// Apple's BackdropConditionObserver: the backdrop runs only when expanded + full screen.
    var backdropRuns: Bool { style == .fullScreen && phase == .expanded }
}

/// Namespace + style shared by the mini layout, the full layout and the one artwork.
struct NativeMorph {
    static let artID = "np.artwork"
    let namespace: Namespace.ID
    let state: NativeMorphState
}

extension EnvironmentValues {
    @Entry var nativeMorph: NativeMorph? = nil
}

/// Step 1: the mini player as the tab bar's real bottom accessory (Apple: MediaCoreUI
/// `CollapsedTabAccessoryViewController` via `setBottomAccessory:animated:`). Layout follows
/// Apple's `MiniPlayerContentView`: HStack { artwork, titles, trailing buttons }.
struct NativeMiniPlayer: View {
    @ObservedObject var player: PlaybackCoordinator
    let artwork: UIImage?
    var onExpand: () -> Void = {}
    /// Set inside the Now Playing sheet: the art is a matched slot (the one artwork follows it).
    var morph: NativeMorph? = nil
    @Environment(\.tabViewBottomAccessoryPlacement) private var placement

    // Metrics ported from the LNPopup bar (LNPopupBar.mm floating compact + PopupBar.swift):
    // art 30pt r6 continuous, 8pt to the titles, title 13 semibold / subtitle 12 regular
    // secondary, one line each, buttons 44x44 with 0 spacing and 2pt trailing.
    static let artSide: CGFloat = 30
    /// Apple's mini player transport symbols (MediaCoreUI 0x1ce03665c / 0x1ce036768):
    /// .system(size: 19, weight: .bold) below a 56pt-tall mini player (26 / 14 above).
    static let buttonFont = Font.system(size: 19, weight: .bold)

    var body: some View {
        let minimized = placement == .inline
        HStack(spacing: 8) {
            if let morph {
                Color.clear.frame(width: Self.artSide, height: Self.artSide)
                    .matchedGeometryEffect(id: NativeMorph.artID, in: morph.namespace,
                                           isSource: morph.state.style == .mini)
            } else {
                Image(uiImage: artwork ?? ArtworkLoader.barPlaceholder)
                    .resizable()
                    .aspectRatio(1, contentMode: .fit)
                    .frame(width: Self.artSide, height: Self.artSide)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .shadow(color: .black.opacity(0.12), radius: 1.5)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(player.currentTrack?.title ?? "Not Playing")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                if let artist = player.currentTrack.map(ContentView.subtitle(for:)), !artist.isEmpty {
                    Text(artist)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 0) {
                Button { player.togglePlayPause() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .font(Self.buttonFont)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                // Skip: enabled exactly when an up-next song exists; hidden when inline.
                Button { player.skipToNext() } label: {
                    Image(systemName: "forward.fill")
                        .font(Self.buttonFont)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .disabled(!player.canSkipNext() || minimized)
                .opacity(minimized ? 0 : (player.canSkipNext() ? 1 : 0.35))
                .frame(width: minimized ? 0 : 44)
                .clipped()
            }
            .padding(.trailing, 2)
        }
        .buttonStyle(.plain)
        .padding(.leading, 16)
        .contentShape(Rectangle())
        .onTapGesture { onExpand() }
        // Apple's mini player (MediaCoreUI ExpandsNowPlayingModifier): swipe up >= 50pt opens.
        .simultaneousGesture(DragGesture(minimumDistance: 50).onEnded { v in
            if v.translation.height < 0 { onExpand() }
        })
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Mini Player")
    }
}

/// Installs the mini player slot as the tab bar's bottom accessory while `enabled`.
/// (`tabViewBottomAccessory(isEnabled:)` is iOS 26.1+; the app targets 26.0.)
struct NativeMiniPlayerAccessory: ViewModifier {
    let enabled: Bool
    @ObservedObject var player: PlaybackCoordinator
    let skipGate: LNPopupSkipGate

    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content.tabViewBottomAccessory(isEnabled: enabled) {
                MiniPlayerSlot(player: player, skipGate: skipGate)
            }
        } else {
            content
        }
    }
}

/// The Now Playing screen fed from the live player. Shared by the LNPopup path
/// (ContentView.popupContent) and the native sheet (NativeNowPlayingPresenter).
struct NowPlayingScreen: View {
    @ObservedObject var player: PlaybackCoordinator
    let isOpen: Bool
    let skipGate: LNPopupSkipGate
    let onDismiss: () -> Void
    /// Native sheet only: Apple's one-view structure (mini layout + full layout + one art).
    var morphState: NativeMorphState? = nil
    var onExpand: () -> Void = {}
    @Namespace private var namespace

    var body: some View {
        if let morphState {
            let morph = NativeMorph(namespace: namespace, state: morphState)
            // Base fills the proposal; both layers pin to its TOP. In the 48pt accessory the full
            // layout is taller than the slot, and a ZStack would be centred (mini pushed out).
            Color.clear
                .overlay(alignment: .top) {
                    screen.environment(\.nativeMorph, morph)
                        .allowsHitTesting(morphState.style == .fullScreen)
                }
                // Mini layout at the top: collapsed this view IS the accessory's content, and at
                // the start of the open the sheet is the accessory's frame.
                .overlay(alignment: .top) {
                    NativeMiniPlayer(player: player, artwork: nil, onExpand: onExpand, morph: morph)
                        .frame(height: morphState.miniHeight)
                        .opacity(morphState.style == .mini ? 1 : 0)
                        .allowsHitTesting(morphState.phase == .collapsed)
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                            print("[AMR][mini] \($0.integral) phase=\(morphState.phase)")
                        }
                }
                // Apple (MediaCoreUI 0x1cdedd86c): Color.clear.overlay(alignment: .top){...}
                // .ignoresSafeArea(.all) - the mini layout sits at the sheet's TOP edge, not 47pt
                // below it under the full-screen safe area.
                .ignoresSafeArea()
        } else {
            screen
        }
    }

    @ViewBuilder private var screen: some View {
        if let track = player.currentTrack {
            // The traced Now Playing screen, fed with the real backend
            // track + controls.
            let index = player.queuePosition
            // Missing audio (file deleted/archived): placeholder art,
            // no artist, title "Now Playing" — never stale metadata.
            let song = AlbumPresentation.makeSong(from: track, index: index)
            let missingSong = player.currentTrackMissing
            // Up-next rows for the queue state's Continue Playing list
            // (everything after the current position in the play queue).
            let nextStart = player.queuePosition + 1
            let upNext = player.queue.indices.contains(nextStart)
                ? Array(player.queue[nextStart...])
                : []
            // Deterministic-swipe previews: the track a committed swipe
            // lands on (nil = no card). Drawn from the coordinator's
            // peek model — the SAME pick advance() will consume — so the
            // card, the handoff, and the track always agree (never a
            // fresh random per reader). Repeat-one has no next card
            // (it replays); previous wraps to the tail under repeat-all.
            let swipePrevious = player.previewPrevious().map {
                SwipePreview(title: $0.title, artists: ContentView.subtitle(for: $0))
            }
            let swipeNext = player.previewNext().map {
                SwipePreview(title: $0.title, artists: ContentView.subtitle(for: $0))
            }
            NowPlayingView(
                song: missingSong ? Song(number: song.number, title: "Now Playing", durationSeconds: song.durationSeconds, backendIndex: song.backendIndex, sourceID: song.sourceID, discNumber: song.discNumber, unnumbered: song.unnumbered) : song,
                artists: missingSong ? "" : ContentView.subtitle(for: track),
                artworkURL: missingSong ? nil : track.artworkURL,
                isPlaying: Binding(
                    get: { player.isPlaying },
                    set: { player.setPlaying($0) }
                ),
                onTogglePlay: { player.togglePlayPause() },
                onNext: { player.skipToNext() },
                onPrevious: { player.skipToPrevious() },
                onDismiss: onDismiss,
                skipGate: skipGate,
                swipeNext: swipeNext,
                swipePrevious: swipePrevious,
                songID: missingSong ? nil : track.id,
                // nil = the view's placeholder state: no animated/tall
                // cover, no lyrics/menu, transport disabled.
                currentTrack: missingSong ? nil : track,
                // Frames for the art slot when the row is a music video
                // (nil for every song) — see PlaybackCoordinator.videoPlayer.
                videoPlayer: player.videoPlayer,
                // Live time feed for the play bar + labels (observed only
                // by the scrub row, never by this whole view).
                clock: player.clock,
                duration: player.duration,
                // Scrub commit: seek to the snapped whole second.
                onScrub: { player.seek(to: $0) },
                // Volume bar: real device output volume.
                volumeProgress: Binding(
                    get: { CGFloat(player.volume) },
                    set: { player.setVolume(Float($0)) }
                ),
                isOpen: isOpen,
                repeatOne: player.repeatMode == .one,
                upNext: upNext,
                queueSourceLabel: track.albumTitle ?? track.albumArtistName,
                onPlayUpNext: { row in
                    player.playAtQueueIndex(nextStart + row)
                },
                history: PlayHistoryStore.shared.entries,
                onClearHistory: { PlayHistoryStore.shared.clear() },
                onPlayHistory: { item in
                    Task { try? await player.play(item) }
                }
            )
        } else {
            Color.black
        }
    }
}

/// Apple's `NowPlayingViewController.AnimationController` is a `_UISheetAnimationController`
/// subclass that sets `sourceFrame` (mini player frame, window space) and `isReversed`.
/// UIKit then animates the sheet's frame sourceFrame <-> full on its sheet spring.
/// Step 3 adds the override (interruptibleAnimator + addNoninteractiveAnimations).
final class NowPlayingAnimationController: _UISheetAnimationController {
    var morph: NativeMorphState?
    private var addedMorph = false

    /// Apple (MediaCoreUI 0x1ce1bbc4c): super, then a non-interactive block that flips
    /// playerStyle inside withTransaction(sheet spring) (0x1ce1bc3c4 -> 0x1ce1b9f0c).
    override func interruptibleAnimator(using ctx: UIViewControllerContextTransitioning) -> UIViewImplicitlyAnimating {
        // Apple's order (MediaCoreUI 0x1ce1bbc78 then 0x1ce1bbc84): add the non-interactive block
        // FIRST, then call super - super schedules the non-interactive animations it already has.
        if !addedMorph, let morph {
            addedMorph = true
            let presenter = NativeNowPlayingPresenter.shared
            let reversed = isReversed
            if reversed {
                // Collapse end (0x1ce1b9694): the host goes back into the accessory - never on a
                // cancelled swipe (the sheet stays up).
                addNoninteractiveCompletion { _ in
                    if !ctx.transitionWasCancelled { presenter.finishCollapse() }
                }
            }
            let target: NativePlayerStyle = reversed ? .mini : .fullScreen
            addNoninteractiveAnimations {
                if reversed { presenter.dropSafeArea() }
                if !reversed {
                    // 0x1ce1bbe84: the ONE hosting controller moves into the sheet without
                    // animation (0x1ce1c26ec), and the accessory glass is stashed (0x1ce1bc360).
                    UIView.performWithoutAnimation { presenter.moveHostIntoSheet() }
                    presenter.hideAccessoryBackground()
                }
                let p = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance()
                    .defaultSheetMetrics().transitionSpringParametersHighSpeed(false)
                withTransaction(Transaction(animation: .spring(response: p._response,
                                                               dampingFraction: p._dampingRatio))) {
                    morph.style = target
                }
            }
        }
        return super.interruptibleAnimator(using: ctx)
    }
}

/// Presents Now Playing the way MediaCoreUI does (expand, 0x1ce1b61e8): a form sheet made
/// full screen with the private sheet flags, growing from the mini player.
@MainActor
final class NativeNowPlayingPresenter: NSObject, UIViewControllerTransitioningDelegate,
                                       UISheetPresentationControllerDelegate {
    static let shared = NativeNowPlayingPresenter()

    /// The accessory slot (Apple: CollapsedTabAccessoryViewController) and the ONE hosting
    /// controller that moves between it and the sheet.
    private weak var slot: UIViewController?
    private var host: UIHostingController<NowPlayingScreen>?
    var miniPlayerView: UIView? { slot?.view }
    private weak var presented: UIViewController?
    let morph = NativeMorphState()

    func installSlot(_ vc: UIViewController, player: PlaybackCoordinator, skipGate: LNPopupSkipGate) {
        slot = vc
        let h = host ?? makeHost(player: player, skipGate: skipGate)
        if morph.phase == .collapsed { move(h, into: vc) }
    }

    // shortcut: isOpen stays true, so the animated cover keeps running in the accessory;
    // drive it from morph.style if that costs battery.
    private func makeHost(player: PlaybackCoordinator, skipGate: LNPopupSkipGate) -> UIHostingController<NowPlayingScreen> {
        let h = UIHostingController(rootView: NowPlayingScreen(
            player: player, isOpen: true, skipGate: skipGate,
            onDismiss: { [weak self] in self?.collapse() },
            morphState: morph,
            onExpand: { [weak self] in self?.expand(player: player, skipGate: skipGate) }))
        h.view.backgroundColor = .clear
        host = h
        return h
    }

    /// MediaCoreUI 0x1ce1b57ec (+ 0x1ce1bdf84): leave the old parent, add the view, adopt.
    private func move(_ h: UIViewController, into parent: UIViewController) {
        guard h.parent !== parent else { return }
        if h.parent != nil {
            h.willMove(toParent: nil)
            h.removeFromParent()
        }
        h.view.removeFromSuperview()
        h.view.frame = parent.view.bounds
        h.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        // In the accessory the (invisible) full layout must not draw outside the capsule.
        h.view.clipsToBounds = parent === slot
        parent.view.addSubview(h.view)
        parent.view.setNeedsLayout()
        parent.addChild(h)
        h.didMove(toParent: parent)
    }

    func moveHostIntoSheet() {
        host?.safeAreaRegions = .all
        if let host, let presented { move(host, into: presented) }
    }

    /// While the sheet shrinks UIKit keeps giving it the full-screen insets (47/34 on a 48pt
    /// view), which pushed the mini layout 47pt down over the tab bar. Measured Nov 13 2026.
    func dropSafeArea() { host?.safeAreaRegions = [] }

    private var miniPlayerFrame: CGRect {
        guard let v = miniPlayerView, v.window != nil else { return .null }
        return v.convert(v.bounds, to: nil)
    }

    func expand(player: PlaybackCoordinator, skipGate: LNPopupSkipGate) {
        if host == nil { _ = makeHost(player: player, skipGate: skipGate) }
        guard presented == nil,
              let window = miniPlayerView?.window ?? UIApplication.shared.connectedScenes
                .compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first,
              var top = window.rootViewController else { return }
        while let p = top.presentedViewController { top = p }

        morph.style = .mini
        morph.phase = .expanding
        // Apple's ExpandedViewController: a container whose view holds the companion glass at
        // index 0; the hosting controller is moved in ABOVE it by the sheet animator.
        let container = UIViewController()
        container.view.backgroundColor = .clear
        container.modalPresentationStyle = .formSheet
        container.transitioningDelegate = self
        if let sheet = container.sheetPresentationController {
            sheet.delegate = self
            sheet._setWantsFullScreen(true)
            sheet._setAllowsInteractiveDismiss(whenFullScreen: false)   // on after landing
            sheet._setShouldDismiss(whenTappedOutside: true)
            // Apple: 0.5 * WindowProperties.miniPlayerContainerSize.height (a capsule).
            let h = miniPlayerFrame.isNull ? 0 : miniPlayerFrame.height
            sheet._setCornerRadius(forPresentationAndDismissal: h * 0.5)
        }
        // Apple's sheet surface for the open (MediaCoreUI 0x1ce1b6a6c, mode 0): sheet
        // backgrounds clear, and a companion view at index 0 with flexible glass that
        // resizes with the presented view, so the glass itself grows from the mini player.
        container.sheetPresentationController?._setLargeBackground(UIColor.clear)
        container.sheetPresentationController?._setNonLargeBackground(UIColor.clear)
        let glass = _UIViewGlass(variant: 0, smoothness: 6)
        glass.setFlexible(true)
        glass.setAdaptiveStyle(window.traitCollection.userInterfaceStyle)
        let companion = UIView(frame: container.view.bounds)
        companion.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        companion.isUserInteractionEnabled = false
        companion._setBackground(glass)
        container.view.insertSubview(companion, at: 0)

        presented = container
        companionGlass = companion
        top.present(container, animated: true) { [weak self] in self?.landed(container) }
    }

    // MediaCoreUI MiniPlayerContainer.hidesBackground (0x1ce1baa98 / 0x1ce1ba970): while Now
    // Playing is up the accessory's own glass is stashed and removed (one glass on screen),
    // restored when the collapse ends.
    private weak var accessoryBackgroundView: UIView?
    private var stashedAccessoryBackground: Any?

    /// The view holding the glass is UIKitTabBarBottomAccessory (above the slot).
    func hideAccessoryBackground() {
        guard accessoryBackgroundView == nil else { return }
        var v = miniPlayerView?.superview
        while let view = v, !(view is UIWindow) {
            if view.responds(to: NSSelectorFromString("_background")), let bg = view._background() {
                stashedAccessoryBackground = bg
                accessoryBackgroundView = view
                view._setBackground(nil)
                return
            }
            v = view.superview
        }
    }

    func restoreAccessoryBackground() {
        accessoryBackgroundView?._setBackground(stashedAccessoryBackground)
        accessoryBackgroundView = nil
        stashedAccessoryBackground = nil
    }

    private weak var companionGlass: UIView?

    /// MediaCoreUI's present completion (0x1ce1b6ea8): phase expanded, companion glass removed,
    /// sheet backgrounds back to UIKit's default, swipe-to-dismiss on, style full screen.
    private func landed(_ host: UIViewController) {
        morph.phase = .expanded
        companionGlass?.removeFromSuperview()
        let sheet = host.sheetPresentationController
        sheet?._setNonLargeBackground(nil)
        sheet?._setLargeBackground(nil)
        sheet?._setAllowsInteractiveDismiss(whenFullScreen: true)
        if morph.style != .fullScreen { morph.style = .fullScreen }
    }

    /// Mode 1 of MediaCoreUI 0x1ce1b6a6c: for the collapse the sheet's OWN background is the
    /// glass, so the shrinking sheet is glass all the way into the mini player.
    private func useSheetGlass(_ vc: UIViewController) {
        guard let sheet = vc.sheetPresentationController else { return }
        let glass = _UIViewGlass(variant: 0, smoothness: 6)
        glass.setFlexible(true)
        glass.setAdaptiveStyle(vc.traitCollection.userInterfaceStyle)
        sheet._setLargeBackground(glass)
        sheet._setNonLargeBackground(glass)
    }

    /// Tap / grabber / onDismiss: MediaCoreUI "triggering collapse" -> dismiss.
    func collapse() {
        guard let vc = presented else { return }
        morph.phase = .collapsing
        useSheetGlass(vc)
        vc.dismiss(animated: true)
    }

    // Swipe down (MediaCoreUI 0x1ce1b74d0 / 0x1ce1b782c): dismissingInteractively while the
    // finger drives the sheet; on release collapsing (+ sheet glass) or, if cancelled,
    // expandingAfterCancelledDismissal then expanded again.
    func presentationControllerWillDismiss(_ pc: UIPresentationController) {
        morph.phase = .dismissingInteractively
        guard let coordinator = pc.presentedViewController.transitionCoordinator else { return }
        coordinator.notifyWhenInteractionChanges { [weak self] ctx in
            guard let self, !ctx.isInteractive else { return }
            if ctx.isCancelled {
                self.morph.phase = .expandingAfterCancelledDismissal
                self.host?.safeAreaRegions = .all
            } else {
                self.dropSafeArea()
                self.morph.phase = .collapsing
                self.useSheetGlass(pc.presentedViewController)
            }
        }
        coordinator.animate(alongsideTransition: nil) { [weak self] ctx in
            if ctx.isCancelled { self?.morph.phase = .expanded }
        }
    }

    func presentationControllerDidDismiss(_ pc: UIPresentationController) { finishCollapse() }

    /// Collapse ended (0x1ce1b9694): the host back into the accessory, .mini/.collapsed.
    /// Reached from the animator completion and the swipe path; the second call is a no-op.
    func finishCollapse() {
        morph.phase = .collapsed
        morph.style = .mini
        if let host, let slot { move(host, into: slot) }
        restoreAccessoryBackground()
    }

    func animationController(forPresented presented: UIViewController, presenting: UIViewController,
                             source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        let a = NowPlayingAnimationController()
        a.sourceFrame = miniPlayerFrame
        a.morph = morph
        return a
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        let a = NowPlayingAnimationController()
        a.isReversed = true
        a.sourceFrame = miniPlayerFrame
        a.morph = morph
        return a
    }
}

/// The tab accessory's content: the slot the ONE Now Playing hosting controller lives in while
/// collapsed (Apple: CollapsedTabAccessoryViewController). Its window frame is the sourceFrame.
struct MiniPlayerSlot: UIViewControllerRepresentable {
    let player: PlaybackCoordinator
    let skipGate: LNPopupSkipGate

    func makeUIViewController(context: Context) -> MiniPlayerSlotController {
        let vc = MiniPlayerSlotController()
        NativeNowPlayingPresenter.shared.installSlot(vc, player: player, skipGate: skipGate)
        return vc
    }
    func updateUIViewController(_ vc: MiniPlayerSlotController, context: Context) {}
}

final class MiniPlayerSlotController: UIViewController {
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let morph = NativeNowPlayingPresenter.shared.morph
        let h = view.bounds.height
        if morph.phase == .collapsed, h > 0, morph.miniHeight != h { morph.miniHeight = h }
    }
}
