import SwiftUI

// Rebuilt from the Frame 4 box trace (~/Downloads/Frame 4.svg), 1170x2532 px @3x = 390x844 pt.
// Every element is framed at its trace box (px / 3), and every vertical gap is the exact
// distance between adjacent bounding boxes. Texts sit in fixed glyph-box-height frames
// (centered line box), so paddings are true box-to-box gaps, not guesses.

struct NowPlayingView: View {
    let song: Song
    let artists: String
    /// Real cover art (local file URL or catalog URL); nil = bundled asset.
    var artworkURL: URL? = nil
    /// Live backend state + controls (PlaybackCoordinator) — the traced
    /// screen no longer owns an ObservableObject.
    var isPlaying = true
    var onTogglePlay: () -> Void = {}
    var onNext: () -> Void = {}
    var onPrevious: () -> Void = {}
    /// Called when a downward drag on the artwork passes the dismissal
    /// threshold (the high-priority skip gesture owns the touch, so the
    /// popup's own pan can't drive the close from the art area).
    var onDismiss: () -> Void = {}
    /// Backend id of the current song — drives the favorite (star) state.
    var songID: String? = nil
    /// The full backend item behind this screen (when playing a real track) —
    /// powers "Add to Playlist…" in the 3-dot menu.
    var currentTrack: MediaItem? = nil
    /// Live playback position / length (updated by the player's tick).
    var currentTime: TimeInterval = 0
    var duration: TimeInterval = 0
    /// Called when the user releases a scrub — receives the whole-second
    /// (snapped) target time so the player lands on the 1-second grid.
    var onScrub: (TimeInterval) -> Void = { _ in }
    /// 0...1 volume; setting applies to the real device volume.
    var volumeProgress: Binding<CGFloat> = .constant(0.5)
    let isOpen: Bool // drives marquee reset: bumping restarts the 4s rest delay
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
    /// True while a finger is down on a bar (a pending glide-to-grid release
    /// is cancelled if the user grabs the bar again before it settles).
    @State private var isScrubbing = false
    /// How far the player has been pulled down by a vertical drag on the
    /// artwork (drives the content offset + fade; closes past a threshold).
    @State private var dismissDrag: CGFloat = 0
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

    private enum SwipeDirection { case next, previous }

