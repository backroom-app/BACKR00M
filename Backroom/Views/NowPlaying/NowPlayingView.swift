import SwiftUI
import TipKit
import UIKit
import AVKit
import LNPopupUI // .popupTransitionTarget() — popup bar artwork handoff

// Rebuilt from the Frame 4 box trace (~/Downloads/Frame 4.svg), 1170x2532 px @3x = 390x844 pt.
// Every element is framed at its trace box (px / 3), and every vertical gap is the exact
// distance between adjacent bounding boxes. Texts sit in fixed glyph-box-height frames
// (centered line box), so paddings are true box-to-box gaps, not guesses.

struct NowPlayingView: View {
    let song: Song
    let artists: String
    /// Real cover art (local file URL or catalog URL); nil = bundled asset.
    var artworkURL: URL? = nil
    var artworkDimmed = false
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
    /// The engine, **when the playing row is a music video** (nil otherwise) —
    /// the art slot draws its frames in place of the cover, letterboxed on
    /// black, so a video plays here rather than handing the user to the music service.
    var videoPlayer: AVPlayer? = nil
    /// Live playback position. Observed ONLY by the scrub row (below), so the
    /// player's 0.2s tick can't invalidate this whole view (or re-create the
    /// popup content in ContentView).
    let clock: PlaybackClock
    /// Local audio file behind the playing track (nil for catalog/module).
    var backdropAudioURL: URL? {
        if case .localFile(let url) = currentTrack?.source { return url }
        return nil
    }
    var duration: TimeInterval = 0
    /// Called when the user releases a scrub — receives the whole-second
    /// (snapped) target time so the player lands on the 1-second grid.
    var onScrub: (TimeInterval) -> Void = { _ in }
    var onLiveScrub: ((TimeInterval) -> Void)? = nil
    /// 0...1 volume; setting applies to the real device volume.
    var volumeProgress: Binding<CGFloat> = .constant(0.5)
    let isOpen: Bool // drives marquee reset: bumping restarts the 4s rest delay
    /// Whether repeat-one is on: with it, any committed swipe replays the
    /// current track, so the text must glide home instead of flipping.
    /// (Plain Bool on purpose — keeps engine types out of the view.
    /// `var`, not `let`: Swift drops defaulted lets from memberwise init.)
    var repeatOne: Bool = false
    /// Source label under "Continue Playing" ("From 16*29", …).
    var queueSourceLabel: String? = nil
    var onPlayUpNext: (Int) -> Void = { _ in }
    /// Recently listened tracks (queue History mode), newest first.
    var history: [PlayHistoryEntry] = []
    /// History header "Clear".
    var onClearHistory: () -> Void = {}
    /// Tap a History row → play that track.
    var onPlayHistory: (MediaItem) -> Void = { _ in }

