import SwiftUI
import UIKit
import AVKit

// Rebuilt from the Frame 4 box trace (~/Downloads/Frame 4.svg), 1170x2532 px @3x = 390x844 pt.
// Every element is framed at its trace box (px / 3), and every vertical gap is the exact
// distance between adjacent bounding boxes. Texts sit in fixed glyph-box-height frames
// (centered line box), so paddings are true box-to-box gaps, not guesses.

struct NowPlayingView: View {
    let song: Song
    let artists: String
    /// Real cover art (local file URL or catalog URL); nil = bundled asset.
    var artworkURL: URL? = nil
    /// Local audio file of the playing track — powers the backdrop's decoded
    /// audio pulse (real band-energy envelope, sampled at the playhead).
    var audioFileURL: URL? = nil
    /// Live backend state + controls (PlaybackCoordinator) — the traced
    /// screen no longer owns an ObservableObject.
    @Binding var isPlaying: Bool
    var onTogglePlay: () -> Void = {}
    var onNext: () -> Void = {}
    var onPrevious: () -> Void = {}
    /// Called when a downward drag on the artwork passes the dismissal
    /// threshold (the high-priority skip gesture owns the touch, so the
    /// popup's own pan can't drive the close from the art area).
    var onDismiss: () -> Void = {}
    /// Shared gate with the UIKit skip pan installed on the popup content
    /// view (LNPopupSkipInstaller): flips off while the queue is open so the
    /// queue list owns its own scrolling.
    var skipGate = LNPopupSkipGate()
    /// Previews for the deterministic drag-swap (from ContentView's queue).
    /// nil = that direction can't skip right now (never arms, springs back).
    var swipeNext: SwipePreview? = nil
    var swipePrevious: SwipePreview? = nil
    /// Backend id of the current song — drives the favorite (star) state.
    var songID: String? = nil
    /// The full backend item behind this screen (when playing a real track) —
    /// powers "Add to Playlist…" in the 3-dot menu.
    var currentTrack: MediaItem? = nil
    /// Live playback position / length (updated by the player's tick).
    var currentTime: TimeInterval = 0
    /// Local audio file behind the playing track (nil for catalog/module).
    var backdropAudioURL: URL? {
        if case .localFile(let url) = currentTrack?.source { return url }
        return nil
    }
    var duration: TimeInterval = 0
    /// Called when the user releases a scrub — receives the whole-second
    /// (snapped) target time so the player lands on the 1-second grid.
    var onScrub: (TimeInterval) -> Void = { _ in }
    /// 0...1 volume; setting applies to the real device volume.
    var volumeProgress: Binding<CGFloat> = .constant(0.5)
    let isOpen: Bool // drives marquee reset: bumping restarts the 4s rest delay
    /// Whether repeat-one is on: with it, any committed swipe replays the
    /// current track, so the text must glide home instead of flipping.
    /// (Plain Bool on purpose — keeps engine types out of the view.
    /// `var`, not `let`: Swift drops defaulted lets from memberwise init.)
    var repeatOne: Bool = false
    /// Upcoming queue entries (after the current track) — the Continue
    /// Playing list in the queue state.
    var upNext: [MediaItem] = []
    /// Source label under "Continue Playing" ("From 16*29", …).
    var queueSourceLabel: String? = nil
    /// Called with a tapped up-next row's index (into `upNext`).
    var onPlayUpNext: (Int) -> Void = { _ in }
    /// Recently listened tracks (queue History mode), newest first.
    var history: [PlayHistoryEntry] = []
    /// History header "Clear".
    var onClearHistory: () -> Void = {}
    /// Tap a History row → play that track.
    var onPlayHistory: (MediaItem) -> Void = { _ in }

    @ObservedObject private var favorites = FavoritesStore.shared
    @State private var pendingAdd: PendingPlaylistAdd?
    /// Scrubbing position in seconds while the finger is down; nil = live.
    @State private var scrub: TimeInterval?
    @State private var playExpanded = false
    @State private var volExpanded = false
    @State private var showQueue = false
    /// Lyrics display state.
    @State private var showLyrics = false
    @State private var lyricsText: String = ""
    /// Live text from the skip-pan installer (LNPopupSkipGate.diag) — shown
    /// in a tiny on-screen banner while we dial the gesture in.
    @State private var skipDiag = ""
    /// Queue list scrolled down: the compact header (incl. the album art that
    /// lives here) hides so more rows fit. Owned here so the art reacts.
    @State private var queueCollapsed = false
    /// True while a finger is down on a bar (a pending glide-to-grid release
    /// is cancelled if the user grabs the bar again before it settles).
    @State private var isScrubbing = false
    /// Where a bar drag began: progress + touch x captured on the FIRST change.
    /// The finger then only nudges the EXISTING position by its delta, so a
    /// tap or a stray landing never teleports the knob to the touch point (a
    /// fat-finger grab next to the knob no longer spikes the volume or scrubs
    /// deep into the song). Shared by both bars; only one drag can be live at
    /// a time, and it is cleared on end.
    @State private var dragStartProgress: CGFloat?
    @State private var dragStartX: CGFloat = 0
    // ---- text swap state (art swipes / track changes) ----
    // The cover art stays put on a swipe; only the title/artist lines animate,
    // mirroring how the floating popup bar swaps its text. The params change
    // the moment the player advances, so the visible text is mirrored here and
    // swapped inside a withAnimation when the incoming track actually lands.
    @State private var shownTitle = ""
    @State private var shownArtists = ""
    /// Which edge the INCOMING text slides in from (nil = plain crossfade,
    /// used for button/auto track changes).
    @State private var swapEdge: Edge?
    // ---- deterministic drag render state (skip pan) ----
    /// Current (shown) text layer's offset while the finger drags — rides
    /// the finger, rubber-banded past ~200pt.
    @State private var oldSlide: CGFloat = 0
    /// Incoming text layer's offset — fully out until armed, half-in at the
    /// haptic point, centered at 2x the arm distance.
    @State private var newSlide: CGFloat = 0
    /// Frozen preview for the commit pose: the card MUST NOT read live
    /// previews — advance() moves queuePosition synchronously at release,
    /// so live previews recompute to next-next and the parked card shows a
    /// song 2 ahead, then "corrects" at landing. Snapshot at commit instead.
    @State private var commitPreview: SwipePreview? = nil
    /// True once a commit fires until the settle finishes and gate resets.
    @State private var commitInFlight = false
    /// True while a cancelled release GLIDES home (keeps the drag layers
    /// mounted so the spring actually slides; without it the branch swap
    /// crossfades the text instead).
    @State private var retreating = false

