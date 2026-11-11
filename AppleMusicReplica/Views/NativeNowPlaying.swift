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

/// Step 1: the mini player as the tab bar's real bottom accessory (Apple: MediaCoreUI
/// `CollapsedTabAccessoryViewController` via `setBottomAccessory:animated:`). Layout follows
/// Apple's `MiniPlayerContentView`: HStack { artwork, titles, trailing buttons }.
struct NativeMiniPlayer: View {
    @ObservedObject var player: PlaybackCoordinator
    let artwork: UIImage?
    var onExpand: () -> Void = {}

    var body: some View {
        HStack(spacing: 10) {
            Image(uiImage: artwork ?? ArtworkLoader.barPlaceholder)
                .resizable()
                .aspectRatio(1, contentMode: .fill)
                .frame(width: 32, height: 32)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            VStack(alignment: .leading, spacing: 0) {
                Text(player.currentTrack?.title ?? "Not Playing")
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                if let artist = player.currentTrack?.artistName, !artist.isEmpty {
                    Text(artist).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { player.togglePlayPause() } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
            }
            Button { player.skipToNext() } label: {
                Image(systemName: "forward.fill")
            }
        }
        .buttonStyle(.plain)
        .font(.title3)
        .padding(.horizontal, 12)
        .contentShape(Rectangle())
        .background(MiniPlayerFrameProbe())
        .onTapGesture { onExpand() }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Mini Player")
    }
}

/// Installs `NativeMiniPlayer` as the tab bar's bottom accessory while `enabled`.
/// (`tabViewBottomAccessory(isEnabled:)` is iOS 26.1+; the app targets 26.0.)
struct NativeMiniPlayerAccessory: ViewModifier {
    let enabled: Bool
    @ObservedObject var player: PlaybackCoordinator
    let artwork: UIImage?
    var onExpand: () -> Void = {}

    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content.tabViewBottomAccessory(isEnabled: enabled) {
                NativeMiniPlayer(player: player, artwork: artwork, onExpand: onExpand)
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

    var body: some View {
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
final class NowPlayingAnimationController: _UISheetAnimationController {}

/// Presents Now Playing the way MediaCoreUI does (expand, 0x1ce1b61e8): a form sheet made
/// full screen with the private sheet flags, growing from the mini player.
@MainActor
final class NativeNowPlayingPresenter: NSObject, UIViewControllerTransitioningDelegate {
    static let shared = NativeNowPlayingPresenter()

    /// The mini player's view in the tab accessory (set by `MiniPlayerFrameProbe`).
    weak var miniPlayerView: UIView?
    private weak var presented: UIViewController?

    private var miniPlayerFrame: CGRect {
        guard let v = miniPlayerView, v.window != nil else { return .null }
        return v.convert(v.bounds, to: nil)
    }

    func expand(player: PlaybackCoordinator, skipGate: LNPopupSkipGate) {
        guard presented == nil,
              let window = miniPlayerView?.window ?? UIApplication.shared.connectedScenes
                .compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first,
              var top = window.rootViewController else { return }
        while let p = top.presentedViewController { top = p }

        let host = UIHostingController(rootView: NowPlayingScreen(
            player: player, isOpen: true, skipGate: skipGate,
            onDismiss: { [weak self] in self?.collapse() }))
        host.view.backgroundColor = .clear
        host.modalPresentationStyle = .formSheet
        host.transitioningDelegate = self
        if let sheet = host.sheetPresentationController {
            sheet._setWantsFullScreen(true)
            sheet._setAllowsInteractiveDismiss(whenFullScreen: false)   // on after landing
            sheet._setShouldDismiss(whenTappedOutside: true)
            // Apple: 0.5 * WindowProperties.miniPlayerContainerSize.height (a capsule).
            let h = miniPlayerFrame.isNull ? 0 : miniPlayerFrame.height
            sheet._setCornerRadius(forPresentationAndDismissal: h * 0.5)
        }
        presented = host
        top.present(host, animated: true) {
            host.sheetPresentationController?._setAllowsInteractiveDismiss(whenFullScreen: true)
        }
    }

    func collapse() { presented?.dismiss(animated: true) }

    func animationController(forPresented presented: UIViewController, presenting: UIViewController,
                             source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        let a = NowPlayingAnimationController()
        a.sourceFrame = miniPlayerFrame
        return a
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        let a = NowPlayingAnimationController()
        a.isReversed = true
        a.sourceFrame = miniPlayerFrame
        return a
    }
}

/// Reports the mini player's backing UIView to the presenter (its window frame is the
/// sheet's sourceFrame).
struct MiniPlayerFrameProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.isUserInteractionEnabled = false
        NativeNowPlayingPresenter.shared.miniPlayerView = v
        return v
    }
    func updateUIView(_ uiView: UIView, context: Context) {
        NativeNowPlayingPresenter.shared.miniPlayerView = uiView
    }
}