    /// Re-renders the bottom row when a lyrics lookup lands (see `prefetchLyrics`).
    @ObservedObject private var lyricsAvailability = LyricsService.availability
    @ObservedObject private var player = MusicBackend.shared.player
    /// Captured at tap time so Track Info can never open empty.
    @State private var infoTrackItem: MediaItem?
    @State private var cleanTrack: MediaItem?
    /// Scrubbing position in seconds while the finger is down; nil = live.
    @State private var volExpanded = false
    @State private var showQueue = false
    /// Cover videos pause while Now Playing sits closed (review PR #8: they kept
    /// decoding in the background all session). They resume as soon as an open
    /// starts, so the flight still draws a running cover.
    private var coversAtRestClosed: Bool { !isOpen && transition.progress <= 0.001 }
    /// Onboarding tips for Now Playing's hidden gestures, one at a time.
    @State private var npTips = TipGroup(.ordered) {
        NowPlayingSwipeTip()
        ArtistMenuTip()
    }
    /// Vitrine animated fullscreen art + time-synced lyrics (tap the cover).
    #if DEBUG
    @State private var showVitrineFullscreen = false
    #endif
    /// Last layout frame reported by the art slot's `onGeometryChange`.
    /// The play-zoom is a `scaleEffect`, which does NOT change layout — so
    /// the geometry callback never re-fires when `isPlaying` flips, and the
    /// morph endpoint stayed frozen at the paused 249.33 box even while
    /// playing (pixel-proven: playing=true, npArt=249.33 for every frame).
    /// Cache the layout frame and re-derive the endpoint whenever the visual
    /// size inputs change.
    @State private var lastArtFrame: CGRect = .zero
    /// The catalog's tall animated cover for this album, when it has one. It replaces the square art:
    /// full-screen behind the UI, shrunk (center-cropped) into the queue/lyrics header slot.
    @State private var tallCoverURL: URL?
    @State private var airplayPressed = false
    /// Tall -> static: the tall video fades out in place as the square fades in.
    @State private var tallExiting = false
    /// Page opened from the artist menu.
    /// Volume while dragged. Writing the player's published volume on every touch event re-rendered
    /// the whole player and drove the system slider per event, so the drag lagged the finger.
    @State private var volumeDrag: CGFloat?
    @State private var volumePushedAt = Date.distantPast
    @ObservedObject private var modSettings = ModSettings.shared
    private var songComments: SongComments { SongComments.shared }
    private var commentsKey: String { "\(incomingKey)|\(duration.isFinite ? Int(duration) : 0)" }
    private var commentsOpen: Bool { showQueue && queueTab == .comments }
    private static let commentsArtLift: CGFloat = SongComments.enabled ? 9 : 0
    private static let commentsTitleLift: CGFloat = SongComments.enabled ? 13 : 0
    private static let commentsBubbleRoom: CGFloat = SongComments.enabled ? 10 : 0
    private static let commentsOpenDrop: CGFloat = Design.NowPlaying.commentsOpenDrop
    private static let space = "NowPlaying"
    @State private var paneBottom: CGFloat = .infinity
    @State private var artRest: CGRect = .zero
    private var queueArtShift: CGSize { NowPlayingPlacement.queueArtShift(artRest: artRest) }
    private var fullBleedActive: Bool {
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
    private func publishArtEndpoint() {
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
    /// Which pane the queue overlay shows. Opening the overlay from the lyrics
    /// button lands directly on `.lyrics`.
    @State private var queueTab: QueueTab = .queue
    @ObservedObject private var transition = PopupTransitionProgress.shared
    /// Progress at the moment a dismiss drag was released (1 for a tap close).
    @State private var dragBarReleaseP: CGFloat = 1
    @Environment(\.verticalSizeClass) private var vSize
    /// Native Now Playing morph (nil on the LNPopup path): the art is drawn ONCE as a
    /// follower and this layout only holds its slot. docs/NOW-PLAYING-FLIGHT-SPEC.md
    @Environment(\.nativeMorph) private var nativeMorph
    private var nativeMorphActive: Bool { nativeMorph != nil && !isLandscapeNP }
    /// iPhone landscape (compact height): Now Playing splits into
    /// art-left / controls-right. Queue state keeps the portrait stack
    /// (its header-slot choreography has no landscape mapping).
    private var isLandscapeNP: Bool { vSize == .compact && !showQueue }
    /// Landscape art size, snapped to whole points and height-referenced:
    /// playing art spans the middle column (title top → volume bottom =
    /// 390 − 2×32.67 = 324.66 → 325); paused keeps the 1.5× bump (270).
    /// Width follows the square. Portrait stays native.
    private var artScaleFactor: CGFloat {
        guard isLandscapeNP else { return 1 }
        return isPlaying ? (325.0 / 342.0) : (270.0 / 249.33)
    }
    /// Queue list scrolled down: the compact header (incl. the album art that
    /// lives here) hides so more rows fit. Owned here so the art reacts.
    @State private var queueCollapsed = false
    // ---- text swap state (art swipes / track changes) ----
    // The cover art stays put on a swipe; only the title/artist lines animate,
    // mirroring how the floating popup bar swaps its text. The params change
    // the moment the player advances, so the visible text is mirrored here and
    // swapped inside a withAnimation when the incoming track actually lands.
    @State private var shownTitle = ""
    @State private var shownArtists = ""
    // ---- deterministic drag render state (skip pan) ----
    /// Current (shown) text layer's offset while the finger drags — rides
    /// the finger, rubber-banded past ~200pt.
    @State private var oldSlide: CGFloat = 0
    /// Frozen preview for the commit pose: the card MUST NOT read live
    /// previews — advance() moves queuePosition synchronously at release,
    /// so live previews recompute to next-next and the parked card shows a
    /// song 2 ahead, then "corrects" at landing. Snapshot at commit instead.
    @State private var commitPreview: SwipePreview? = nil
    /// True once a commit fires until the settle finishes and gate resets.
    @State private var commitInFlight = false
    @State private var poseWaitsForLoad = false
    @State private var barRowWidth: CGFloat = 0
    @StateObject private var restClock = PlaybackClock()
    @State private var commits = Newest()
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

    private var songFavorited: Bool {
        guard songID != nil else { return false }
        return currentShown?.isFavorite == true
    }

    private var currentShown: SongShown? {
        currentTrack.map { LibraryState.shared.shown($0) }
    }

    // MARK: - Bottom row pane buttons (queue ⇄ lyrics)

    /// The two bottom-row glyphs are panes, not toggles: tapping the one that's
    /// already showing closes the overlay, tapping the other switches straight
    /// across. Either way the highlight lands on the pane being shown.
    private func showPane(_ pane: QueueTab) {
        if showQueue && queueTab == pane {
            showQueue = false
        } else {
            queueTab = pane
            showQueue = true
        }
    }

    private func openComment(_ id: String) {
        songComments.show(id)
        queueTab = .comments
        showQueue = true
    }

    /// Whether the current track has lyrics, as far as the warmed cache knows:
    /// `true` / `false` once resolved, `nil` while still looking. The button
    /// reads this instead of polling, so it never dims a track that has lyrics
    /// just because the lookup hasn't finished.
    private var lyricsAvailable: Bool? {
        currentTrack.flatMap { LyricsService.cachedHasLyrics(for: $0) }
    }

    /// Ghost (0.1) is the "this track has no lyrics" look; anything unresolved
    /// sits in between so the control never blinks out on a track change.
    private var lyricsOpacity: Double {
        switch lyricsAvailable {
        case true: 0.45
        case false: 0.1
        case nil: 0.35
        }
    }

    /// Resolve lyrics for the playing track and the ones either side of it, so
    /// the button's state is correct before the user reaches for it — and stays
    /// correct when the player advances on its own.
    private func prefetchLyrics() {
        // Read the coordinator directly instead of observing it: this view is
        // deliberately insulated from the player's 0.2s tick.
        let player = MusicBackend.shared.player
        var tracks: [MediaItem] = []
        if let current = currentTrack { tracks.append(current) }
        let state = LibraryState.shared
        let position = state.queuePosition
        if state.queue.indices.contains(position + 1), let next = state.song(state.queue[position + 1]) { tracks.append(next) }
        if state.queue.indices.contains(position - 1), let previous = state.song(state.queue[position - 1]) { tracks.append(previous) }
        LyricsService.prefetch(tracks)
    }

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)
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

    /// Transport controls, split out of `body` (solver timeout).
    /// TAP PULSE (transport): `isPressed`-driven styles only paint when the
    /// press lasts long enough to render — a quick tap flips isPressed for
    /// ~1 frame, so the press spring starts from rest values and nothing is
    /// visible (the "only animates on hold-and-release" bug). This explicit
    /// pulse runs its full course on EVERY tap, independent of press
    /// duration; the press styles stay for genuine holds.
    @State private var pulsePrev = false
    @State private var pulsePlay = false
    @State private var pulseNext = false
    /// Deferred shadow mirror (see the shadow comment below): flips a frame
    /// after `transitioning`, so the shadow's fade runs in its own
    /// transaction and never animates the art's hide.
    @State private var shadowLanded = true
    @State private var shadowTask: Task<Void, Never>?
    private func firePulse(_ keyPath: ReferenceWritableKeyPath<NowPlayingView, Bool>) {
        self[keyPath: keyPath] = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 140_000_000)
            self[keyPath: keyPath] = false
        }
    }

    private func transportRow(compact: Bool = false) -> some View {
            HStack(spacing: 0) {
                Button(action: { firePulse(\.pulsePrev); onPrevious() }) {
                    BigIcon(name: "backward.fill", size: Design.NowPlaying.transportSkipFont)
                        .frame(width: Design.NowPlaying.transportSkipWidth, height: Design.NowPlaying.transportSkipHeight)
                        // Same tap pulse as play/pause (shrink on tap, spring
                        // back on release) — no travel, no press circle, no
                        // icon swap.
                        .scaleEffect(pulsePrev ? 0.8 : 1.0)
                        .animation(.spring(response: 0.22, dampingFraction: 0.6), value: pulsePrev)
                }
                .buttonStyle(.plain)
                .offset(y: -0.5)
                .padding(.trailing, Design.NowPlaying.transportPrevGap) // gives the reference app's 73 ink gap, play and pause alike
                Button(action: { firePulse(\.pulsePlay); onTogglePlay() }) {
                    BigIcon(name: isPlaying ? "pause.fill" : "play.fill",
                            size: isPlaying ? Design.NowPlaying.transportPauseFont : Design.NowPlaying.transportPlayFont)
                        // FIX(np-pause): official pause ink 39.67pt -> 49.0. Frame stays
                        // 35.7 (no clip, layout-neutral). Play is smaller: the reference
                        // app's ink is 31.67 x 35.67, and 49 drew it 36 x 40.33.
                        .frame(width: Design.NowPlaying.playGlyphWidth, height: Design.NowPlaying.playGlyphHeight)
                        // Built-in play↔pause morph (the disappear/appear):
                        // the replace symbol effect at 2x (the reference app's
                        // snappier timing), plus the tap pulse. The explicit
                        // animation only fires on isPlaying flips, so the
                        // pulse's own spring is untouched.
                        .contentTransition(.symbolEffect(.replace))
                        .animation(.default.speed(2), value: isPlaying)
                        .scaleEffect(pulsePlay ? 0.8 : 1.0)
                        .animation(.spring(response: 0.22, dampingFraction: 0.6), value: pulsePlay)
                }
                // PLAY-PRESS CIRCLE (NowPlayingButton.svg, traced from the
                // official app at 3x): pressing blooms a 172px/3 = 57.33pt
                // #D9D9D9 @10% circle BEHIND the glyph while the glyph itself
                // shrinks to the SVG's pressed size (77x85px ≈ 0.80 of our
                // 31.7x35.7 frame). At rest the circle is scaled back UP to
                // 71.5pt (the same glyph:circle ratio, unshrunk) at 0% — so on
                // touch-down the circle SHRINKS while fading in, in sync with
                // the glyph shrink; on release both ease back out. One spring
                // on isPressed drives all three values together, and the
                // circle lives in .background so the traced 31.7x35.7 layout
                // slot (and the 73/69.33 ink gaps) never move.
                .buttonStyle(PlayCirclePressStyle())
                .padding(.trailing, Design.NowPlaying.transportPlayGap) // gives the reference app's 69.33 ink gap
                Button(action: { firePulse(\.pulseNext); onNext() }) {
                    BigIcon(name: "forward.fill", size: Design.NowPlaying.transportSkipFont)
                        .frame(width: Design.NowPlaying.transportSkipWidth, height: Design.NowPlaying.transportSkipHeight)
                        // Same tap pulse as play/pause (shrink on tap, spring
                        // back on release) — no travel, no press circle, no
                        // icon swap.
                        .scaleEffect(pulseNext ? 0.8 : 1.0)
                        .animation(.spring(response: 0.22, dampingFraction: 0.6), value: pulseNext)
                }
                .buttonStyle(.plain)
                .offset(y: -0.5)
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            .disabled(currentTrack == nil) // placeholder: nothing to play
            .padding(.top, compact ? 0 : Design.NowPlaying.transportTop)
    }

    /// The reference app's artist-line menu: each row names where it goes underneath.
    private func artistMenuRows() -> [UIMenuElement] { artistMenuRows(albumSymbol: "square.stack") }

    /// The 3-dot menu draws Go to Album with a note-in-square; the artist menu uses square.stack.
    private func artistMenuRows(albumSymbol: String) -> [UIMenuElement] {
        var rows = TrackNavMenuRows.rows(for: currentTrack, albumSymbol: albumSymbol)
        #if DEBUG
        if let track = currentTrack, currentShown?.rating != .plain {
            let clean = CleanLibrary.shared.record(for: track.id)
            let title = clean == nil ? "Make Clean" : clean?.playClean == true ? "Play Explicit" : "Play Clean"
            rows.append(UIAction(title: title, image: UIImage.icon(systemName: "checkmark.shield")) { _ in
                cleanTrack = track
            })
        }
        #endif
        return rows
    }

    // shortcut: copies the backdrop's eased crossfade (MediaCoreUI curve 0,0,.3,1), not yet read
    // from Music's own NP code; replace once the binary gives the real values.
    static let coverSwap = Animation.timingCurve(0, 0, 0.3, 1, duration: 0.4)

    private var volumeDragBinding: Binding<CGFloat> {
        Binding(
            get: { volumeDrag ?? volumeProgress.wrappedValue },
            set: { v in
                volumeDrag = v
                // 20 Hz to the device is still a smooth ramp to the ear.
                if Date().timeIntervalSince(volumePushedAt) > 0.05 {
                    volumePushedAt = Date()
                    volumeProgress.wrappedValue = v
                }
            })
    }

    /// Volume row, split out of `body` (solver timeout).
    private func volumeRow(compact: Bool = false) -> some View {
            HStack(spacing: 0) {
                Image(icon: "speaker.fill")
                    .font(.system(size: Design.NowPlaying.speakerIconFont))
                    // FIX(speaker-white): full white whenever the volume bar is
                    // expanded (traced reference-app behavior) — playback state only
                    // dims the collapsed row.
                    .foregroundStyle(.white.opacity(volExpanded ? 1.0 : 0.45))
                    .blendMode(.plusLighter)
                    // Grow OUTWARD, away from the bar: the bar-facing edge stays
                    // put (anchor trailing) so expansion pushes toward the screen
                    // edge, not into the slider.
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 1, y: 0.5))
                    .frame(width: Design.NowPlaying.speakerIconWidth, height: Design.NowPlaying.speakerIconHeight)
                ProgressBarView(
                    progress: volumeDragBinding,
                    expanded: $volExpanded,
                    width: 267.3,
                    expandedWidth: 278.6667,
                    expandedHeight: 17.3333
                )
                // FIX(np-vol): gaps are traced against the FIXED 278.67 slot —
                // 8/6.33 in the expanded geometry (the slot never changes now,
                // see FIX(vol-push)). The collapsed capsule centers inside it,
                // which is what makes its own gaps read 14.7/13.0.
                .padding(.leading, Design.Space.m)
                .padding(.trailing, Design.NowPlaying.volumeTrailing)
                Image(icon: "speaker.wave.3.fill")
                    .font(.system(size: Design.NowPlaying.speakerWaveFont))
                    // FIX(speaker-white): full white whenever the volume bar is
                    // expanded (traced reference-app behavior) — playback state only
                    // dims the collapsed row.
                    .foregroundStyle(.white.opacity(volExpanded ? 1.0 : 0.45))
                    .blendMode(.plusLighter)
                    // Grow OUTWARD, away from the bar (anchor leading here so
                    // the bar-facing edge stays put and it pushes right).
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 0, y: 0.5))
                    .frame(width: Design.NowPlaying.speakerWaveWidth, height: Design.NowPlaying.speakerWaveHeight)
            }
            .padding(.leading, Design.NowPlaying.volumeGroupLeading)
            .padding(.trailing, Design.NowPlaying.volumeGroupTrailing)
            // FIX(bar-push): the bar slot is now always 17.33 tall (was 13.7
            // when collapsed) — shave 1.8pt here and 1.8pt above the bottom
            // row so every row keeps its traced position.
            // FIX(np-gap1): measured transport->volume centre gap 83.5 vs 85.5
            // official -> +2.0 here (was 56.37).
            .padding(.top, compact ? 0 : Design.NowPlaying.volumeRowTop)
            .animation(spring, value: volExpanded)
            // Release: land the exact final value, then hand the bar back to the device volume.
            .onChange(of: volExpanded) { _, expanded in
                if !expanded, let v = volumeDrag {
                    volumeProgress.wrappedValue = v
                    volumeDrag = nil
                }
            }
    }

    /// Bottom action row, split out of `body` (solver timeout).
    /// Lyrics button — bottom row and the landscape rail share it (outer
    /// padding stays at the call site so the portrait trace is untouched).
    private var lyricsButton: some View {
        let lyricsActive = showQueue && queueTab == .lyrics
        return Button(action: {
                    // Lyrics live in the queue slot, not a sheet, so the screen
                    // keeps one set of chrome and the header follows along.
                    showPane(.lyrics)
                }) {
                    lyricsGlyph("quote.bubble")
                        // Dimmed to a ghost when the track has no lyrics, the
                        // same as any other unavailable control. The state is
                        // known in advance because lookups are warmed for the
                        // playing track and its neighbours.
                        .foregroundStyle(.white.opacity(lyricsOpacity))
                        .blendMode(.plusLighter)
                        .opacity(lyricsActive ? 0 : 1)
                        // Active (reference app): the disc and the quotes are filled; the bubble, outline
                        // and all, is open.
                        .background(
                            Circle()
                                .fill(.white.opacity(0.6))
                                .frame(width: Design.NowPlaying.buttonCircle, height: Design.NowPlaying.buttonCircle)
                                .mask {
                                    // The whole bubble (outline included) is cut out of the disc;
                                    // the fill glyph's quotes are its holes, so they stay filled.
                                    ZStack {
                                        Rectangle()
                                        lyricsGlyph("quote.bubble.fill").blendMode(.destinationOut)
                                    }
                                    .compositingGroup()
                                }
                                .opacity(lyricsActive ? 1 : 0)
                        )
                        // The reference app swaps the two states instantly; showPane's animation faded them.
                        .transaction { $0.animation = nil }
                        // FIX(lyrics-tap): the glyph frame (~22x21) was the
                        // whole hit area, next to the queue button's 44pt
                        // circle — the button felt dead. The hit shape expands
                        // past its bounds WITHOUT any overlay: an overlaying
                        // Color.clear hit-tests ABOVE the button and steals
                        // every tap (that's what broke the button outright).
                        // Inset(-11) widens the shape to ~44pt with zero
                        // layout change.
                        .tapZone(growBy: 11)
                }
                .buttonStyle(DimPressStyle())
                .disabled(currentTrack == nil)
    }

    /// Semibold: the reference app's bubble stroke measured 1.34x ours at regular (IMG_0404).
    private func lyricsGlyph(_ name: String) -> some View {
        Image(icon: name)
            .font(.system(size: Design.NowPlaying.lyricsGlyphFont, weight: .semibold))
            .frame(width: Design.NowPlaying.lyricsGlyphWidth, height: Design.NowPlaying.lyricsGlyphHeight)
    }

    private var airplayButton: some View {
                // glyph — taps open the system AirPlay menu. The picker is
                // near-invisible (opacity keeps hit-testing alive) so the
                // traced glyph stays pixel-exact.
                ZStack {
                    Image(icon: "airplay.audio")
                        .font(.system(size: Design.NowPlaying.airplayFont))
                        .foregroundStyle(.white.opacity(0.56))
                        .blendMode(.plusLighter)
                        .frame(width: Design.Control.tap, height: Design.Control.tap)
                        .opacity(airplayPressed ? DimPressStyle.pressedOpacity : 1)
                        .animation(.easeOut(duration: 0.08), value: airplayPressed)
                    AirPlayRoutePicker(pressed: $airplayPressed)
                        .frame(width: Design.Control.tap, height: Design.Control.tap)
                        .opacity(0.02)
                }
                .contentShape(Rectangle())
                .accessibilityLabel("AirPlay")
    }

    private var queueButton: some View {
                Button(action: { showPane(.queue) }) {
                    Image(icon: "list.bullet")
                        .font(.system(size: Design.NowPlaying.queueGlyphFont))
                        .foregroundStyle(showQueue && queueTab == .queue
                                         ? .black.opacity(0.75) : .white.opacity(0.45))
                        .blendMode(showQueue && queueTab == .queue ? .normal : .plusLighter)
                                                .frame(width: Design.Control.tap, height: Design.Control.tap)
                        .background(
                            Circle()
                                .fill(.white.opacity(showQueue && queueTab == .queue ? 0.6 : 0))
                                .frame(width: Design.NowPlaying.buttonCircle, height: Design.NowPlaying.buttonCircle)
                        )
                        .transaction { $0.animation = nil }
                        .contentShape(Circle())
                }
                .buttonStyle(DimPressStyle())
                .sensoryFeedback(.impact(weight: .light), trigger: showQueue)
    }

    private func bottomRow(compact: Bool = false) -> some View {
            HStack(spacing: 0) {
                // Which pane the overlay is showing decides which bottom-row
                // button reads as pressed — the circle follows the pane you're
                // actually looking at, not just "the queue is open".
                lyricsButton
                airplayButton
                .padding(.leading, Design.NowPlaying.controlRowAirplayGap) // FIX(np-row): left-centre ink gap
                queueButton
                .padding(.leading, Design.NowPlaying.controlRowQueueGap) // FIX(np-row): centre-right ink gap
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            .padding(.leading, Design.NowPlaying.controlRowLeading) // FIX(np-row): re-centre asymmetric row
            // FIX(bar-push): matches the 1.8pt shave above the volume row.
            // FIX(np-gap2): measured volume->bottom centre gap 54.0 vs 43.85
            // official -> -10.15 here (was 23.37, already incl. 1.8 bar-push shave).
            .padding(.top, compact ? Design.Space.m : Design.NowPlaying.controlRowTop)
            .padding(.bottom, compact ? 0 : Design.NowPlaying.controlRowBottom) // trace bottom row ends 2362px; screen 2532px
    }

    /// Drag grabber, split out of `body` (solver timeout). Always visible,
    /// including the queue state — hiding it left the queue with no grabber.
    private var dragBarOpacity: CGFloat {
        // Native morph: LNPopup progress is never driven (stays 0); body's style gate fades it.
        if nativeMorphActive { return 1 }
        let p = transition.progress
        guard transition.isDismissing else { return max(0, min(1, (p - 0.5) / 0.5)) }
        if transition.interactiveDragActive { return 1 }
        return max(0, min(1, p / dragBarReleaseP))
    }

    private var dragBar: some View {
        RoundedRectangle(cornerRadius: Design.NowPlaying.dragBarCorner, style: .continuous)
            .fill(.white.opacity(0.28))
            .frame(width: Design.NowPlaying.dragBarWidth, height: Design.NowPlaying.dragBarHeight)
            .blendMode(.plusLighter)
            .padding(.top, Design.NowPlaying.dragBarTop)
            // Open: hidden until halfway. Dismiss: solid while the finger is down, then
            // fades over the remaining travel after release (owner).
            .opacity(Double(dragBarOpacity))
            .onChange(of: transition.interactiveDragActive) { _, down in
                if !down, transition.isDismissing { dragBarReleaseP = max(transition.progress, 0.001) }
            }
            .onChange(of: transition.transitioning) { _, inFlight in
                if inFlight { dragBarReleaseP = 1 }
            }
    }

    /// Now Playing art slot (video / cover / neutral placeholder), split
    /// out of `body` — the whole-screen expression timed out the solver.
    /// Star/3-dot trailing actions, split out of `titleRow` (solver timeout).
    private var titleActions: some View {
                HStack(spacing: Design.Space.xl) {
                    if SongComments.enabled {
                        SongCommentCountButton(isOn: commentsOpen) { showPane(.comments) }
                            .disabled(currentTrack == nil)
                    }
                    // Favorite star for the CURRENT song (per-track, persisted).
                    Button {
                        if let currentTrack { LibraryState.shared.apply(.favoriteToggled(currentTrack)) }
                    } label: {
                        // Semibold: the reference app's stroke measured 1.29x ours at regular (IMG_0404).
                        // FIX(star-center): the SF star glyph carries extra
                        // whitespace below its optical center (offsetY).
                        IconBox(systemName: FavoriteSymbol.state(songFavorited),
                                size: 32,
                                font: .system(size: Design.NowPlaying.favoriteIconFont, weight: .semibold),
                                offsetY: -0.75)
                            .playerGlyph(in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(songID == nil)
                    // 3-dot circle: TAP opens a context-menu-style list with
                // Favorite/Unfavorite and Add to Playlist for the current song.
                // 3-dot menu as a real UIButton: the ONLY way to host the
                // draggable speed/sleep sliders inside the menu
                // (UICustomViewMenuElement). Tap = menu; rows mirror the old
                // SwiftUI menu. See DotMenuButton.
                DotMenuButton(
                        favorited: songFavorited,
                        enabled: songID != nil && currentTrack != nil,
                        onToggleFavorite: {
                            if let currentTrack { LibraryState.shared.apply(.favoriteToggled(currentTrack)) }
                        },
                        onAddToPlaylist: {
                            if let track = currentTrack { AddToPlaylist.present([track]) }
                        },
                        onTrackInfo: {
                            if let track = currentTrack { infoTrackItem = track }
                        },
                        plain: true,
                        track: currentTrack,
                        navRows: { artistMenuRows(albumSymbol: "music.note.square") }
                    )
                .frame(width: Design.Control.small, height: Design.Control.small)
                .playerGlyph(in: Circle())
                // Original D5 presentation: a genuine SwiftUI popover with
                // the view's own ideal size — single glass by nature.
                // Item-based so it can never open empty.
                .popover(item: $infoTrackItem) { track in
                    TrackInfoPopoverView(track: track, in: LibraryState.shared.queueSongs)
                        .presentationCompactAdaptation(.popover)
                }
                }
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
                                .popoverTip(isOpen && !showQueue ? npTips.currentTip as? NowPlayingSwipeTip : nil, arrowEdge: .bottom)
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
                                .popoverTip(isOpen && !showQueue ? npTips.currentTip as? ArtistMenuTip : nil, arrowEdge: .top)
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

    private func titleRow(compact: Bool = false) -> some View {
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

    private var artSlot: some View {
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
                ArtworkView(url: artworkURL, size: Design.NowPlaying.artSlotSide, dimmed: artworkDimmed)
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
            } else {
                // Neutral placeholder via the shared view (nil URL) — a
                // single call, no inference load, never the debug asset.
                ArtworkView(url: nil, size: Design.NowPlaying.artSlotSide)
            }
        }
    }

    /// Native morph: the full layout's art slot at the art's VISUAL size (342 playing,
    /// 249.33 paused). Outside artFlight's scaleEffect so the frame is the real one.
    @ViewBuilder private var nativeArtSource: some View {
        if let m = nativeMorph, nativeMorphActive {
            let side: CGFloat = isPlaying ? 342 : 249.33
            Color.clear.frame(width: side, height: side)
                .matchedGeometryEffect(id: NativeMorph.artID, in: m.namespace,
                                       isSource: m.state.style == .fullScreen)
        }
    }

    /// Native morph: THE artwork (animated cover included), following the active slot
    /// (mini player slot or `nativeArtSource`) like the reference app's ArtworkView (isSource: false).
    @ViewBuilder private var nativeArtFollower: some View {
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

    /// The art slot + its full flight chain (hide/show, geometry publish,
    /// shadow, play-zoom, queue choreography) WITHOUT the portrait top
    /// padding — portrait and landscape share it, each adding its own.
    private var artFlight: some View {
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
            // was never decoded from the original shaders. gs4/backgroundLayer have
            // no artwork texture and no UI-layer bleed term, so the only
            // evidence for it was a band diff that 45T showed the field model
            // cannot separate from its own residual. On device it read as the
            // cover's own white/amber shapes showing through as blobs.
            //
            // If a bleed is ever wanted again it needs a captured reference,
            // not a guess — see GOAL.md ROUND 45T for the blocked measurement.
            Group { if nativeMorphActive { Color.clear.frame(width: Design.NowPlaying.artSlotSide, height: Design.NowPlaying.artSlotSide) } else { artSlot } }
            // ANIMATION SPEC (now-playing-animation.md): during the open/
            // dismiss transition the art is carried by the window-level
            // ArtMorphController (curved path, never clipped, above glass and
            // blur) — the in-view art hides for that window and takes over
            // exactly at the fullscreen boundary. (The old framework
            // .popupTransitionTarget() hook never engaged for a SwiftUI
            // custom bar and is replaced by the custom morph.)
            .hiddenPastDismissLanding()
            // The morph's END frame: the art slot's REAL on-screen VISUAL
            // box. Round 7 root cause (device log): the reported global frame
            // ALREADY includes the play-zoom transform when playing (~342pt);
            // the old code multiplied AGAIN (→470pt), the npArtFrame
            // validator rejected those boxes, and the morph stranded at the
            // paused 249.33 size — "doesn't adapt to the expanded album art
            // size". Trust the larger of the reported size and the expected
            // play-zoom floor (queue state excluded: there the art is the
            // small ~98pt header slot and must land there).
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { f in
                lastArtFrame = f
                publishArtEndpoint()
            }
            .onChange(of: isPlaying) { _, _ in publishArtEndpoint() }
            .onChange(of: showQueue) { _, _ in publishArtEndpoint() }
            .onAppear { publishArtEndpoint() }
            // Shadow fades, never pops: mid-flight the overlay carries the
            // shadow (or none, when the tick path flies) — the in-view one
            // eases out at flight start and back in at landing, so the
            // handoff reads as one continuous shadow. Driven by a deferred
            // mirror (next frame), NOT by the flag directly: the flag flips
            // in the same tick as the art hide, and sharing that transaction
            // stretched the art's 1-frame hide into a visible fade-out.
            // TEST 1i (owner): with the framework transition the shadow rides the art and
            // never fades in. Minimized (paused) art = half the shadow (0.2 vs 0.4).
            // Flattened first: otherwise the static art and the animated cover each cast one, and
            // the doubled shadow (measured 0.38 for 0.2) jumped against the flight's at landing.
            .compositingGroup()
            // Paused values fitted to the reference screenshot; the flight mirrors both in amrRunArtShadow.
            .shadow(color: .black.opacity(amrFrameworkTransition
                                          ? (isPlaying ? 0.4 : 0.1)
                                          : (shadowLanded ? 0.4 : 0)),
                    radius: isPlaying ? 30 : 6, y: isPlaying ? 10 : 5)
            // 0.001, not 0: SwiftUI stops hit-testing at 0 and the tap on the cover opens Vitrine.
            .opacity(fullBleedActive && !tallExiting ? 0.001 : 1)
            // Faded with the tall cover only while Now Playing is open: a fade started while it was
            // closed froze part way off screen and left the art dim after the flight.
            .animation(isOpen ? Self.coverSwap : nil, value: fullBleedActive)
            .animation(isOpen ? Self.coverSwap : nil, value: tallExiting)
            .animation(.easeOut(duration: 0.35), value: shadowLanded)
            .animation(.bouncy, value: isPlaying)
            .onChange(of: transition.transitioning) { _, inFlight in
                shadowTask?.cancel()
                shadowTask = Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 16_000_000)
                    guard !Task.isCancelled else { return }
                    shadowLanded = !inFlight
                }
            }
                // ONE scaleEffect only: nested scale effects multiply — with the
                // play-zoom (342/249.33) stacked on the queue shrink (72/249.33)
                // the art rendered ~99pt wide in queue state and overlapped the
                // header text.
                // Landscape shrink folds into the SAME scaleEffect (never a
                // second one — nested scales multiply invisibly).
                .scaleEffect((showQueue
                             ? 72.0 / 249.33
                             : (isPlaying ? 342.0 / 249.33 : 1)) * artScaleFactor)
                // Owner: a basic SwiftUI bounce on pause/unpause.
                .animation(.bouncy, value: isPlaying)
                .offset(x: showQueue ? queueArtShift.width : 0, y: showQueue ? queueArtShift.height : 0)
                // Vitrine entry: a plain tap on the cover opens the animated
                // fullscreen art + synced lyrics. Guarded to the Now Playing
                // state (queue owns taps while open) and to real tracks.
                // Safe beside the skip layer: taps never travel far enough to
                // arm a skip, and the art slot holds no other tap action.
                .onTapGesture {
                    if let videoPlayer, !showQueue {
                        MusicVideoScreen.open(videoPlayer)
                        return
                    }
                    #if DEBUG
                    if currentTrack != nil && !showQueue { showVitrineFullscreen = true }
                    #endif
                }

                // Scroll-collapse (IMG_2457): once the queue list scrolls down,
                // the compact header — including the flying album art — folds
                // away so the pills rise to the top and more rows show. The
                // art fades + slides up out of the way with the header.
                // FIX(queue-collapse): the art used to slide -72pt UP while
                // fading — it visibly flew across the (also collapsing)
                // header text and vanished mid-air. But when the header
                // collapses its slot EMPTIES (text/buttons fold away in the
                // same 0.22s), so the art can simply dissolve in place with
                // a small upward drift — no crossing, no clipping, and the
                // timing now matches every other collapse piece exactly.
                .opacity(showQueue && queueCollapsed ? 0 : 1)
                .offset(y: showQueue && queueCollapsed ? -8 : 0)
                .animation(.easeOut(duration: 0.22), value: queueCollapsed)
                // SILKY ART FLIGHT: a fast spring carries the art into the
                // header slot — gentle acceleration off the tap, and no hard
                // stop at the landing (the old linear glide snapped to rest).
                // Settles ~0.26s, matching the measured reference recording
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
    }

    /// Portrait stack: the traced single column, verbatim.
    private var portraitStack: some View {
        VStack(spacing: 0) {
            // drag bar box: 495,159 180x15 -> 60x5pt, top at y=53.
            dragBar
            artFlight
                .overlay { nativeArtSource }
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { artRest = $0 }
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
            .overlay { incomingBar }
            .offset(x: barSlide)
            .padding(.top, commentsOpen ? Self.commentsOpenDrop : 0)
            .animation(.spring(response: 0.3, dampingFraction: 0.85), value: commentsOpen)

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
                .opacity(commentsOpen ? 0 : 1)
                .allowsHitTesting(!commentsOpen)
                .animation(.easeOut(duration: 0.2), value: commentsOpen)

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
    private var landscapeStack: some View {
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

    @ViewBuilder private var tallCoverLayer: some View {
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

    var body: some View {
        Group {
            if isLandscapeNP { landscapeStack } else { portraitStack }
        }
        // Native morph: the full-player UI shows only in .fullScreen (the art is not in here).
        .opacity(nativeMorphActive && nativeMorph?.state.style != .fullScreen ? 0 : 1)
        // Landed = open AND the measured flight position at the top (the
        // `transitioning` flag lags a few frames, which flashed before).
        .frame(minHeight: 0, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .coordinateSpace(.named(Self.space))
        .overlay { nativeArtFollower }
        // Now Playing lives in LNPopup's own hosting controller: give its tips the style too.
        .tipViewStyle(CenteredIconTipStyle())
        .tipBackground(Color.clear)
        .animation(.easeInOut(duration: 0.45), value: fullBleedActive)
        .task(id: TallCoverKey.of(album: currentTrack?.albumTitle, artist: currentTrack?.coverArtist ?? "", disc: currentTrack?.coverDisc ?? 1, animated: modSettings.animatedCovers)) {
            // The old cover stays until the next is known, then they crossfade (like the backdrop).
            var found: URL?
            if modSettings.animatedCovers, let track = currentTrack, let album = track.albumTitle, !album.isEmpty {
                // Saved on disk: swap now, before the static cover gets a frame on screen.
                let artist = track.coverArtist
                if let cached = Covers.albumMotionNow(
                    albumTitle: album, artist: artist, type: "tall", disc: track.coverDisc), cached != tallCoverURL {
                    withAnimation(Self.coverSwap) { tallExiting = false; tallCoverURL = cached }
                }
                found = await Covers.albumMotion(
                    albumTitle: album, artist: track.coverArtist, type: "tall",
                    storeID: track.appleStoreID, disc: track.coverDisc)
            }
            guard !Task.isCancelled else { return }
            guard found != tallCoverURL else {
                if tallExiting { withAnimation(Self.coverSwap) { tallExiting = false } }
                return
            }
            if found == nil, tallCoverURL != nil, isOpen {
                // Tall -> static: crossfade, then drop the video.
                await withCheckedContinuation { faded in
                    withAnimation(Self.coverSwap, completionCriteria: .removed) {
                        tallExiting = true
                    } completion: {
                        faded.resume()
                    }
                }
                guard !Task.isCancelled else { return }
                tallCoverURL = nil
                tallExiting = false
                return
            }
            withAnimation(Self.coverSwap) {
                tallExiting = false
                tallCoverURL = found
            }
        }
        .onChange(of: videoPlayer.map(ObjectIdentifier.init)) { _, _ in
            MusicVideoScreen.follow(videoPlayer)
        }
        .onChange(of: fullBleedActive, initial: true) { _, now in
            FrameVideoSource.fullBleedActive = now
            amrCoverLog("fullBleed=\(now) tall=\(tallCoverURL?.lastPathComponent ?? "nil")")
        }
        .onChange(of: tallCoverURL) { old, new in
            amrCoverLog("tall \(old?.lastPathComponent ?? "nil") -> \(new?.lastPathComponent ?? "nil") track=\(currentTrack?.title ?? "nil")")
        }
        // Horizontal swipes are owned by a UIKit pan installed on the popup
        // CONTENT VIEW itself (see LNPopupSkipInstaller in ContentView's
        // popupContentViewCustomizer). Attaching it here via SwiftUI gestures
        // cannot work: the popup's dismiss pan REQUIRES every other pan to
        // fail first when open, and LNPopupController even appends its
        // dismissal handler to pans inside this content area — so a SwiftUI
        // swipe here either starved forever or literally dismissed the
        // popover on a horizontal swipe.
        // Animated artwork backdrop: the palette-drawn living mesh gradient
        // (the reference app's fullscreen field). This is the CHEAP version — the
        // native GPU MeshGradient alone, no 36pt blur / drawingGroup
        // re-raster (the old combo re-rendered every frame, stuttered behind
        // the pull-to-dismiss drag, and read as liquid glass). The mesh
        // already smooths its colors; the wash (saturation/brightness/veil)
        // keeps it looking like the reference app's muted field.
        .background {
            // ANIMATION SPEC (now-playing-animation.md): dismissal stack —
            // glass UNDER blur (Q21). The GlassPane is the liquid-glass
            // surface: 100% through every visible transition moment, 0
            // exactly at fullscreen (Q35), 100% again the instant dismissal
            // starts (Q19). The ChoreographedBackdrop IS the background
            // blur — one continuous ease-in (p²), square during every
            // visible transition moment, and it STAYS as the fullscreen
            // background after the glass switch (Q12/Q34). Both live inside
            // the popup content view, so they ride its motion with the NP UI
            // and their top edges line up (Q6/Q7/Q38).
            ZStack {
                // Backdrop + tall cover are ONE piece: in full-bleed the open/close flight
                // morphs it (screen-sized) to the bar thumb, under the UI.
                ZStack(alignment: .topLeading) {
                    ChoreographedBackdrop(
                        artworkURL: artworkURL,
                        // No bundled debug art: empty falls back to the
                        // shader's flat gray (BackdropEngine guards !isEmpty).
                        fallbackName: "",
                        audioFileURL: backdropAudioURL,
                        // Native path: the reference app pauses the backdrop unless expanded + full screen.
                        isPlaying: isPlaying && (nativeMorph.map { $0.state.backdropRuns } ?? true),
                        isOpen: isOpen)
                    tallCoverLayer
                }
                .popupTransitionTarget(fullBleedActive)
                .animation(.easeInOut(duration: 0.45), value: fullBleedActive)
                // Native path: the blur fades in with the style flip (sheet spring) over the glass.
                .opacity(nativeMorphActive && nativeMorph?.state.style != .fullScreen ? 0 : 1)
            }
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
            // Portrait only: in landscape the 552pt band covers the whole
            // screen and eats every tap — the art box carries its own
            // anchor there (see landscapeStack).
            if !isLandscapeNP {
            SkipSwipeAnchor(gate: skipGate,
                            // Next arms when a card exists — or under
                            // repeat-one (commits replay the current track
                            // and glide home). Previous always arms on a
                            // loaded track (restarts under 2s, wraps under
                            // repeat-all — same rules as skipToPrevious).
                            canSkipNext: swipeNext != nil || repeatOne,
                            canSkipPrevious: currentTrack != nil)
                .frame(maxWidth: .infinity)
                .frame(height: LNPopupSkipGate.swipeBandBottom)
            }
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
                sourceLabel: queueSourceLabel,
                onPlayUpNext: onPlayUpNext,
                history: history,
                onClearHistory: onClearHistory,
                onPlayHistory: onPlayHistory,
                tab: $queueTab,
                currentTrack: currentTrack,
                clock: clock,
                onSeek: onScrub,
                menuNavRows: { artistMenuRows(albumSymbol: "music.note.square") },
                showsComments: SongComments.enabled,
                onComments: { showPane(.comments) },
                onOpenFullHistory: {
                    NowPlayingClose.now()
                    AppRouter.shared.tab = .radio
                }
            )
            .frame(maxHeight: paneBottom, alignment: .top)
            .mask(alignment: .top) { Color.black }
            // Hidden queue state must never intercept: in landscape this
            // frame covers the whole screen and would eat every tap.
            .allowsHitTesting(showQueue)
            .ignoresSafeArea(.container, edges: .top)
        }
        .onAppear {
            // Seed the mirrored text on first appearance (no animation).
            if shownTitle.isEmpty {
                shownTitle = song.title
                shownArtists = artists
            }
            skipGate.isEnabled = true
        }
        // Reset scroll-collapse whenever the queue closes (the header art
        // must come back).
        .onChange(of: showQueue) { _, shown in
            // While the queue is open the whole screen is the queue list, so
            // horizontal swipes must not skip — the list owns its scrolling.
            skipGate.isEnabled = !shown
            if !shown { queueCollapsed = false }
        }
        .onChange(of: commentsKey, initial: true) { _, _ in
            songComments.load(songKey: incomingKey, duration: duration)
        }
        .onChange(of: incomingKey, initial: true) { _, _ in
            // The player moved on: warm lyrics for the new track and its
            // neighbours so the lyrics button's state is never stale.
            prefetchLyrics()
        }
        .onChange(of: incomingKey) { _, newKey in
            // The player advanced (art swipe, bar paging, transport button,
            // or auto-next): animate the OLD text out and the NEW text in.
            guard newKey != shownTextKey else { return }
            amrCoverLog("SKIP NP landed commitInFlight=\(commitInFlight)")
            // Commit landing: the pose already parked the preview card at
            // center — snap the base to the REAL track instantly (no
            // crossfade back) and drop the pose. When the preview was right
            // this resolves invisibly.
            if commitInFlight {
                shownTitle = song.title
                shownArtists = artists
                commitPreview = nil
                skipGate.dragging = false
                skipGate.dragDirection = nil
                skipGate.lastArmedDirection = nil
                skipGate.commitToken = 0
                oldSlide = 0
                // dragX = 0 fires the $dragX handler synchronously; with
                // commitInFlight still true its guard skips the "released
                // early" spring-back, which otherwise slid the landed title in
                // from the opposite side. Clear the flag only afterwards.
                skipGate.dragX = 0
                commitInFlight = false
                poseWaitsForLoad = false
                return
            }
            performTextSwap()
        }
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
                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                    oldSlide = 0
                } completion: {
                    guard !skipGate.dragging, skipGate.dragDirection == nil else { return }
                    skipGate.lastArmedDirection = nil
                    retreating = false
                    oldSlide = 0
                }
                return
            }
            let sign: CGFloat = dx < 0 ? -1 : 1
            let mag = abs(dx)
            let damped = mag <= 200 ? mag : 200 + (mag - 200) * 0.2
            oldSlide = sign * damped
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
            NowPlayingSwipeTip().invalidate(reason: .actionPerformed)
            let dir = skipGate.dragDirection ?? .next
            // Eager same-track outcomes: fold home through the normal
            // spring-back path, then run the transport (which restarts or
            // replays the same track — key never changes, so no flip, no
            // correction flash).
            // - previous well into the song restarts the current track
            // - repeat-one next replays the current track
            if (dir == .previous && clock.time > 3.0) || (dir == .next && repeatOne)
            {
                skipGate.dragDirection = nil
                skipGate.dragging = false
                skipGate.dragX = 0
                skipGate.commitToken = 0
                if dir == .next { onNext() } else { onPrevious() }
                return
            }
            commitInFlight = true
            let serial = commits.next()
            amrCoverLog("SKIP swipe commit")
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
            }
            // Fire the transport NOW so the real track lands ASAP (local
            // tracks land in ms and the pose resolves invisibly).
            if dir == .next { onNext() } else { onPrevious() }
            // Timeout: nothing landed (slow resolve that outlasts the pose,
            // or a failed skip) — drop the pose and glide home truthfully.
            // 2.5s: a search track resolves its stream first, and landing after 1.2s fell through
            // to the plain swap, which crossfades the text.
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                guard commitInFlight, commits.holds(serial) else { return }
                guard SongLoading.shared.song == nil else {
                    poseWaitsForLoad = true
                    return
                }
                dropCommitPose()
            }
        }
        .onReceive(SongLoading.shared.$song) { loading in
            guard loading == nil, poseWaitsForLoad else { return }
            poseWaitsForLoad = false
            guard commitInFlight else { return }
            dropCommitPose()
        }
        // Pull-to-dismiss is handled ENTIRELY by the popup's own pan (the
        // skip layer's recognizer fails on vertical drags and hands the touch
        // back), so the WHOLE popover — content, chrome, everything — moves
        // together 1:1. No internal offset: moving only the SwiftUI content
        // inside the staying-put popover was the wrong/laggy feel.
        .sheet(item: $cleanTrack) { track in
            CleanSongSheet(track: track)
        }
        // Vitrine animated fullscreen album art (catalog motion cover,
        // fluid fallback) with time-synced lyrics over it. Clock-observed so
        // the sung line tracks the music; seek goes through the real scrub.
        #if DEBUG
        .fullScreenCover(isPresented: $showVitrineFullscreen) {
            if let track = currentTrack {
                VitrineNowPlayingHost(
                    track: track,
                    clock: clock,
                    onSeek: onScrub,
                    onClose: { showVitrineFullscreen = false },
                    prefetchNext: LibraryState.shared.upNextSongs.first
                )
            }
        }
        #endif
    }

    // MARK: - Art swipe → text swap

    /// Swap the mirrored text inside an animation so the old block slides out
    /// and the new one slides in (matching the popup bar's text animation).
    private var barSlide: CGFloat {
        guard dragMode else { return 0 }
        return oldSlide * barRowWidth / (Self.textWindowWidth + Self.swipeTextGap)
    }

    @ViewBuilder private var incomingBar: some View {
        if dragMode, barRowWidth > 0,
           let dir = skipGate.dragDirection ?? skipGate.lastArmedDirection,
           let next = commitInFlight ? commitPreview : (dir == .next ? swipeNext : swipePrevious) {
            PlaybackBarRow(clock: restClock, duration: 0, isPlaying: false, onScrub: { _ in },
                           songKey: "\(next.title)|\(next.artists)")
                .offset(x: dir == .next ? barRowWidth : -barRowWidth)
                .allowsHitTesting(false)
        }
    }

    private func dropCommitPose() {
        poseWaitsForLoad = false
        commitInFlight = false
        commitPreview = nil
        skipGate.dragDirection = nil
        skipGate.dragging = false
        skipGate.dragX = 0
    }

    private func performTextSwap() {
        let newTitle = song.title
        let newArtists = artists
        withAnimation(.easeOut(duration: 0.28)) {
            shownTitle = newTitle
            shownArtists = newArtists
        }
    }

}

@MainActor
enum MusicVideoScreen {
    private static weak var shown: AVPlayerViewController?

    static func open(_ player: AVPlayer) {
        guard shown == nil, let top = TopController.shown else { return }
        let screen = AVPlayerViewController()
        screen.player = player
        screen.updatesNowPlayingInfoCenter = false
        screen.allowsPictureInPicturePlayback = false
        screen.modalPresentationStyle = .fullScreen
        shown = screen
        top.present(screen, animated: true)
    }

    static func follow(_ player: AVPlayer?) {
        guard let screen = shown, screen.player !== player else { return }
        if let player {
            screen.player = player
        } else {
            screen.dismiss(animated: true)
        }
    }
}