    /// Drag layers replace the crossfade block while any drag activity lives.
    private var dragMode: Bool {
        skipGate.dragging || skipGate.dragDirection != nil || commitInFlight || retreating
    }

    /// Unique id of the text the player is telling us to show (drives the
    /// swap when it changes).
    private var incomingKey: String {
        songID ?? "\(song.title)|\(artists)"
    }

    /// Identity of the text currently rendered — bumping it inside an
    /// animation is what triggers the crossfade/slide.
    private var shownTextKey: String {
        "\(shownTitle)|\(shownArtists)"
    }

    private var textTransition: AnyTransition {
        if let edge = swapEdge {
            return .asymmetric(
                insertion: .move(edge: edge).combined(with: .opacity),
                removal: .move(edge: edge == .trailing ? .leading : .trailing).combined(with: .opacity)
            )
        }
        return .opacity
    }

    private var songFavorited: Bool {
        guard let songID else { return false }
        return favorites.isFavorite(songID: songID)
    }

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)
    /// The title column's fixed width (trace: x=32.67…273pt) — the clip
    /// window the swipe cards slide through.
    private static let textWindowWidth: CGFloat = 240.33
    /// Constant edge-to-edge gap between the current text and the incoming
    /// text while dragging (measured from real string widths, so short and
    /// long titles never overlap).
    private static let swipeTextGap: CGFloat = 18

    /// Measured width of a rendered label (SF text metrics, the same font the
    /// MarqueeText rows use), so the drag cards are spaced by the VISIBLE
    /// text edges, not by fixed card boxes.
    private static func textWidth(_ string: String, size: CGFloat, weight: UIFont.Weight) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        return (string as NSString).size(withAttributes: [.font: font]).width
    }
    /// Fill overhang (pt): the white fill is kept a hair TALLER and longer on
    /// the LEFT than the background capsule so hairline anti-aliasing seams
    /// can never show the grey track behind it while the bar springs between
    /// expanded and collapsed on release. The capsule mask clips the overhang
    /// back to the track silhouette, and the moving (right) edge stays exactly
    /// at `w * progress` so the knob still reads correctly.
    private static let barFillOverhang: CGFloat = 1.5

    var body: some View {
        VStack(spacing: 0) {
            // drag bar box: 495,159 180x15 -> 60x5pt, top at y=53
            // (gone in the queue state — Frame 3 traces no grabber)
            RoundedRectangle(cornerRadius: 2.5)
                .fill(.white.opacity(0.8))
                .frame(width: 60, height: 5)
                .padding(.top, 53)
                .opacity(showQueue ? 0 : 1)

            // gap dragBar.bottom(58) -> art.top(138.33) = 80.33
            // album art box: 211,415 748x748 -> 249.33pt; playing expands to 342pt (visual only)
            // ROUND 45U: the ambient artwork bleed is REMOVED.
            //
            // 45P added a blurred, scaled copy of the cover behind the art at
            // 1.16/26/0.9 — first-cut constants, never fitted. 45T tried to
            // calibrate it and got a null: the blurred-scaled-COPY model does
            // not explain the band (RMS 39.9 vs 40.9 for a flat field).
            //
            // The argument for removing it rather than retuning it: the layer
            // was never decoded from Apple's binary. gs4/backgroundLayer have
            // no artwork texture and no UI-layer bleed term, so the only
            // evidence for it was a band diff that 45T showed the field model
            // cannot separate from its own residual. On device it read as the
            // cover's own white/amber shapes showing through as blobs.
            //
            // If a bleed is ever wanted again it needs a captured reference,
            // not a guess — see GOAL.md ROUND 45T for the blocked measurement.
            Group {
                if let artworkURL {
                    ArtworkView(url: artworkURL, size: 249.33)
                } else {
                    Image("CoverArt")
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 249.33, height: 249.33)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .shadow(color: .black.opacity(0.4), radius: 30, y: 10)
                // ONE scaleEffect only: nested scale effects multiply — with the
                // play-zoom (342/249.33) stacked on the queue shrink (72/249.33)
                // the art rendered ~99pt wide in queue state and overlapped the
                // header text.
                .scaleEffect(showQueue
                             ? 72.0 / 249.33
                             : (isPlaying ? 342.0 / 249.33 : 1))
                .animation(spring, value: isPlaying)
                // Queue state: the big art shrinks to 72pt and flies up-left into
                // the compact header slot (32..104 x, 79..151 y). Layout slot is
                // reserved so nothing below ever moves. Centers: big (195, 263),
                // header (68, 115) -> offset (-127, -148).
                .offset(x: showQueue ? -127 : 0, y: showQueue ? -148 : 0)
                // Scroll-collapse (IMG_2457): once the queue list scrolls down,
                // the compact header — including the flying album art — folds
                // away so the pills rise to the top and more rows show. The
                // art fades + slides up out of the way with the header.
                .opacity(showQueue && queueCollapsed ? 0 : 1)
                .offset(y: showQueue && queueCollapsed ? -72 : 0)
                .animation(.easeOut(duration: 0.15), value: queueCollapsed)
                // SILKY ART FLIGHT: a fast spring carries the art into the
                // header slot — gentle acceleration off the tap, and no hard
                // stop at the landing (the old linear glide snapped to rest).
                // Settles ~0.26s, matching the measured Apple recording
                // ("t=0.26 art settles"). Damping 0.85 keeps any overshoot
                // under a pixel, so the art never visibly crosses the header
                // text. Scale + translation share ONE curve, so the cover
                // stays glued to the straight path between its big and
                // compact slots at every frame.
                .animation(.spring(response: 0.3, dampingFraction: 0.85), value: showQueue)
                // NOTE: the swipe-to-skip gesture no longer lives here. It
                // moved UP to a full-width layer spanning everything above the
                // song title (see `swipeToSkipLayer`), so a swipe anywhere in
                // that region skips — not just a tiny window over the art.
                .popupTransitionTarget()
                .padding(.top, 80.33)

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
                VStack(alignment: .leading, spacing: 1.41) {
                    // BASE text — ALWAYS mounted, NEVER hidden. Touch-down used
                    // to swap in overlay copies, remounting MarqueeText and
                    // snapping mid-scroll long titles back to 0 (the "reset
                    // from the opposite direction"). Now the same instances
                    // ride the finger via offset; only the incoming card
                    // mounts/unmounts. Non-drag swaps (transport button /
                    // auto-next) animate via .id + .transition as before.
                    MarqueeText(text: shownTitle, size: 20, weight: .semibold, color: .white,
                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                        .frame(height: 23.555, alignment: .top)
                    MarqueeText(text: shownArtists, size: 19, weight: .regular, color: .white.opacity(0.6),
                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                        .frame(height: 22.377, alignment: .top)
                }
                .id(shownTextKey)
                .transition(textTransition)
                .offset(x: dragMode ? oldSlide : 0)
                .frame(width: Self.textWindowWidth, alignment: .leading)
                .clipped()
                // Incoming card: mounts once a direction arms (or stays through
                // a disarm via lastArmedDirection), trails the current block
                // by one window + gap on the DRAG side, parks at 0 on commit.
                // Unarmed micro-drags mount nothing — base simply stays put.
                // During the commit pose the card shows the FROZEN snapshot
                // (commitPreview), never live previews (see its declaration).
                .overlay(alignment: .leading) {
                    if dragMode,
                       let dir = skipGate.dragDirection ?? skipGate.lastArmedDirection {
                        let live = dir == .next ? swipeNext : swipePrevious
                        if let next = commitInFlight ? commitPreview : live {
                                VStack(alignment: .leading, spacing: 1.41) {
                                    MarqueeText(text: next.title, size: 20, weight: .semibold, color: .white,
                                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                                            .frame(height: 23.555, alignment: .top)
                                    MarqueeText(text: next.artists, size: 19, weight: .regular, color: .white.opacity(0.6),
                                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                                            .frame(height: 22.377, alignment: .top)
                                }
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
                Spacer(minLength: 0) // trace: text right edge 273pt, circles start 278pt -> 5pt gap
                HStack(spacing: 16) {
                    // Favorite star for the CURRENT song (per-track, persisted).
                    Button {
                        if let songID { favorites.toggle(songID: songID) }
                    } label: {
                        Image(systemName: songFavorited ? "star.fill" : "star")
                            .font(.system(size: 17.5))
                            .foregroundStyle(.white)
                            // FIX(star-center): the SF star glyph carries
                            // extra whitespace below its optical center —
                            // nudge up so it reads centered in the circle.
                            .offset(y: -0.75)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(.white.opacity(0.1)))
                    }
                    .buttonStyle(.plain)
                    .disabled(songID == nil)
                    // 3-dot circle: TAP opens a context-menu-style list with
                // Favorite/Unfavorite and Add to Playlist for the current song.
                Menu {
                    if songFavorited {
                        Button(role: .destructive) {
                            if let songID { favorites.toggle(songID: songID) }
                        } label: {
                            Label("Unfavorite", systemImage: "star.slash")
                        }
                    } else {
                        Button {
                            if let songID { favorites.toggle(songID: songID) }
                        } label: {
                            Label("Favorite", systemImage: "star")
                        }
                    }
                    if let track = currentTrack {
                        Button {
                            pendingAdd = PendingPlaylistAdd(items: [track])
                        } label: {
                            Label("Add to Playlist…", systemImage: "text.badge.plus")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 17.9))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(.white.opacity(0.1)))
                }
                .disabled(songID == nil)
                }
                .offset(y: 0.67) // circle centers 499pt vs text-block center 498.33pt
            }
            .padding(.leading, 32.67)
            .padding(.trailing, 32)
            .padding(.top, 87)
            // Queue open: the song/artist/2-dot row fades OUT with a short
            // 45pt upward drift — NOT a long linear slide. Apple's actual
            // behavior (measured frame-by-frame from a 60fps recording): the
            // text slides up ~45pt total while fading to 0 over ~0.13s, and a
            // NEW compact copy fades in at the top (the overlay). The small
            // drift + crossfade at two positions is the "illusion of sliding
            // up" — the text never actually travels to the header.
            .opacity(showQueue ? 0 : 1)
            .offset(y: showQueue ? -45 : 0)
            .animation(.easeOut(duration: 0.10), value: showQueue)
            .allowsHitTesting(!showQueue)

            // gap artists line-box bottom(522.01) -> bar frame top(549) = 27
            // (bar slot = expanded capsule 342x17; the collapsed 7pt capsule
            //  grows centered in the slot: visual top 554 = trace 1662/3)
            // During a scrub the bar follows the finger smoothly (no grid
            // snapping of the knob); on release it animates to the snapped
            // whole-second position and the player seeks there.
            bar(
                progress: Binding(
                    get: { playFraction },
                    set: { scrub = Double($0) * duration }
                ),
                expanded: $playExpanded,
                width: 326,
                expandedWidth: 342,
                commit: { fraction in commitScrub(fraction: fraction) },
                scrubActive: Binding(
                    get: { isScrubbing },
                    set: { isScrubbing = $0 }
                )
            )
            .padding(.top, 27)

            // gap bar slot bottom(566) -> times line-box top(571.73) = 5.73;
            // the capsule grows centered (all directions) inside its fixed
            // slot while the times shift down 4.27 visually on expand, so
            // the ink gap holds ~13.6 in both states (trace: ink top 579).
            // digits have no descenders: trace box bottom (1750px) IS the baseline ->
            // times baseline 583.33pt; line box = ascent 11.602 + descent 2.531 = 14.133pt tall
            // Times row shares the bar's EXACT width (326 <-> 342, same spring,
            // same flip) and centers like the bar — its outer edges stay glued
            // to the bar's ends through the whole expansion. The old separate
            // leading/trailing padding animation covered a slightly different
            // distance than the bar's half-growth, which read as the text
            // sliding outward BEFORE the bar moved. One width, one spring:
            // they can't run apart.
            HStack {
                // Times bloom OUTWARD + down (left label pinned top-trailing,
                // right label top-leading): the inner edges never move, so the
                // two labels can never grow toward each other and visually
                // collide mid-row (the old inward anchors did = the overlap).
                // Tops are pinned (anchor y 0 + frame alignment .top) so the
                // bar-to-text gap stays exactly 5.73 in both states — nothing
                // ever grows up into it.
                Text(clock(displayTime))
                    .font(.system(size: 12, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    // Digits NEVER animate on content change: identity content
                    // transition + tabular figures kill the old/new-number
                    // crossfade ghost (the ":5 / :2 / half-white 118"
                    // fragments) and the per-second layout jitter. Brightness
                    // rides the row's spring below, so it FADES to white on
                    // expand — no nil-animation blocker on the string (one of
                    // those muted the fade entirely).
                    .contentTransition(.identity)
                    .foregroundStyle(.white.opacity(playExpanded ? 1.0 : (isPlaying ? 0.65 : 0.35)))
                    // Trace "Expanded Playback Bar.svg" (1171x2534 @3x):
                    // "1:25" ink box h29px = 9.67pt; 9.67 / SF cap 0.696 =
                    // 13.5pt visual from the 12pt base => scale 1.125.
                    .scaleEffect(playExpanded ? 1.125 : 1, anchor: UnitPoint(x: 1, y: 0))
                    .frame(height: 14.133, alignment: .top)
                Spacer()
                Text("-\(clock(max(0, duration - displayTime)))")
                    .font(.system(size: 12, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .contentTransition(.identity)
                    .foregroundStyle(.white.opacity(playExpanded ? 1.0 : (isPlaying ? 0.65 : 0.35)))
                    .scaleEffect(playExpanded ? 1.125 : 1, anchor: UnitPoint(x: 0, y: 0))
                    .frame(height: 14.133, alignment: .top)
            }
            .frame(width: playExpanded ? 342 : 326)
            // Trace verticals: bar slot bottom 1696px = 565.33pt, times ink
            // top 1737px = 579pt => expanded visual gap 13.67. Ink sits
            // ~3.65 below the line top at 1.125x (12pt ascent 11.60 - cap
            // 8.36, scaled), so the expanded line top must be 575.35 — 4.27
            // below the collapsed 571.06. That 4.27 rides as OFFSET (visual
            // only), never padding: padding is layout and pushed the whole
            // lower stack on every expand. Collapsed keeps the old trace
            // (5.73). Same spring/value as the width, so offset and width
            // can't desync.
            .padding(.top, 5.73)
            .offset(y: playExpanded ? 4.27 : 0)
            .animation(spring, value: playExpanded)

            // gap times line-box bottom(585.86) -> play box top(630) = 44.14
            // transport boxes: backward 205,1908 119x68 | play 543,1890 95x107 | forward 846,1908 119x68
            // box gaps: 73 / 69.33; backward+forward centers sit 0.5pt above play center
            HStack(spacing: 0) {
                Button(action: onPrevious) {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 29.9))
                        .frame(width: 39.7, height: 22.7)
                }
                .buttonStyle(.plain)
                .offset(y: -0.5)
                .padding(.trailing, 73)
                Button(action: onTogglePlay) {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 44.1))
                        .frame(width: 31.7, height: 35.7)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 69.33)
                Button(action: onNext) {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 29.9))
                        .frame(width: 39.7, height: 22.7)
                }
                .buttonStyle(.plain)
                .offset(y: -0.5)
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            .padding(.top, 44.14)

            // gap transport.bottom(665.67) -> volume row top(723.83) = 58.17
            // speaker1 box 105,2180 25x37 | bar frame 278.67x17.33 (collapsed capsule 265.3x7
            // centered -> visual top 729 = trace 2187/3) | speaker2 box 1009,2178 55x41
            // frame gaps: speaker1->bar 8, bar->speaker2 6.33 (capsule margins included)
            HStack(spacing: 0) {
                Image(systemName: "speaker.fill")
                    .font(.system(size: 14.2))
                    // FIX(speaker-white): full white whenever the volume bar is
                    // expanded (traced Apple behavior) — playback state only
                    // dims the collapsed row.
                    .foregroundStyle(.white.opacity(volExpanded ? 1.0 : 0.5))
                    // Grow OUTWARD, away from the bar: the bar-facing edge stays
                    // put (anchor trailing) so expansion pushes toward the screen
                    // edge, not into the slider.
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 1, y: 0.5))
                    .frame(width: 8.3, height: 12.3)
                bar(
                    progress: volumeProgress,
                    expanded: $volExpanded,
                    width: 265.3,
                    expandedWidth: 278.6667,
                    expandedHeight: 17.3333
                )
                .padding(.leading, 8)
                .padding(.trailing, 6.33)
                Image(systemName: "speaker.wave.3.fill")
                    .font(.system(size: 13.9))
                    // FIX(speaker-white): full white whenever the volume bar is
                    // expanded (traced Apple behavior) — playback state only
                    // dims the collapsed row.
                    .foregroundStyle(.white.opacity(volExpanded ? 1.0 : 0.5))
                    // Grow OUTWARD, away from the bar (anchor leading here so
                    // the bar-facing edge stays put and it pushes right).
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 0, y: 0.5))
                    .frame(width: 18.3, height: 13.7)
            }
            .padding(.leading, 35)
            .padding(.trailing, 35.37)
            // FIX(bar-push): the bar slot is now always 17.33 tall (was 13.7
            // when collapsed) — shave 1.8pt here and 1.8pt above the bottom
            // row so every row keeps its traced position.
            .padding(.top, 56.37)
            .animation(spring, value: volExpanded)

            // gap volume row bottom(741.17) -> bottom row glyph top(766.33) = 25.17
            // Lyrics 209,2299 67x63 | share 555,2301 61x60 | list 896,2308 62x45
            // box gaps: 93 / 93.33
            HStack(spacing: 93.17) {
                Button(action: { resolveLyrics() }) {
                    Image(systemName: "quote.bubble")
                        .font(.system(size: 20.6))
                        .frame(width: 22.3, height: 21)
                        .foregroundStyle(.white.opacity(0.1))
                }
                .disabled(currentTrack == nil)
                // FIX(airplay): transparent AVRoutePickerView over the custom
                // glyph — taps open the system AirPlay menu. The picker is
                // near-invisible (opacity keeps hit-testing alive) so the
                // traced glyph stays pixel-exact.
                ZStack {
                    Image(systemName: "airplay.audio")
                        .font(.system(size: 20.3))
                        .foregroundStyle(.white.opacity(0.65))
                        .frame(width: 44, height: 44)
                    AirPlayRoutePicker()
                        .frame(width: 44, height: 44)
                        .opacity(0.02)
                }
                .contentShape(Rectangle())
                .accessibilityLabel("AirPlay")
                // Frame 3: in queue state this same button gains the 38pt 60%-white
                // circle (290,758 114x114) and toggles the queue overlay off.
                // The glyph goes dark so it reads as cut out of the circle.
                // CHOREOGRAPHED: toggling drives every element's own .animation
                // (art linear, row fade, pills/list delayed) via this one flip.
                // FIX(queue-hit): 44pt hit target, instant circle (no spring
                // fade), press scales immediately on touch-down.
                Button(action: { showQueue.toggle() }) {
                    Image(systemName: "list.bullet")
                        .font(.system(size: 21.0))
                        .foregroundStyle(showQueue ? .black.opacity(0.75) : .white.opacity(0.55))
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(.white.opacity(showQueue ? 0.6 : 0))
                                .frame(width: 38, height: 38)
                        )
                        .contentShape(Circle())
                }
                .buttonStyle(InstantPressStyle())
                .sensoryFeedback(.impact(weight: .light), trigger: showQueue)
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            // FIX(bar-push): matches the 1.8pt shave above the volume row.
            .padding(.top, 23.37)
            .padding(.bottom, 56.67) // trace bottom row ends 2362px; screen 2532px

            Spacer(minLength: 0)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        // Horizontal swipes are owned by a UIKit pan installed on the popup
        // CONTENT VIEW itself (see LNPopupSkipInstaller in ContentView's
        // popupContentViewCustomizer). Attaching it here via SwiftUI gestures
        // cannot work: the popup's dismiss pan REQUIRES every other pan to
        // fail first when open, and LNPopupController even appends its
        // dismissal handler to pans inside this content area — so a SwiftUI
        // swipe here either starved forever or literally dismissed the
        // popover on a horizontal swipe.
        // Animated artwork backdrop: the palette-drawn living mesh gradient
        // (Apple Music's fullscreen field). This is the CHEAP version — the
        // native GPU MeshGradient alone, no 36pt blur / drawingGroup
        // re-raster (the old combo re-rendered every frame, stuttered behind
        // the pull-to-dismiss drag, and read as liquid glass). The mesh
        // already smooths its colors; the wash (saturation/brightness/veil)
        // keeps it looking like Apple's muted field.
        .background {
            AnimatedArtworkBackground(
                artworkURL: artworkURL,
                fallbackName: "CoverArt",
                audioFileURL: backdropAudioURL,
                isPlaying: isPlaying,
                playbackTime: currentTime)
                .ignoresSafeArea()
        }
        // The deterministic skip drag lives on a transparent landmark view
        // anchored over the swipe band (drag bar + artwork + title lines).
        // A CUSTOM UIGestureRecognizer subclass (not a UIPanGestureRecognizer)
        // rides the landmark itself, deciding ownership from direction: it
        // begins on horizontal intent (the popup's dismiss pan must fail — no
        // dismissal hijack possible, since LNPopupController's _fixupGesture-
        // Recognizer only rewires pans) and fails instantly on verticals so
        // the popup's own whole-popover dismiss stays untouched.
        .overlay(alignment: .top) {
            SkipSwipeAnchor(gate: skipGate,
                            // Next arms when a card exists — or under
                            // repeat-one (commits replay the current track
                            // and glide home). Previous always arms on a
                            // loaded track (restarts under 2s, wraps under
                            // repeat-all — same rules as skipToPrevious).
                            canSkipNext: swipeNext != nil || repeatOne,
                            canSkipPrevious: currentTrack != nil,
                            onNext: onNext,
                            onPrevious: onPrevious)
                .frame(maxWidth: .infinity)
                .frame(height: LNPopupSkipGate.swipeBandBottom)
        }
        // Queue state (Frame 3): only the CHANGED elements live here — header
        // texts/circles, mode pills, empty-queue text. The playback bar, times,
        // transport, volume row and bottom row stay in place, so they're untouched.
        // FIX(queue-hit): pin to top and hug content so the overlay never
        // covers the bottom row — the queue button stays tappable to close.
        .overlay(alignment: .top) {
            QueueHeaderOverlay(
                song: song,
                artists: artists,
                visible: showQueue,
                collapsed: $queueCollapsed,
                upNext: upNext,
                sourceLabel: queueSourceLabel,
                onPlayUpNext: onPlayUpNext,
                history: history,
                onClearHistory: onClearHistory,
                onPlayHistory: onPlayHistory
            )
        }
        .onAppear {
            // Seed the mirrored text on first appearance (no animation).
            if shownTitle.isEmpty {
                shownTitle = song.title
                shownArtists = artists
            }
            skipGate.isEnabled = true
            skipDiag = skipGate.diag
        }
        // Reset scroll-collapse whenever the queue closes (the header art
        // must come back).
        .onChange(of: showQueue) { _, shown in
            // While the queue is open the whole screen is the queue list, so
            // horizontal swipes must not skip — the list owns its scrolling.
            skipGate.isEnabled = !shown
            if !shown { queueCollapsed = false }
        }
        .onChange(of: incomingKey) { _, newKey in
            // The player advanced (art swipe, bar paging, transport button,
            // or auto-next): animate the OLD text out and the NEW text in.
            guard newKey != shownTextKey else { return }
            // Commit landing: the pose already parked the preview card at
            // center — snap the base to the REAL track instantly (no
            // crossfade back) and drop the pose. When the preview was right
            // this resolves invisibly.
            if commitInFlight {
                shownTitle = song.title
                shownArtists = artists
                commitInFlight = false
                commitPreview = nil
                skipGate.dragging = false
                skipGate.dragDirection = nil
                skipGate.lastArmedDirection = nil
                skipGate.commitToken = 0
                skipGate.dragX = 0
                oldSlide = 0
                newSlide = 0
                return
            }
            performTextSwap()
        }
        // Live diagnostics from the skip-swipe installer, top-left.
        .onReceive(skipGate.$diag) { skipDiag = $0 }
        // Live drag: current + incoming form a REAL HStack pair that slides
        // through the clip window with the finger. The incoming block sits one
        // constant gap away, edge-to-edge (measured widths): for a left-swipe
        // (next) it is [current][gap][incoming] — incoming rides the RIGHT of
        // the current; for a right-swipe (previous) it is
        // [incoming][gap][current] — incoming rides the LEFT. The pair is
        // rigid, so the gap never changes, they never overlap, and both stay
        // visible mid-drag. Reversing back below the haptic point DISARMS
        // (the recognizer clears dragDirection) but the preview keeps riding
        // the finger via lastArmedDirection — the pair slides back together.
        .onReceive(skipGate.$dragX) { dx in
            guard !commitInFlight else { return }
            if dx == 0 && !skipGate.dragging {
                // Released before the commit point — the whole pair SPRINGS
                // home (current to rest, incoming back off-screen). The drag
                // layers stay mounted during the retreat so the slide is
                // visible, then the structural swap happens unanimated.
                retreating = true
                let retreat = (skipGate.lastArmedDirection ?? .next) == .next ? 1.0 : -1.0
                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                    oldSlide = 0
                    newSlide = retreat * (Self.textWindowWidth + 24)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    guard !skipGate.dragging, skipGate.dragDirection == nil else { return }
                    skipGate.lastArmedDirection = nil
                    retreating = false
                    oldSlide = 0
                    newSlide = 0
                }
                return
            }
            let sign: CGFloat = dx < 0 ? -1 : 1
            let mag = abs(dx)
            let damped = mag <= 200 ? mag : 200 + (mag - 200) * 0.2
            oldSlide = sign * damped
            guard let dir = skipGate.dragDirection ?? skipGate.lastArmedDirection,
                  let preview = dir == .next ? swipeNext : swipePrevious else { return }
            let maxOldW = max(Self.textWidth(shownTitle, size: 20, weight: .semibold),
                              Self.textWidth(shownArtists, size: 19, weight: .regular))
            let maxNewW = max(Self.textWidth(preview.title, size: 20, weight: .semibold),
                              Self.textWidth(preview.artists, size: 19, weight: .regular))
            // The incoming PEEKS in just past the current text's edge (the
            // consistent gap at the haptic point) and EASES toward its
            // resting slot as the drag continues; holding past ~168pt parks it
            // in place. Release therefore only settles the remaining sliver —
            // no disappearing, no cross-screen entrance.
            if dir == .next {
                // Left-swipe: peek slot = current width + gap, easing to 0.
                newSlide = max(0, maxOldW + Self.swipeTextGap - damped)
            } else {
                // Right-swipe: peek slot = -(new width + gap), easing to 0.
                newSlide = min(0, -maxNewW - Self.swipeTextGap + damped)
            }
        }
        // Commit on release past the haptic: the current text flies out the
        // drag side and the preview card parks center — but shownTitle does
        // NOT flip yet. The flip happens when the REAL track lands
        // (onChange(incomingKey) snaps to truth); same-track outcomes
        // (previous-tap restart, repeat-one replay) never flip at all and
        // glide home instead. No more confident flip to a guess the engine
        // then corrects (= the old "snap back").
        .onReceive(skipGate.$commitToken) { token in
            guard token > 0, !commitInFlight else { return }
            let dir = skipGate.dragDirection ?? .next
            // Eager same-track outcomes: fold home through the normal
            // spring-back path, then run the transport (which restarts or
            // replays the same track — key never changes, so no flip, no
            // correction flash).
            // - previous well into the song restarts the current track
            // - repeat-one next replays the current track
            if (dir == .previous && currentTime > 3.0) || (dir == .next && repeatOne)
            {
                skipGate.dragDirection = nil
                skipGate.dragging = false
                skipGate.dragX = 0
                skipGate.commitToken = 0
                if dir == .next { onNext() } else { onPrevious() }
                return
            }
            commitInFlight = true
            // Snapshot the preview BEFORE firing the transport: advance()
            // moves queuePosition synchronously, so live previews would
            // recompute to next-next mid-pose. The card rides this frozen
            // copy; landing snaps the base to the real track.
            commitPreview = dir == .next ? swipeNext : swipePrevious
            // Rigid-pair exit: travel one full window + gap so the incoming
            // card (which trails by exactly that) parks at 0 and holds the
            // pose until the real track lands.
            let dist = Self.textWindowWidth + Self.swipeTextGap
            withAnimation(.easeOut(duration: 0.28)) {
                // The current exits on the DRAG side (left for left-swipe,
                // right for right-swipe); the incoming glides into center.
                oldSlide = (dir == .next ? -1 : 1) * dist
                newSlide = 0
            }
            // Fire the transport NOW so the real track lands ASAP (local
            // tracks land in ms and the pose resolves invisibly).
            if dir == .next { onNext() } else { onPrevious() }
            // Timeout: nothing landed (slow resolve that outlasts the pose,
            // or a failed skip) — drop the pose and glide home truthfully.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                guard commitInFlight else { return }
                commitInFlight = false
                commitPreview = nil
                skipGate.dragDirection = nil
                skipGate.dragging = false
                skipGate.dragX = 0
            }
        }
        .overlay(alignment: .topLeading) {
            if !skipDiag.isEmpty {
                Text(skipDiag)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.black.opacity(0.4))
                    .clipShape(RoundedRectangle(cornerRadius: 5))
                    .padding(4)
                    .allowsHitTesting(false)
            }
        }
        // Pull-to-dismiss is handled ENTIRELY by the popup's own pan (the
        // skip layer's recognizer fails on vertical drags and hands the touch
        // back), so the WHOLE popover — content, chrome, everything — moves
        // together 1:1. No internal offset: moving only the SwiftUI content
        // inside the staying-put popover was the wrong/laggy feel.
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
        // Lyrics sheet: resolves via LyricsService and displays plain-text lyrics.
        .sheet(isPresented: $showLyrics) {
            NavigationStack {
                ScrollView {
                    if lyricsText.isEmpty {
                        Text("No lyrics found")
                            .foregroundStyle(.secondary)
                            .padding()
                    } else {
                        Text(lyricsText)
                            .font(.system(size: 17))
                            .foregroundStyle(.primary)
                            .padding()
                            .lineSpacing(4)
                    }
                }
                .navigationTitle("Lyrics")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showLyrics = false }
                    }
                }
            }
            .presentationDetents([.large])
        }
    }

    /// Resolve lyrics for the current track via LyricsService and display them.
    private func resolveLyrics() {
        guard let track = currentTrack else { return }
        Task { @MainActor in
            if let lyrics = await LyricsService.lyrics(for: track),
               let _ = lyrics.lines.first(where: { $0.time != nil }) {
                // Show synced lyrics as plain text lines.
                lyricsText = lyrics.lines
                    .map { line in
                        guard let t = line.time else { return line.text }
                        let min = Int(t) / 60
                        let sec = Int(t) % 60
                        return String(format: "[%d:%02d]", min, sec) + line.text
                    }
                    .joined(separator: "\n")
            } else if let lyrics = await LyricsService.lyrics(for: track) {
                // Plain-text lyrics.
                lyricsText = lyrics.lines.map(\.text).joined(separator: "\n")
            } else {
                lyricsText = ""
            }
            showLyrics = true
        }
    }

    // MARK: - Art swipe → text swap

    /// Swap the mirrored text inside an animation so the old block slides out
    /// and the new one slides in (matching the popup bar's text animation).
    private func performTextSwap() {
        let newTitle = song.title
        let newArtists = artists
        withAnimation(.easeOut(duration: 0.28)) {
            shownTitle = newTitle
            shownArtists = newArtists
        }
        let edge = swapEdge
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if swapEdge == edge { swapEdge = nil }
        }
    }

    /// Fraction shown while the finger is down; falls back to live playback.
    private var playFraction: CGFloat {
        guard duration > 0 else { return 0 }
        let seconds = scrub ?? currentTime
        return CGFloat(min(max(seconds / duration, 0), 1))
    }

    /// Seconds shown by the time labels (live, or the scrub position).
    private var displayTime: TimeInterval {
        scrub ?? currentTime
    }

    /// Release a scrub: seek immediately, then let go. The bar springs closed
    /// THE MOMENT the finger lifts (the original main behavior — no holding
    /// expanded). The snapped value jumps in UNANIMATED (a <=0.5s hop, truly
    /// invisible) and only the collapse animates — setting scrub inside the
    /// spring used to crossfade old/new digits against each other (ghost
    /// fragments on release). The white fill and track share the bar's own
    /// spring, so they physically can't run apart.
    private func commitScrub(fraction: CGFloat) {
        guard duration > 0 else { return }
        let seconds = fraction * duration
        let snapped = seconds.rounded()
        onScrub(snapped)
        scrub = snapped
        withAnimation(spring) {
            playExpanded = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            guard !isScrubbing else { return } // grabbed again before it settled
            scrub = nil // live position (already at the snapped seek) takes over
        }
    }

    /// Bar UI is the ORIGINAL main-branch code: plain capsules redrawn at
    /// their current size (perfectly round ends at rest and expanded) with a
    /// smooth spring expansion on touch — nothing changed visually. The two
    /// branch additions sit OUTSIDE the drawing: the volume bar drives the
    /// device volume, and the play bar reports its released fraction to
    /// commitScrub() which seeks, glides onto the grid, then springs closed.
    private func bar(
        progress: Binding<CGFloat>,
        expanded: Binding<Bool>,
        width: CGFloat,
        expandedWidth: CGFloat,
        expandedHeight: CGFloat = 17,
        commit: ((CGFloat) -> Void)? = nil,
        scrubActive: Binding<Bool>? = nil
    ) -> some View {
        let w: CGFloat = expanded.wrappedValue ? expandedWidth : width
        let h: CGFloat = expanded.wrappedValue ? expandedHeight : 7
        return ZStack(alignment: .leading) {
            Capsule()
                .fill(.white.opacity(0.25))
                .frame(width: w, height: h)
            // The fill's moving edge is a straight vertical cut (Apple
            // Music's collapsed scrubber), NOT a rounded cap: the capsule mask
            // below rounds only the ends that touch the track's own caps.
            // Idle opacity is exactly 0.65; it goes full white while pressed.
            // The fill overhangs the track by barFillOverhang (taller both
            // sides, wider left): while the bar springs between states the
            // track is masked, and a fill that matched its height exactly let
            // the grey capsule peek through hairline AA seams at the edges on
            // release. Bigger underneath, clipped by the same capsule mask,
            // the fill always wins at the boundary — and the RIGHT moving
            // edge stays a straight cut at exactly `w * progress`.
            // The LEFT edge is pinned 40pt past the track start (past the
            // screen edge in both states) and never animates: only the right
            // edge moves. A same-width fill could separate from the mask's
            // left cap for a frame during the expand/collapse spring (a
            // hairline unfilled sliver); buried this deep, the left end is
            // covered no matter how the spring overshoots. Visually identical
            // — the mask contains everything — minus the sliver.
            Rectangle()
                .fill(expanded.wrappedValue ? .white : .white.opacity(0.65))
                .frame(
                    width: 40 + min(max(w * progress.wrappedValue, 0), w) + Self.barFillOverhang,
                    height: h + Self.barFillOverhang * 2
                )
                .offset(x: -40)
        }
        // FIX(bar-push): the layout slot is ALWAYS the expanded size — the
        // capsule grows visually inside it in ALL directions (symmetric
        // around a fixed center, exactly like the trace: collapsed 7pt
        // visual top 554, expanded 17pt top 549, center 557.5 both ways).
        // Neighbors never move. Width stays state-sized (centered, so it
        // can't push).
        .frame(width: w, height: expandedHeight, alignment: .center)
        // Crop everything to the background bar's exact shape: the spring
        // release can momentarily overshoot past 0 or 1, and a mask synced to
        // the track guarantees the white fill can never render a pixel outside
        // the background bar's capsule ends (horizontal overflow only).
        .mask {
            Capsule().frame(width: w, height: h)
        }
        // Animation only scopes the capsule's own geometry (no gesture below
        // it anymore — see the catcher).
        .animation(spring, value: expanded.wrappedValue)
        // FIX(bar-grab): the drag lives on an invisible 44pt catcher
        // OVERLAY, not on the 7pt capsule — the thin bar was nearly
        // ungrabbable and plain taps missed it entirely (no expand, no
        // white). Overlays don't affect layout so nothing moves; the slop
        // sits inside untappable gaps (times/artists), never over buttons.
        // Deltas normalize by the catcher's own constant width.
        .overlay(alignment: .center) {
            Color.clear
                .frame(width: expandedWidth + 16, height: 44)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let wasExpanded = expanded.wrappedValue
                            expanded.wrappedValue = true
                            scrubActive?.wrappedValue = true
                            // First change = touch down: capture where the touch
                            // landed relative to the CURRENT position. Every later
                            // change moves the value by the finger's DELTA — never by
                            // where the finger happens to be — so the knob is nudged
                            // from where it is, not teleported to the touch point.
                            if dragStartProgress == nil {
                                dragStartProgress = progress.wrappedValue
                                dragStartX = value.location.x
                            }
                            let delta = (value.location.x - dragStartX) / (expandedWidth + 16)
                            let p = min(max((dragStartProgress ?? 0) + delta, 0), 1)
                            // FIX(time-flip): on touch-down the expansion flip carries
                            // the bar's spring — a same-transaction number change
                            // inherits it (time-label crossfade). Deferring the first
                            // write one runloop out of the flip transaction keeps
                            // digits instant; the 1-frame delay is invisible mid-drag.
                            if !wasExpanded {
                                DispatchQueue.main.async { progress.wrappedValue = p }
                            } else {
                                progress.wrappedValue = p
                            }
                        }
                        .onEnded { _ in
                            scrubActive?.wrappedValue = false
                            dragStartProgress = nil
                            dragStartX = 0
                            if commit != nil {
                                // Play bar: commitScrub seeks, collapses, and glides.
                                commit?(progress.wrappedValue)
                            } else {
                                // Volume bar: spring closed on release (main behavior).
                                expanded.wrappedValue = false
                            }
                        }
                )
        }
    }

    private func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