    /// Same soft tick the popup bar plays when it pages between tracks.
    @MainActor private enum SwipeHaptics {
        static let generator = UISelectionFeedbackGenerator()
        static func prepare() { generator.prepare() }
        static func tick() { generator.selectionChanged() }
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
                // MEASURED (60fps trace of the official animation): the art
                // hits peak speed immediately then glides into place with a
                // long deceleration tail (~0.3s total) — a pronounced ease-out,
                // not the stiff spring this used to be. Art still flies at 2x
                // the perceived speed of the rest of the transition.
                // response halved (0.3 -> 0.15): the settle glide is 50% shorter
                .animation(.spring(response: 0.15, dampingFraction: 0.9), value: showQueue)
                // Swipe LEFT on the art = next song, RIGHT = previous (Apple
                // Music's artwork gesture). The COVER NEVER MOVES — no drag
                // offset, no spring-back: the gesture only registers the
                // direction and the song title/artist lines swap like they do
                // in the floating popup bar, with the same selection tick.
                // The popup stays put too (dismissal is drag-styled and only
                // vertical; horizontal drags never trigger it).
                .contentShape(Rectangle())
                // Swipe-to-skip: HIGH-PRIORITY so nothing else on the artwork
                // area can steal the drag, and a low ~30pt threshold so a
                // casual flick registers. Only clearly-horizontal drags
                // commit — vertical drags still fall through to the popup's
                // own dismiss.
                .highPriorityGesture(
                    DragGesture(minimumDistance: 6)
                        .onChanged { value in
                            if abs(value.translation.width) > abs(value.translation.height) {
                                SwipeHaptics.prepare()
                            } else if value.translation.height > 0 {
                                // Pull down: content follows the finger.
                                dismissDrag = value.translation.height
                            }
                        }
                        .onEnded { value in
                            let dx = value.translation.width
                            let dy = value.translation.height
                            let predicted = value.predictedEndTranslation
                            if abs(dy) > abs(dx) {
                                // Downward pull: close past a modest ~80pt drag
                                // OR a fast downward fling (large predicted
                                // travel) — Apple Music lets go of an early
                                // fling, so a hard jab shouldn't need to drag
                                // half the screen.
                                if dy > 80 || (dy > 0 && predicted.height > 180) {
                                    withAnimation(.easeOut(duration: 0.12)) {
                                        dismissDrag = 0
                                    }
                                    onDismiss()
                                } else {
                                    withAnimation(spring) { dismissDrag = 0 }
                                }
                                return
                            }
                            dismissDrag = 0
                            if dx <= -30 || predicted.width <= -120 {
                                commitSwipe(.next)
                            } else if dx >= 30 || predicted.width >= 120 {
                                commitSwipe(.previous)
                            }
                        }
                )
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
                VStack(alignment: .leading, spacing: 1.41) {
                    MarqueeText(text: shownTitle, size: 20, weight: .semibold, color: .white,
                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                        .frame(height: 23.555, alignment: .top)
                    MarqueeText(text: shownArtists, size: 19, weight: .regular, color: .white.opacity(0.6),
                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                        .frame(height: 22.377, alignment: .top)
                }
                .id(shownTextKey)
                .transition(textTransition)
                Spacer(minLength: 0) // trace: text right edge 273pt, circles start 278pt -> 5pt gap
                HStack(spacing: 16) {
                    // Favorite star for the CURRENT song (per-track, persisted).
                    Button {
                        if let songID { favorites.toggle(songID: songID) }
                    } label: {
                        Image(systemName: songFavorited ? "star.fill" : "star")
                            .font(.system(size: 17.5))
                            .foregroundStyle(songFavorited ? Palette.pillIcon : .white)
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
            // Queue open: this row slides up toward the pills row (~300pt) while
            // fading out fast. Measured off the official animation: fully faded
            // ~0.12s after the tap while the slide is still traveling; the 4
            // pills fade/slide in behind it (QueueHeaderOverlay). The compact
            // header version of this text fades in up top once the art settles.
            .opacity(showQueue ? 0 : 1)
            .animation(.easeOut(duration: 0.08), value: showQueue)
            .offset(y: showQueue ? -300 : 0)
            .animation(.spring(response: 0.3, dampingFraction: 0.9), value: showQueue)
            .allowsHitTesting(!showQueue)

            // gap artists line-box bottom(522.01) -> bar frame top(549) = 27
            // (bar frame = expanded capsule 342x17; collapsed 7pt capsule centered
            //  puts its visual top at 554 = trace 1662/3)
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

            // gap bar frame bottom(566) -> times line-box top(571.73) = 5.73
            // digits have no descenders: trace box bottom (1750px) IS the baseline ->
            // times baseline 583.33pt; line box = ascent 11.602 + descent 2.531 = 14.133pt tall
            HStack {
                // Rounds to the nearest whole second (4:04.5 shows as 4:05).
                Text(clock(displayTime))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(playExpanded ? 1 : 0.35))
                    .scaleEffect(playExpanded ? 1.25 : 1, anchor: UnitPoint(x: 0, y: 0))
                    .frame(height: 14.133, alignment: .top)
                Spacer()
                Text("-\(clock(max(0, duration - displayTime)))")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(playExpanded ? 1 : 0.35))
                    .scaleEffect(playExpanded ? 1.25 : 1, anchor: UnitPoint(x: 1, y: 0))
                    .frame(height: 14.133, alignment: .top)
            }
            .padding(.leading, playExpanded ? 24 : 32.67)
            .padding(.trailing, playExpanded ? 24 : 33.33)
            .padding(.top, 5.73)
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
                    .foregroundStyle(.white.opacity(volExpanded ? 1 : 0.5))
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
                    .foregroundStyle(.white.opacity(volExpanded ? 1 : 0.5))
                    // Grow OUTWARD, away from the bar (anchor leading here so
                    // the bar-facing edge stays put and it pushes right).
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 0, y: 0.5))
                    .frame(width: 18.3, height: 13.7)
            }
            .padding(.leading, 35)
            .padding(.trailing, 35.37)
            .padding(.top, 58.17)
            .animation(spring, value: volExpanded)

