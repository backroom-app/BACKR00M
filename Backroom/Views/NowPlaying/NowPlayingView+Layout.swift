import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    /// Portrait stack: the traced single column, verbatim.
    var portraitStack: some View {
        VStack(spacing: 0) {
            // drag bar box: 495,159 180x15 -> 60x5pt, top at y=53.
            dragBar
            artFlight
                .overlay { nativeArtSource }
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { artRest = $0 }
                .padding(.top, Design.NowPlaying.artTop - Self.commentsArtLift)

            titleRow()

            // gap artists line-box bottom(522.01) -> bar frame top(549) = 27
            // (bar slot = expanded capsule 342x17; the collapsed 7pt capsule
            //  grows centered in the slot: visual top 554 = trace 1662/3)
            // During a scrub the bar follows the finger smoothly (no grid
            // snapping of the knob); on release it animates to the snapped
            // whole-second position and the player seeks there.
            // Playback scrubber + time labels. This is the ONLY part of the
            // screen that reads the playback clock, so the 0.2s tick redraws
            // just this row instead of the whole popup.
            PlaybackBarRow(clock: clock, duration: duration,
                           isPlaying: isPlaying, onScrub: onScrub,
                           onLiveScrub: onLiveScrub,
                           audioFileURL: backdropAudioURL,
                           songKey: incomingKey,
                           showsComments: SongComments.enabled,
                           hidesCommentBubble: showQueue,
                           onOpenComment: openComment)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(Self.space)).minY } action: {
                paneBottom = NowPlayingPlacement.paneBottom(barRowTop: $0)
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { barRowWidth = $0 }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { skipGate.scrubberTop = $0 }
            .opacity(barFade)
            .overlay { incomingBar }
            .offset(x: barSlide)
            .padding(.top, commentsOpen ? Self.commentsOpenDrop : 0)
            .padding(.top, lyricsOpen ? lyricsDrop : 0)
            .animation(.spring(response: 0.3, dampingFraction: 0.85), value: commentsOpen)
            .animation(.spring(response: 0.3, dampingFraction: 0.85), value: lyricsOpen)

            // gap times line-box bottom(585.86) -> play box top(630) = 44.14
            // transport boxes: backward 205,1908 119x68 | play 543,1890 95x107 | forward 846,1908 119x68
            // box gaps: 73 / 69.33; backward+forward centers sit 0.5pt above play center
            transportRow()
                .padding(.top, commentsOpen ? 0 : Self.commentsBubbleRoom)
                .animation(.spring(response: 0.3, dampingFraction: 0.85), value: commentsOpen)

            // gap transport.bottom(665.67) -> volume row top(723.83) = 58.17
            // speaker1 box 105,2180 25x37 | bar frame 278.67x17.33 (collapsed capsule 265.3x7
            // centered -> visual top 729 = trace 2187/3) | speaker2 box 1009,2178 55x41
            // frame gaps: speaker1->bar 8, bar->speaker2 6.33 (capsule margins included)
            volumeRow()
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { volumeRowHeight = $0 }
                .opacity(commentsOpen || lyricsOpen ? 0 : 1)
                .allowsHitTesting(!(commentsOpen || lyricsOpen))
                .animation(.easeOut(duration: 0.2), value: commentsOpen || lyricsOpen)
                .padding(.bottom, lyricsOpen ? -lyricsDrop : 0)
                .animation(.spring(response: 0.3, dampingFraction: 0.85), value: lyricsOpen)

            // gap volume row bottom(741.17) -> bottom row glyph top(766.33) = 25.17
            // Lyrics 209,2299 67x63 | share 555,2301 61x60 | list 896,2308 62x45
            // FIX(np-row): trace box gaps 93/93.33 are ink gaps; our 44pt hit
            // frames inflate them, so uniform spacing can't match. Measured ink
            // centres 80.7/195/308.7 -> explicit gaps 81.1 + 70.0, row shifted
            // right 5.3 via leading 10.6 so left ink lands at 69.7.
            bottomRow()
                .opacity(commentsOpen ? 0 : 1)
                .allowsHitTesting(!commentsOpen)
                .animation(.easeOut(duration: 0.2), value: commentsOpen)

            Spacer(minLength: 0)
        }
    }

    /// Landscape Now Playing: the portrait column rotated — art left
    /// (vertically centered, carrying its own swipe-skip band), everything
    /// else right. The queue/airplay/lyrics rail is hidden here for now
    /// (portrait keeps the bottom row, where the three buttons still fit).
    /// No drag bar (portrait keeps it): it pushed the art off-center.
    /// Queue state has no landscape mapping and keeps the portrait stack.
    var landscapeStack: some View {
        HStack(spacing: 0) {
            // Box 1 — art, vertically centered in its half.
            artFlight
                .overlay {
                    // The swipe-skip landmark, art-local: the body-level
                    // 552pt portrait band covers the whole landscape screen
                    // and ate every tap, so it stays portrait-only.
                    SkipSwipeAnchor(gate: skipGate,
                                    canSkipNext: swipeNext != nil || repeatOne,
                                    canSkipPrevious: currentTrack != nil)
                        // Matches the largest landscape art visual (playing
                        // 325pt) so swipe-on-art works in both states.
                        .frame(width: Design.NowPlaying.landscapeArtSide, height: Design.NowPlaying.landscapeArtSide)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Box 2 — everything else. The portrait title box's side
            // margin (32.67) becomes the top/bottom margin here, and the
            // rows share the remaining height evenly — the old compact
            // paddings left transport glued to the volume bar.
            VStack(spacing: 0) {
                titleRow(compact: true)
                Spacer(minLength: 0)
                PlaybackBarRow(clock: clock, duration: duration,
                               isPlaying: isPlaying, onScrub: onScrub,
                               onLiveScrub: onLiveScrub,
                               audioFileURL: backdropAudioURL,
                               songKey: incomingKey)
                Spacer(minLength: 0)
                transportRow(compact: true)
                    // FIX(np-landscape-centering): PlaybackBarRow's frame
                    // carries the time labels (14.133pt line box) plus the
                    // 5.73pt bar→times gap BELOW the scrubber, so with equal
                    // spacers the transport centred on the time-text midpoint
                    // instead of the bar's — portrait's 44.14/58.37 gaps
                    // encode this same compensation implicitly. Mirror that
                    // band under the row (14.133 + 5.73 − 5.17 volume-slot
                    // margin) so bar↔transport equals transport↔volume.
                    .padding(.bottom, Design.NowPlaying.landscapeBarBottom)
                Spacer(minLength: 0)
                volumeRow(compact: true)
            }
            .padding(.top, Design.NowPlaying.landscapeColumnPad)
            .padding(.bottom, Design.NowPlaying.landscapeColumnPad)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, Design.Space.xxxl)
    }

    /// The tall cover: behind the UI, above the backdrop. Full-screen it fades into the backdrop at
    /// its bottom edge; with the queue/lyrics open it shrinks onto the (invisible) square slot's frame.
    private static var statusBand: CGFloat {
        (UIApplication.shared.appKeyWindow?.safeAreaInsets.top ?? 0) + Design.Space.xxxl
    }

    @ViewBuilder var tallCoverLayer: some View {
        if fullBleedActive, let tallCoverURL {
            GeometryReader { geo in
                let origin = geo.frame(in: .global).origin
                let r = showQueue
                    ? lastArtFrame.offsetBy(dx: -origin.x, dy: -origin.y)
                    : CGRect(x: 0, y: 0, width: geo.size.width, height: geo.size.width / 0.75)
                FrameVideoView(url: tallCoverURL, paused: transition.interactiveDragActive || coversAtRestClosed,
                               nowPlaying: true)
                    .frame(width: r.width, height: r.height)
                    .clipped()
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [.black.opacity(0.45), .clear], startPoint: .top, endPoint: .bottom)
                            .frame(height: Self.statusBand)
                            .opacity(showQueue ? 0 : 1)
                    }
                    // The fade dissolves as it shrinks (a solid layer's opacity animates, stops don't).
                    .mask {
                        ZStack {
                            LinearGradient(stops: [.init(color: .black, location: 0.8),
                                                   .init(color: .clear, location: 1)],
                                           startPoint: .top, endPoint: .bottom)
                            Color.black.opacity(showQueue ? 1 : 0)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: showQueue ? Picture.corner(r.width) : 0, style: .continuous))
                    .offset(x: r.minX, y: r.minY)
                    .opacity(showQueue && queueCollapsed || tallExiting ? 0 : 1)
                    // New identity per video (its player is @StateObject: without this the next
                    // album kept the previous cover), so a song change crossfades old -> new.
                    .id(tallCoverURL)
                    .transition(.opacity)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(.easeOut(duration: 0.22), value: queueCollapsed)
            .animation(.spring(response: 0.3, dampingFraction: 0.85), value: showQueue)
            .transition(.opacity)
        }
    }
}