// FIX(airplay): native route picker. Tapping it opens the system AirPlay
// menu automatically — no action closure needed.
private struct AirPlayRoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView(frame: .zero)
        picker.activeTintColor = .white
        picker.tintColor = .white
        picker.backgroundColor = .clear
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}

// FIX(queue-hit): instant touch-down feedback, no spring fade.
// Plain style gives zero press indication, so taps feel dead until
// release. This scales immediately while pressed and snaps back.
struct InstantPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.86 : 1.0)
            .opacity(configuration.isPressed ? 0.7 : 1.0)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

// Apple-Music-style carousel marquee: text scrolls left continuously until
// the end has passed and the beginning wraps back into place (two copies
// separated by a gap, offset travels exactly textWidth + gap, then snaps
// invisibly back to 0). Rests `delay` seconds at the start, repeats.
// Runs regardless of playback state; static when the text fits.
// The clip window spans from the SCREEN left edge to the layout right edge;
// the rest position is inset by `restInset`. While scrolling the text may
// travel left past its rest position out toward the screen edge (Apple lets
// the text escape the inset). Keeps the baseline-anchored line box.
private struct MarqueeText: View {
    let text: String
    let size: CGFloat
    let weight: Font.Weight
    let color: Color
    var restInset: CGFloat = 0   // distance from screen edge to rest position
    var visibleWidth: CGFloat    // width available at rest (to the right edge)
    var delay: TimeInterval = 4
    var resetTrigger: Bool = false // bump to restart the rest delay (popup open)