            // gap volume row bottom(741.17) -> bottom row glyph top(766.33) = 25.17
            // lyrics 209,2299 67x63 | share 555,2301 61x60 | list 896,2308 62x45
            // box gaps: 93 / 93.33
            HStack(spacing: 93.17) {
                Button(action: {}) {
                    Image(systemName: "quote.bubble")
                        .font(.system(size: 20.6))
                        .frame(width: 22.3, height: 21)
                        .foregroundStyle(.white.opacity(0.1))
                }
                Button(action: {}) {
                    Image(systemName: "airplay.audio")
                        .font(.system(size: 20.3))
                        .frame(width: 20.3, height: 20)
                        .foregroundStyle(.white.opacity(0.65))
                }
                // Frame 3: in queue state this same button gains the 38pt 60%-white
                // circle (290,758 114x114) and toggles the queue overlay off.
                // The glyph goes dark so it reads as cut out of the circle.
                Button(action: { withAnimation(spring) { showQueue.toggle() } }) {
                    Image(systemName: "list.bullet")
                        .font(.system(size: 21.0))
                        .frame(width: 20.7, height: 15)
                        .foregroundStyle(showQueue ? .black.opacity(0.75) : .white.opacity(0.55))
                        .animation(spring, value: showQueue)
                }
                .background(
                    Circle()
                        .fill(.white.opacity(showQueue ? 0.6 : 0))
                        .frame(width: 38, height: 38)
                )
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            .padding(.top, 25.17)
            .padding(.bottom, 56.67) // trace bottom row ends 2362px; screen 2532px

            Spacer(minLength: 0)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        // Layered backdrops (later background = deeper): solid black sits on
        // the very bottom (over whatever glass/content the popup floats above)
        // so the library/album view behind never bleeds through at the edges,
        // and the animated artwork blur renders on top of it.
        .background {
            AnimatedArtworkBackground(artworkURL: artworkURL, fallbackName: song.artworkName)
        }
        .background {
            Color.black.ignoresSafeArea()
        }
        // Queue state (Frame 3): only the CHANGED elements live here — header
        // texts/circles, mode pills, empty-queue text. The playback bar, times,
        // transport, volume row and bottom row stay in place, so they're untouched.
        .overlay {
            QueueHeaderOverlay(
                song: song,
                artists: artists,
                visible: showQueue,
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
        }
        .onChange(of: incomingKey) { _, newKey in
            // The player advanced (art swipe, bar paging, transport button,
            // or auto-next): animate the OLD text out and the NEW text in.
            guard newKey != shownTextKey else { return }
            performTextSwap()
        }
        // Vertical drags on the artwork: the whole player follows the finger
        // down and fades, like the popup's own dismissal would — this region
        // is claimed by the high-priority swipe gesture, so we drive the
        // pull-to-dismiss ourselves instead of making the popup's pan fight
        // for the touch (which is why it previously needed real force).
        .offset(y: dismissDrag)
        .opacity(CGFloat(1) - dismissDrag / CGFloat(700))
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
    }

    // MARK: - Art swipe → text swap

    /// A swipe on the art committed: play the bar's selection tick, record
    /// which edge the incoming text enters from, and skip the track. The cover
    /// itself stays completely still.
    private func commitSwipe(_ direction: SwipeDirection) {
        SwipeHaptics.tick()
        swapEdge = direction == .next ? .trailing : .leading
        switch direction {
        case .next: onNext()
        case .previous: onPrevious()
        }
        let edge = swapEdge
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            // Clear the direction once the swap is over so later button-driven
            // changes crossfade instead of inheriting this swipe's direction.
            if swapEdge == edge { swapEdge = nil }
        }
    }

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
    /// expanded) while the knob glides onto the snapped whole second in the
    /// SAME spring transaction, so the white fill and the track behind it
    /// share one animation curve and physically can't run apart (the earlier
    /// desync came from animating them with different curves/timings).
    private func commitScrub(fraction: CGFloat) {
        guard duration > 0 else { return }
        let seconds = fraction * duration
        let snapped = seconds.rounded()
        onScrub(snapped)
        withAnimation(spring) {
            playExpanded = false
            scrub = snapped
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
            Rectangle()
                .fill(expanded.wrappedValue ? .white : .white.opacity(0.65))
                .frame(width: min(max(w * progress.wrappedValue, 0), w), height: h)
        }
        .frame(width: expandedWidth, height: expandedHeight, alignment: .center)
        // Crop everything to the background bar's exact shape: the spring
        // release can momentarily overshoot past 0 or 1, and a mask synced to
        // the track guarantees the white fill can never render a pixel outside
        // the background bar's capsule ends (horizontal overflow only).
        .mask {
            Capsule().frame(width: w, height: h)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged {
                    expanded.wrappedValue = true
                    scrubActive?.wrappedValue = true
                    progress.wrappedValue = min(max($0.location.x / w, 0), 1)
                }
                .onEnded { _ in
                    scrubActive?.wrappedValue = false
                    if commit != nil {
                        // Play bar: commitScrub seeks, collapses, and glides.
                        commit?(progress.wrappedValue)
                    } else {
                        // Volume bar: spring closed on release (main behavior).
                        expanded.wrappedValue = false
                    }
                }
        )
        .animation(spring, value: expanded.wrappedValue)
    }

