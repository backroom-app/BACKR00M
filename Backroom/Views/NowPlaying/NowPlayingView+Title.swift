import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

extension NowPlayingView {
    /// The title column's fixed width (trace: x=32.67…273pt) — the clip
    /// window the swipe cards slide through.
    private static let textWindowWidth: CGFloat = SongComments.enabled ? 240.33 - SongCommentCountButton.width - 12 : 240.33
    /// Constant edge-to-edge gap between the current text and the incoming
    /// text while dragging (measured from real string widths, so short and
    /// long titles never overlap).
    private static let swipeTextGap: CGFloat = Design.NowPlaying.swipeTextGap

    /// Measured width of a rendered label (SF text metrics, the same font the
    /// MarqueeText rows use), so the drag cards are spaced by the VISIBLE
    /// text edges, not by fixed card boxes.
    private static func textWidth(_ string: String, size: CGFloat, weight: UIFont.Weight) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        return (string as NSString).size(withAttributes: [.font: font]).width
    }

    /// Incoming drag card overlay content, split out of `titleRow` (solver timeout).
    private var incomingCard: some View {
        Group {
                    if dragMode,
                       let dir = skipGate.dragDirection ?? skipGate.lastArmedDirection {
                        let live = dir == .next ? swipeNext : swipePrevious
                        if let next = commitInFlight ? commitPreview : live {
                                incomingTitleColumn(next: next)
                                // Rigid pair: trails current by exactly one
                                // window + gap on the drag side, so it peeks
                                // in WITH the finger and parks at 0 on commit.
                                // Window-clipped exactly like the base text
                                // (frame THEN clip THEN offset — offset last
                                // so the window travels with the card instead
                                // of centering it): long incoming titles can
                                // never paint over the star / 3-dot buttons.
                                .frame(width: Self.textWindowWidth, alignment: .leading)
                                .clipped()
                                .offset(x: oldSlide + (dir == .next ? Self.textWindowWidth + Self.swipeTextGap : -(Self.textWindowWidth + Self.swipeTextGap)))
                        }
                    }
        }
    }

    /// Title/star/3-dot row, split out of `body` (solver timeout).
    /// Base title/artist column, split out of `titleRow` (solver timeout).
    private var baseTitleColumn: some View {
                VStack(alignment: .leading, spacing: Design.NowPlaying.titleColumnSpacing) {
                    // BASE text — ALWAYS mounted, NEVER hidden. Touch-down used
                    // to swap in overlay copies, remounting MarqueeText and
                    // snapping mid-scroll long titles back to 0 (the "reset
                    // from the opposite direction"). Now the same instances
                    // ride the finger via offset; only the incoming card
                    // mounts/unmounts. Non-drag swaps (transport button /
                    // auto-next) animate via .id + .transition as before.
                    // The badge sits right after the text; a long title scrolls in what's left of the window.
                    let rating = currentShown?.rating ?? .plain
                    let explicit = rating != .plain
                    let titleWidth = Self.textWidth(shownTitle, size: 20, weight: .semibold).rounded(.up)
                    let badgedWindow = Self.textWindowWidth - 21.67
                    HStack(spacing: Design.NowPlaying.titleBadgeSpacing) {
                        MarqueeText(text: shownTitle, size: 20, weight: .semibold, color: .white,
                                    restInset: 32.67,
                                    visibleWidth: explicit ? min(titleWidth, badgedWindow) : Self.textWindowWidth,
                                    // A window hugging a short badged title must not fade its last letters.
                                    edgeFade: explicit && titleWidth <= badgedWindow ? 0 : 18,
                                    resetTrigger: isOpen)
                        if explicit {
                            ExplicitBadge.nowPlaying(letter: rating == .cleaned ? "C" : "E")
                                .padding(Design.Space.m)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    #if DEBUG
                                    cleanTrack = currentTrack
                                    #endif
                                }
                                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                                    skipGate.tapRects[.badge] = $0
                                }
                                .onDisappear { skipGate.tapRects[.badge] = nil }
                                .padding(-Design.NowPlaying.nowPlayingViewPadding)
                        }
                    }
                        .frame(height: Design.NowPlaying.titleRowHeight, alignment: .top)
                        // Onboarding: on the title, which is always visible (in tall-cover mode
                        // the square art is hidden, and the tip pointed at nothing near the top);
                        // anchored to the title's own width so the arrow hits its middle.
                        .overlay(alignment: .topLeading) {
                            Color.clear
                                .frame(width: min(titleWidth, Self.textWindowWidth), height: Design.NowPlaying.titleRowHeight)
                                .allowsHitTesting(false)
                                .anchoredTip(isOpen && !showQueue ? npTips.currentTip as? NowPlayingSwipeTip : nil, arrowEdge: .bottom)
                        }
                    // The reference app's secondary controls ADD a fixed brightness to whatever is behind them
                    // Additive (plusLighter), like every translucent Now Playing control.
                    let artistWidth = Self.textWidth(shownArtists, size: 19.85, weight: .regular)
                    // Always the SwiftUI marquee (additive like every other
                    // translucent control). The UIKit button's own label never
                    // rendered its plusL filter, so the artist alone stayed
                    // plain; the button is now only the tap target.
                    MarqueeText(text: shownArtists, size: 19.85, weight: .regular, color: .white.opacity(0.45),
                                restInset: 32.67, visibleWidth: Self.textWindowWidth, resetTrigger: isOpen)
                        .frame(height: Design.NowPlaying.artistRowHeight, alignment: .top)
                        .blendMode(.plusLighter)
                        // Tip anchored to the NAME's width (the marquee's frame is the whole
                        // 240pt window, so the arrow missed the middle of short names).
                        .overlay(alignment: .topLeading) {
                            Color.clear
                                .frame(width: min(artistWidth, Self.textWindowWidth), height: Design.NowPlaying.artistRowHeight)
                                .allowsHitTesting(false)
                                .anchoredTip(isOpen && !showQueue ? npTips.currentTip as? ArtistMenuTip : nil, arrowEdge: .top)
                        }
                        // Tap the artist: the reference app's Go to Album / Go to Artist menu. Covers the text only.
                        .overlay(alignment: .topLeading) {
                            TapMenuButton(children: artistMenuRows)
                                .frame(width: min(artistWidth, Self.textWindowWidth))
                                .simultaneousGesture(TapGesture().onEnded {
                                    ArtistMenuTip().invalidate(reason: .actionPerformed)
                                })
                                // The skip-swipe band covers this line; it lets taps here through.
                                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                                    skipGate.tapRects[.artist] = $0
                                }
                        }
                }
    }

    /// Incoming drag card column, split out of `titleRow` (solver timeout).
    private func incomingTitleColumn(next: SwipePreview) -> some View {
                                VStack(alignment: .leading, spacing: Design.NowPlaying.titleColumnSpacing) {
                                    let titleWidth = Self.textWidth(next.title, size: 20, weight: .semibold).rounded(.up)
                                    let badgedWindow = Self.textWindowWidth - 21.67
                                    let rating = next.shown?.rating ?? .plain
                                    HStack(spacing: Design.NowPlaying.titleBadgeSpacing) {
                                        MarqueeText(text: next.title, size: 20, weight: .semibold, color: .white,
                                                    restInset: 32.67,
                                                    visibleWidth: rating != .plain ? min(titleWidth, badgedWindow) : Self.textWindowWidth,
                                                    edgeFade: rating != .plain && titleWidth <= badgedWindow ? 0 : 18,
                                                    resetTrigger: isOpen)
                                        if rating != .plain {
                                            ExplicitBadge.nowPlaying(letter: rating == .cleaned ? "C" : "E")
                                        }
                                    }
                                            .frame(height: Design.NowPlaying.titleRowHeight, alignment: .top)
                                    MarqueeText(text: next.artists, size: 19.85, weight: .regular, color: .white.opacity(0.45),
                                                restInset: 32.67, visibleWidth: Self.textWindowWidth, resetTrigger: isOpen)
                                            .frame(height: Design.NowPlaying.artistRowHeight, alignment: .top)
                                            .blendMode(.plusLighter)
                                }
    }

    func titleRow(compact: Bool = false) -> some View {
            // gap art.bottom(387.67) -> song line-box top(474.66) = 87
            // BASELINE ANCHORING: trace text boxes end at the baseline (Frame 4 (2):
            // song 1436+46=1482px, artists 1510+44=1554px). Baseline is the only
            // string-independent anchor: descenders dangle below it, nothing moves.
            // song baseline 494pt, artists 518pt; SF ascent 0.9668em -> line-box
            // heights 23.555 / 22.377; line-box gap song->artists = 1.41
            HStack(alignment: .center, spacing: 0) {
                // Rendered from the MIRRORED strings: the params update the
                // instant the player advances, but the visible text only swaps
                // when performTextSwap() animates it (see .onChange below).
                // While the drag pan is live the block becomes TWO layers:
                // the current text rides the finger, and the incoming track's
                // text slips in from the committed side (half-in at the haptic
                // point, centered on commit). The trace text box IS a fixed
                // 240.33pt-wide column starting at x=32.67 (right edge 273pt),
                // so a clipped fixed-width frame is the exact trace geometry.
                // Flow layout (VStack) — no ZStack outside the bars.
                // Drag layers ride as an overlay on the base text.
                baseTitleColumn
                .id(shownTextKey)
                .transition(.opacity)
                .offset(x: dragMode ? oldSlide : 0)
                .frame(width: Self.textWindowWidth, alignment: .leading)
                // Incoming card: mounts once a direction arms (or stays through
                // a disarm via lastArmedDirection), trails the current block
                // by one window + gap on the DRAG side, parks at 0 on commit.
                // Unarmed micro-drags mount nothing — base simply stays put.
                // During the commit pose the card shows the FROZEN snapshot
                // (commitPreview), never live previews (see its declaration).
                .overlay(alignment: .leading) {
                    incomingCard
                }
                // Clip AFTER the overlay: both layers live inside the fixed
                // 240.33pt window. Clipping before it left the incoming card
                // unclipped, so swipe text drew past the window edge that the
                // auto-carousel (MarqueeText) respects.
                .clipped()
                Spacer(minLength: 0) // trace: text right edge 273pt, circles start 278pt -> 5pt gap
                titleActions
                .offset(y: 0.67) // circle centers 499pt vs text-block center 498.33pt
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                    skipGate.tapRects[.titleActions] = $0
                }
            }
            .padding(.leading, Design.NowPlaying.titleSide)
            .padding(.trailing, Design.NowPlaying.titleSide)
            .padding(.top, compact ? 0 : Design.NowPlaying.titleTop - Self.commentsTitleLift)
            // Queue open: the song/artist/2-dot row fades OUT with a short
            // 45pt upward drift — NOT a long linear slide. The reference app's
            // actual behavior (measured frame-by-frame from a 60fps recording): the
            // text slides up ~45pt total while fading to 0 over ~0.13s, and a
            // NEW compact copy fades in at the top (the overlay). The small
            // drift + crossfade at two positions is the "illusion of sliding
            // up" — the text never actually travels to the header.
            .opacity(showQueue ? 0 : 1)
            .offset(y: showQueue ? -45 : 0)
            .animation(.easeOut(duration: 0.10), value: showQueue)
            .allowsHitTesting(!showQueue)
    }
}