    private static let gap: CGFloat = 40 // space between end and wrapped start

    @State private var offset: CGFloat = 0
    @State private var textWidth: CGFloat = 0
    @State private var isOverflowing = false
    @State private var task: Task<Void, Never>?

    var body: some View {
        HStack(spacing: Self.gap) {
            Text(text)
                .font(.system(size: size, weight: weight))
                .foregroundStyle(color)
                .lineLimit(1)
                .fixedSize()
                // measure the FIRST copy only — measuring the whole HStack is
                // self-referential (before overflow is detected there's only one
                // copy, and the old (width - gap) / 2 math reported ~half the real
                // text width, so overflow was never detected and the marquee died)
                .background(
                    GeometryReader { tg in
                        Color.clear.preference(key: MarqueeWidthKey.self, value: tg.size.width)
                    }
                )
            // second carousel copy only exists when scrolling — otherwise a
            // short title would show its duplicate inside the visible area
            if isOverflowing {
                Text(text)
                    .font(.system(size: size, weight: weight))
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .offset(x: offset)
        .frame(width: visibleWidth, alignment: .leading)
        // clip window extends LEFT past the layout slot to the screen edge:
        // mask is wider than the frame, right-aligned so it reaches -restInset
        .mask(alignment: .trailing) {
            Rectangle().frame(width: visibleWidth + restInset)
        }
        .onAppear { restart() }
        .onChange(of: text) { _ in offset = 0; restart() }
        .onChange(of: resetTrigger) { _, _ in restart() }
        .onPreferenceChange(MarqueeWidthKey.self) { textWidth = $0; restart() }
        .onDisappear { task?.cancel() }
    }

    private func restart() {
        task?.cancel()
        offset = 0
        let overflow = textWidth - visibleWidth
        guard overflow > 1, visibleWidth > 0 else {
            isOverflowing = false
            return
        }
        isOverflowing = true
        let travel = textWidth + Self.gap // end passes, start wraps into place
        let duration = max(2, travel / 30) // ~30pt/s ticker speed
        task = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: duration)) { offset = -travel }
                try? await Task.sleep(nanoseconds: UInt64((duration + 0.1) * 1_000_000_000))
                guard !Task.isCancelled else { return }
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { offset = 0 } // invisible: copy 2 == copy 1
            }
        }
    }
}