    private func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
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
// Apple-style algorithm backdrop (AMLL Isolation-style renderer, the same
// family Apple Music's field comes from): a palette is extracted from the
// cover, and a 3x3 MeshGradient renders it — corners pin the theme color,
// the four inner edge midpoints + center carry the accent colors, vertices
// orbit gently and colors cycle over time. The field is then WASHED OUT to
// match Apple Music's real backdrop: low saturation, a slight lift toward
// gray, and a dim veil, so a brown cover produces Apple's muted, subtle
// brown field instead of a vibrant wash, and lighter/darker covers still
// read as their own muted selves. Tuning knobs: the slot blends + vivid()
// below, then the .saturation/.brightness/overlay in body.
struct AnimatedArtworkBackground: View {
    /// Real cover art; nil falls back to `fallbackName` (bundled asset).
    let artworkURL: URL?
    var fallbackName: String = ""

    private static var imageCache: [String: UIImage] = [:]
    private static var paletteCache: [String: ImpressionistPaletteResult] = [:]

    /// Cover currently (fully) displayed. When the song changes we overlay the
    /// NEW cover's blur on top of the old one and fade it in over ~0.5s while
    /// the old blur fades out beneath — two independent blurred layers. Same-
    /// art songs (identical cover bytes, even in separate per-song artwork
    /// files) never trigger a swap.
    @State private var fadeFromKey: String?
    @State private var fadeStarted = Date.distantPast

    private var cacheKey: String { artworkURL?.absoluteString ?? fallbackName }

    /// Synchronous cover for a key (fast local-file read, cached in memory) —
    /// the blurred backdrop renders straight from this image.
    private func image(for key: String) -> UIImage? {
        guard !key.isEmpty else { return nil }
        if let cached = Self.imageCache[key] { return cached }
        var image: UIImage?
        if key == cacheKey, let url = artworkURL, url.isFileURL {
            image = UIImage(contentsOfFile: url.path)
        }
        if image == nil, key == fallbackName, !fallbackName.isEmpty {
            image = UIImage(named: fallbackName)
        }
        if let image { Self.imageCache[key] = image }
        return image
    }

