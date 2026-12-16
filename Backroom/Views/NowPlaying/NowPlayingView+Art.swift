import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    var queueArtShift: CGSize { NowPlayingPlacement.queueArtShift(artRest: artRest, headerSlot: queueArtSlot) }
    var fullBleedActive: Bool {
        tallCoverURL != nil && modSettings.animatedCovers && !isLandscapeNP && videoPlayer == nil
    }

    /// Push the art slot's REAL on-screen visual box to the morph endpoint.
    ///
    /// The SIZE is published separately (`npArtSide`) and immediately, because
    /// it depends only on isPlaying/showQueue — the play-zoom is a
    /// `scaleEffect`, which never changes layout, so `onGeometryChange` cannot
    /// be relied on to observe it (pixel-proven: the old flow flew the first
    /// open to the stale paused 249.33 box and only corrected itself after the
    /// flight had already handed off). This geometry path still refines the
    /// CENTRE, and owns the queue case (which moves the art to another slot).
    func publishArtEndpoint() {
        // Landscape rescales the art (artScaleFactor) — the endpoint is the
        // VISUAL box, so the factor applies here too, not just on screen.
        let fit = artScaleFactor
        PopupTransitionProgress.shared.npArtSide =
            showQueue ? nil : (isPlaying ? 342.0 * fit : 249.33 * fit)
        let f = lastArtFrame
        guard f.width > 50 else { return }
        let floorSide: CGFloat = (isPlaying && !showQueue) ? 342.0 * fit : 0
        let side = max(f.width, f.height, floorSide) * fit
        let visual = CGRect(x: f.midX - side / 2,
                            y: f.midY - side / 2,
                            width: side,
                            height: side)
        PopupTransitionProgress.shared.npArtFrame = visual
    }
    var nativeMorphActive: Bool { nativeMorph != nil && !isLandscapeNP }
    /// Landscape art size, snapped to whole points and height-referenced:
    /// playing art spans the middle column (title top → volume bottom =
    /// 390 − 2×32.67 = 324.66 → 325); paused keeps the 1.5× bump (270).
    /// Width follows the square. Portrait stays native.
    var artScaleFactor: CGFloat {
        guard isLandscapeNP else { return 1 }
        return isPlaying ? (325.0 / 342.0) : (270.0 / 249.33)
    }

    var artSlot: some View {
        Group {
            if let videoPlayer {
                // Music video: the frames live in the traced art slot, 16:9
                // inside the square, letterboxed on black (the video's own
                // `resizeAspect` fit — hence the black fill behind it, so
                // the bars are the video's and not the backdrop's).
                // `disabled` keeps the popup's own gestures (swipe to skip,
                // drag to dismiss) owning the touch area — same trick the
                // artist motion header uses.
                VideoPlayer(player: videoPlayer)
                    .disabled(true)
                    .frame(width: Design.NowPlaying.artSlotSide, height: Design.NowPlaying.artSlotSide)
                    .background(Color.black)
                    .picture(Design.NowPlaying.artSlotSide)
            } else if let artworkURL {
                ArtworkView(url: artworkURL, size: Design.NowPlaying.artSlotSide, dimmed: artworkDimmed,
                            drawnSide: Design.NowPlaying.artPlayingSide)
                    // The catalog's animated cover for the playing track's exact album
                    // (title + artist must match; fetched on first sight, then saved).
                    .animatedCover(album: tallCoverURL == nil && modSettings.animatedCovers ? currentTrack?.albumTitle : nil,
                                   artist: currentTrack?.coverArtist,
                                   side: Design.NowPlaying.artSlotSide,
                                   fetch: true,
                                   // Crossfade static -> animated as the player opens, back on close.
                                   // Always on once loaded: the flight mirrors this art (portal), so
                                   // the static -> animated crossfade is the flight's own thumb ->
                                   // art fade. Fading it here too made a second crossfade at the
                                   // landing. Frozen while dragged (`paused`).
                                   active: true,
                                   paused: transition.interactiveDragActive || coversAtRestClosed,
                                   nowPlaying: true,
                                   storeID: currentTrack?.appleStoreID)
                    .id(PictureAddress.identity(artworkURL))
                    .transition(.dissolve(reduceMotion: reduceMotion))
            } else {
                // Neutral placeholder via the shared view (nil URL) — a
                // single call, no inference load, never the debug asset.
                ArtworkView(url: nil, size: Design.NowPlaying.artSlotSide)
            }
        }
        .animation(.dissolve, value: PictureAddress.identity(artworkURL))
    }

    /// Native morph: the full layout's art slot at the art's VISUAL size (342 playing,
    /// 249.33 paused). Outside artFlight's scaleEffect so the frame is the real one.
    @ViewBuilder var nativeArtSource: some View {
        if let m = nativeMorph, nativeMorphActive {
            let side: CGFloat = isPlaying ? 342 : 249.33
            Color.clear.frame(width: side, height: side)
                .matchedGeometryEffect(id: NativeMorph.artID, in: m.namespace,
                                       isSource: m.state.style == .fullScreen)
        }
    }

    /// Native morph: THE artwork (animated cover included), following the active slot
    /// (mini player slot or `nativeArtSource`) like the reference app's ArtworkView (isSource: false).
    @ViewBuilder var nativeArtFollower: some View {
        if let m = nativeMorph, nativeMorphActive {
            // The reference app's ArtworkView order: Color.clear.overlay(art)...matchedGeometryEffect LAST,
            // so the whole art takes the slot's frame (effect first = art sized to the screen).
            Color.clear
                .overlay {
                    GeometryReader { g in
                        artSlot
                            .scaleEffect(g.size.width / 249.33)
                            .frame(width: g.size.width, height: g.size.height)
                    }
                }
                .shadow(color: .black.opacity(m.state.style == .fullScreen ? 0.4 : 0), radius: 30, y: 10)
                .matchedGeometryEffect(id: NativeMorph.artID, in: m.namespace, isSource: false)
                .allowsHitTesting(false)
        }
    }
}