private struct MarqueeWidthKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

// internal so QueueListView (the Frame 3 sheet) can reuse the same backdrop
//
// Apple Music's REAL animated backdrop, reverse-engineered from the actual
// ShaderFallbackKit engine in the iOS 26.1 Music binary (metallib + driver
// constants decoded — see re/SHADER_DECODED.md): three rotating layers of the
// pre-blurred artwork (periods 152/180/288s), Apple's wash recipe (black scrim
// -> contrast -> BT.709 saturation), vertical TexturePan drift, linear
// crossfade on track change, audio-reactive scale hook. Rendered in Metal
// (BackdropShaders.metal + BackdropEngine.swift); the pre-blur happens once
// per cover exactly like Apple's downsample-4x pipeline, so per-frame cost is
// a single tiny fullscreen pass.
struct AnimatedArtworkBackground: View {
    /// Real cover art; nil falls back to `fallbackName` (bundled asset).
    let artworkURL: URL?
    var fallbackName: String = ""
    /// Local audio file of the playing track (decoded audio pulse source).
    var audioFileURL: URL? = nil
    var isPlaying: Bool = true
    var playbackTime: Double = 0

    var body: some View {
        AppleBackdropView(
            artworkURL: artworkURL,
            fallbackName: fallbackName,
            audioFileURL: audioFileURL,
            isPlaying: isPlaying,
            playbackTime: playbackTime
        )
        .ignoresSafeArea()
    }
}