    /// Palette for a cover key (5 accent colors + theme, derived from the
    /// image). Cached in memory; the mesh renders from these.
    private func palette(for key: String) -> ImpressionistPaletteResult? {
        if let cached = Self.paletteCache[key] { return cached }
        guard let cgImage = image(for: key)?.cgImage else { return nil }
        // Chroma hunt: area-weighted accents PLUS the cover's most populous
        // vivid regions per hue band (16*29 disc 1's small red/green areas
        // survive here even though area clustering averages them away).
        let result = ImpressionistPalette.paletteWithDistinctAccents(
            from: cgImage, clusterCount: 5, distinctAccentCount: 4
        )
        Self.paletteCache[key] = result
        return result
    }

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                // The blurred field must be oversized by the blur radius on
                // every side, or its edges fade into whatever sits behind
                // (the solid black / popup glass) instead of staying a
                // fullscreen blur.
                // Generous oversize (well past the blur radius) so the field
                // reaches past the popup's own top edge and behind the status
                // bar / clock — no black gap above the blur.
                let margin: CGFloat = 200
                let canvas = CGSize(width: proxy.size.width + margin * 2,
                                    height: proxy.size.height + margin * 2)
                let t = transitionProgress()
                let hasOutgoing = (fadeFromKey != nil && fadeFromKey != cacheKey)
                // Layered swap (Apple Music style): the NEW cover's field sits
                // on top of the old one and fades IN while the old field fades
                // OUT beneath it. Two independent mesh fields — they never
                // morph into each other.
                ZStack {
                    if hasOutgoing, t < 1, let fromKey = fadeFromKey {
                        // Outgoing layer frozen at the moment the song
                        // changed (it stays put while it disappears).
                        backdropLayer(time: fadeFromTime, key: fromKey,
                                      size: canvas, margin: margin)
                            .opacity(1 - smoothstep(t))
                    }
                    backdropLayer(time: time, key: cacheKey,
                                  size: canvas, margin: margin)
                        .opacity(hasOutgoing ? smoothstep(t) : 1)
                }
                // WASHED OUT, Apple-style (tuned with an offline simulation of
                // the real 16*29 palettes: target a muted mid-dark brown field
                // for dark covers, never near-black or orange): desaturate
                // below 1.0, lift slightly toward gray, and a LIGHT veil (0.18)
                // so dark covers stay visible — the old 0.38 crushed them to
                // black.
                .saturation(0.85)
                .brightness(0.08)
                .overlay(Color.black.opacity(0.18))
            }
        }
        .ignoresSafeArea()
        .drawingGroup()
        .onChange(of: cacheKey) { oldKey, newKey in
            guard oldKey != newKey else { return }
            // Per-song artwork means the SAME cover is stored as separate
            // files with different names — compare bytes so adjacent same-art
            // songs never trigger a pointless overlay fade.
            guard !Self.sameCoverContent(oldKey, newKey) else { return }
            // Warm the new palette NOW so the fade's first frame is colored.
            _ = palette(for: newKey)
            fadeFromKey = oldKey
            fadeStarted = Date.now
        }
    }

    /// True when two cache keys point at cover files with identical bytes
    /// (the same image extracted per song). Asset-name keys never match.
    private static func sameCoverContent(_ a: String, _ b: String) -> Bool {
        guard a.hasPrefix("file://"), b.hasPrefix("file://"),
              let urlA = URL(string: a), let urlB = URL(string: b),
              let dataA = try? Data(contentsOf: urlA),
              let dataB = try? Data(contentsOf: urlB) else {
            return false
        }
        return dataA == dataB
    }

    /// Layer-swap progress 0→1 over 0.5s after a cover change (user-tuned
    /// speed); identical covers (same key, or same bytes in a different file)
    /// report 1 so nothing ever animates.
    private func transitionProgress() -> Double {
        guard let from = fadeFromKey, from != cacheKey else { return 1 }
        let elapsed = Date.now.timeIntervalSince(fadeStarted)
        return min(max(elapsed / 0.5, 0), 1)
    }

    /// The outgoing layer's animation frozen at the instant the song changed,
    /// so it stays put while fading out instead of continuing to orbit.
    private var fadeFromTime: TimeInterval {
        fadeStarted.timeIntervalSinceReferenceDate
    }

    private func smoothstep(_ t: Double) -> Double {
        t * t * (3 - 2 * t)
    }

    /// One blurred mesh field for a single cover key, sized to the oversized
    /// canvas and shifted up/left by the margin so the blur reaches past the
    /// screen edges.
    @ViewBuilder
    private func backdropLayer(time: TimeInterval, key: String,
                               size: CGSize, margin: CGFloat) -> some View {
        Group {
            if let palette = palette(for: key) {
                meshGradient(time: time, size: size,
                             accents: palette.palette, theme: palette.themeColor,
                             isDark: palette.paletteIsDark)
            } else {
                Color.black
            }
        }
        .frame(width: size.width, height: size.height)
        .offset(x: -margin, y: -margin)
        .blur(radius: 36)
    }

    // MARK: - color helpers

    private static func color(_ rgb: [Double]) -> Color {
        Color(red: rgb[0] / 255, green: rgb[1] / 255, blue: rgb[2] / 255)
    }

    /// Scale an extracted palette color for display. The extraction returns
    /// colors at the artwork's own brightness, which reads DARK once blurred;
    /// lift dark palettes hard (0.95) so brown covers stay a visible muted
    /// field instead of near-black, and keep light palettes at their own
    /// brightness (0.92) so they don't wash out to white.
    private static func displayColor(_ rgb: [Double], isDarkPalette: Bool) -> Color {
        let factor = isDarkPalette ? 0.95 : 0.92
        return color(rgb.map { $0 * factor })
    }

    /// Linear mix of two [Double] colors, t in [0, 1], smoothed.
    private static func mix(_ a: [Double], _ b: [Double], _ t: Double) -> [Double] {
        let s = t * t * (3 - 2 * t) // smoothstep for soft, organic transitions
        return zip(a, b).map { $0 + ($1 - $0) * s }
    }

    /// Push an RGB color toward full chroma WITHOUT changing its brightness:
    /// HSV value (the max channel) and hue stay fixed, only saturation rises.
    /// The accent extractor returns low-chroma dark colors for dark covers
    /// (16*29's palette is browns + a muddy teal), which blend into a brown
    /// backdrop no matter how the mesh mixes them — vivid() recovers each
    /// accent's true hue (brown -> dark red, muddy teal -> green) so the
    /// artwork's secondary colors show through faintly, while the lightness
    /// discipline (brightness held) stays intact. Kept LOW (0.3) so the wash
    /// reads subtle — Apple never shouts — while still separating hues that
    /// the washed-out post-filter would otherwise flatten entirely.
    private static func vivid(_ rgb: [Double], amount: Double = 0.3) -> [Double] {
        let r = rgb[0] / 255, g = rgb[1] / 255, b = rgb[2] / 255
        let mx = max(r, max(g, b))
        let mn = min(r, min(g, b))
        let d = mx - mn
        guard d > 0.001, mx > 0.001 else { return rgb } // gray has no hue to recover
        let v = mx
        let s = min(1, d / v + (1 - d / v) * amount)
        let c = v * s
        let h: Double
        if mx == r { h = (g - b) / d }
        else if mx == g { h = 2 + (b - r) / d }
        else { h = 4 + (r - g) / d }
        let hp = (h < 0 ? h + 6 : h).truncatingRemainder(dividingBy: 6)
        let x = c * (1 - abs(hp.truncatingRemainder(dividingBy: 2) - 1))
        let m = v - c
        let out: [Double]
        switch hp {
        case ..<1: out = [c, x, 0]
        case ..<2: out = [x, c, 0]
        case ..<3: out = [0, c, x]
        case ..<4: out = [0, x, c]
        case ..<5: out = [x, 0, c]
        default:   out = [c, 0, x]
        }
        return out.map { min(255, max(0, ($0 + m) * 255)) }
    }

    // MARK: - mesh

    private func meshGradient(time: TimeInterval, size: CGSize,
                              accents: [[Double]], theme: [Double], isDark: Bool) -> MeshGradient? {

            // Vertex colors: corners pin the theme color so the edges of the
            // screen stay in the artwork's dominant tone; the four inner
            // edge midpoints and the center carry the accents and slowly
            // crossfade to different accents over time, which makes the
            // whole field appear to flow rather than pulse in place.
            // Each accent is vivid-boosted (chroma up, brightness held) before
            // it is placed in the mesh, so muted extractor colors render as
            // their true hue instead of washing into the theme.
            func accent(_ i: Int, at t: Double) -> [Double] {
                let count = accents.count
                guard count > 0 else { return theme }
                let f = t * 0.11 // full accent cycle ~9s per slot
                let a = accents[((i + Int(f)) % count + count) % count]
                let b = accents[((i + Int(f) + 1) % count + count) % count]
                return Self.vivid(Self.mix(a, b, f.truncatingRemainder(dividingBy: 1)))
            }

        let cornerColor = Self.displayColor(Self.mix(theme, [0, 0, 0], 0.18), isDarkPalette: isDark)

            // Inner edge midpoints + center lean ACCENT-heavy now (was mostly
            // theme, which is why the backdrop read as one brown blob). The
            // corners keep pinning the theme for a dark rim.
            var colors: [Color] = []
            let slots: [(accentIndex: Int, blend: Double)] = [
                (0, 0.45), (1, 0.7), (2, 0.85),
                (3, 0.6), (4, 0.8),
            ]
            for slot in slots {
                let mixed = Self.mix(theme, accent(slot.accentIndex, at: time), slot.blend)
                colors.append(Self.displayColor(mixed, isDarkPalette: isDark))
            }
            // layout: corners 0,1,2,3 then edges+center 4..8 (see points below)
            let vertexColors = [cornerColor, cornerColor, cornerColor, cornerColor]
                + colors

            // Vertex positions: 3x3 grid in MeshGradient's NORMALIZED unit
            // space (0..1 across the view) — these are NOT pixels. Earlier
            // this passed pixel coords and the mesh was hundreds of screens
            // wide, so you only saw a sliver drifting by: the background
            // appeared, vanished, and reappeared on a cycle. Displacement
            // amplitudes below are therefore unit-space fractions.
            let breathe: CGFloat = 0.06
            func p(_ gx: CGFloat, _ gy: CGFloat, phase: Double) -> SIMD2<Float> {
                let dx = Float(sin(time * 0.23 + phase)) * Float(breathe)
                let dy = Float(cos(time * 0.19 + phase * 1.7)) * Float(breathe)
                return SIMD2(Float(gx) + dx, Float(gy) + dy)
            }
            let phaseFor: [Double] = [0, 1.1, 2.2, 3.3, 4.4, 5.5, 6.6, 7.7, 8.8]
            let basePoints: [(CGFloat, CGFloat)] = [
                (0, 0), (0.5, 0), (1, 0),
                (0, 0.5), (0.5, 0.5), (1, 0.5),
                (0, 1), (0.5, 1), (1, 1),
            ]
            let points = basePoints.enumerated().map { i, pt in
                p(pt.0, pt.1, phase: phaseFor[i])
            }

            return MeshGradient(
                width: 3,
                height: 3,
                points: points,
                colors: vertexColors,
                smoothsColors: true
            )
    }

}
