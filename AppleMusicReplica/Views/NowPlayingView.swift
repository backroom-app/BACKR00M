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
    /// black, so a video plays here rather than handing the user to Apple Music.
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
    /// Re-renders the bottom row when a lyrics lookup lands (see `prefetchLyrics`).
    @ObservedObject private var lyricsAvailability = LyricsService.availability
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var pendingAdd: PendingPlaylistAdd?
    /// Captured at tap time so Track Info can never open empty.
    @State private var infoTrackItem: MediaItem?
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
    /// Apple's tall animated cover for this album, when it has one. It replaces the square art:
    /// full-screen behind the UI, shrunk (center-cropped) into the queue/lyrics header slot.
    @State private var tallCoverURL: URL?
    @State private var airplayPressed = false
    /// Tall -> static: the tall video fades out in place as the square fades in.
    @State private var tallExiting = false
    /// Page opened from the artist menu.
    @State private var destination: TrackDestination?
    /// Volume while dragged. Writing the player's published volume on every touch event re-rendered
    /// the whole player and drove the system slider per event, so the drag lagged the finger.
    @State private var volumeDrag: CGFloat?
    @State private var volumePushedAt = Date.distantPast
    @ObservedObject private var modSettings = ModSettings.shared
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
        let position = player.queuePosition
        if player.queue.indices.contains(position + 1) { tracks.append(player.queue[position + 1]) }
        if player.queue.indices.contains(position - 1) { tracks.append(player.queue[position - 1]) }
        LyricsService.prefetch(tracks)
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
                    Image(systemName: "backward.fill")
                        .font(.system(size: 29.9))
                        .frame(width: 39.7, height: 22.7)
                        // Same tap pulse as play/pause (shrink on tap, spring
                        // back on release) — no travel, no press circle, no
                        // icon swap.
                        .scaleEffect(pulsePrev ? 0.8 : 1.0)
                        .animation(.spring(response: 0.22, dampingFraction: 0.6), value: pulsePrev)
                }
                .buttonStyle(.plain)
                .offset(y: -0.5)
                .padding(.trailing, 69.67) // gives Apple's 73 ink gap, play and pause alike
                Button(action: { firePulse(\.pulsePlay); onTogglePlay() }) {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        // FIX(np-pause): official pause ink 39.67pt -> 49.0. Frame stays
                        // 35.7 (no clip, layout-neutral). Play is smaller: Apple's ink
                        // is 31.67 x 35.67, and 49 drew it 36 x 40.33.
                        .font(.system(size: isPlaying ? 49.0 : 43.3))
                        .frame(width: 31.7, height: 35.7)
                        // Built-in play↔pause morph (the disappear/appear):
                        // the replace symbol effect at 2x (Apple Music's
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
                .padding(.trailing, 69.66) // gives Apple's 69.33 ink gap
                Button(action: { firePulse(\.pulseNext); onNext() }) {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 29.9))
                        .frame(width: 39.7, height: 22.7)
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
            .padding(.top, compact ? 0 : 42.64)
    }

    /// Apple's artist-line menu: each row names where it goes underneath.
    private func artistMenuRows() -> [UIMenuElement] { artistMenuRows(albumSymbol: "square.stack") }

    /// The 3-dot menu draws Go to Album with a note-in-square; the artist menu uses square.stack.
    private func artistMenuRows(albumSymbol: String) -> [UIMenuElement] {
        guard let track = currentTrack else { return [] }
        var rows: [UIMenuElement] = []
        if let album = track.albumTitle, !album.isEmpty {
            rows.append(UIAction(title: "Go to Album", subtitle: album,
                                 image: UIImage(systemName: albumSymbol) ?? UIImage(systemName: "square.stack")) { _ in
                Task { destination = await TrackDestination.album(for: track) }
            })
        }
        rows.append(UIAction(title: "Go to Artist", subtitle: track.artistName,
                             image: UIImage(systemName: "microphone.dynamic.on.stand")
                                ?? UIImage(systemName: "music.mic")) { _ in
            Task { destination = await TrackDestination.artist(for: track) }
        })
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
                Image(systemName: "speaker.fill")
                    .font(.system(size: 14.2))
                    // FIX(speaker-white): full white whenever the volume bar is
                    // expanded (traced Apple behavior) — playback state only
                    // dims the collapsed row.
                    .foregroundStyle(.white.opacity(volExpanded ? 1.0 : 0.45))
                    .blendMode(.plusLighter)
                    // Grow OUTWARD, away from the bar: the bar-facing edge stays
                    // put (anchor trailing) so expansion pushes toward the screen
                    // edge, not into the slider.
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 1, y: 0.5))
                    .frame(width: 8.3, height: 12.3)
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
                .padding(.leading, 8)
                .padding(.trailing, 7.33)
                Image(systemName: "speaker.wave.3.fill")
                    .font(.system(size: 13.9))
                    // FIX(speaker-white): full white whenever the volume bar is
                    // expanded (traced Apple behavior) — playback state only
                    // dims the collapsed row.
                    .foregroundStyle(.white.opacity(volExpanded ? 1.0 : 0.45))
                    .blendMode(.plusLighter)
                    // Grow OUTWARD, away from the bar (anchor leading here so
                    // the bar-facing edge stays put and it pushes right).
                    .scaleEffect(volExpanded ? 1.35 : 1, anchor: UnitPoint(x: 0, y: 0.5))
                    .frame(width: 18.3, height: 13.7)
            }
            .padding(.leading, 35)
            .padding(.trailing, 34.37)
            // FIX(bar-push): the bar slot is now always 17.33 tall (was 13.7
            // when collapsed) — shave 1.8pt here and 1.8pt above the bottom
            // row so every row keeps its traced position.
            // FIX(np-gap1): measured transport->volume centre gap 83.5 vs 85.5
            // official -> +2.0 here (was 56.37).
            .padding(.top, compact ? 0 : 61.37)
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
                        // Active (Apple): the disc and the quotes are filled; the bubble, outline
                        // and all, is open.
                        .background(
                            Circle()
                                .fill(.white.opacity(0.6))
                                .frame(width: 38, height: 38)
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
                        // Apple swaps the two states instantly; showPane's animation faded them.
                        .transaction { $0.animation = nil }
                        // FIX(lyrics-tap): the glyph frame (~22x21) was the
                        // whole hit area, next to the queue button's 44pt
                        // circle — the button felt dead. The hit shape expands
                        // past its bounds WITHOUT any overlay: an overlaying
                        // Color.clear hit-tests ABOVE the button and steals
                        // every tap (that's what broke the button outright).
                        // Inset(-11) widens the shape to ~44pt with zero
                        // layout change.
                        .contentShape(Rectangle().inset(by: -11))
                }
                .buttonStyle(DimPressStyle())
                .disabled(currentTrack == nil)
    }

    /// Semibold: Apple's bubble stroke measured 1.34x ours at regular (IMG_0404).
    private func lyricsGlyph(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 20.6, weight: .semibold))
            .frame(width: 22.3, height: 21)
    }

    private var airplayButton: some View {
                // glyph — taps open the system AirPlay menu. The picker is
                // near-invisible (opacity keeps hit-testing alive) so the
                // traced glyph stays pixel-exact.
                ZStack {
                    Image(systemName: "airplay.audio")
                        .font(.system(size: 20.3))
                        .foregroundStyle(.white.opacity(0.56))
                        .blendMode(.plusLighter)
                        .frame(width: 44, height: 44)
                        .opacity(airplayPressed ? DimPressStyle.pressedOpacity : 1)
                        .animation(.easeOut(duration: 0.08), value: airplayPressed)
                    AirPlayRoutePicker(pressed: $airplayPressed)
                        .frame(width: 44, height: 44)
                        .opacity(0.02)
                }
                .contentShape(Rectangle())
                .accessibilityLabel("AirPlay")
    }

    private var queueButton: some View {
                Button(action: { showPane(.queue) }) {
                    Image(systemName: "list.bullet")
                        .font(.system(size: 21.0))
                        .foregroundStyle(showQueue && queueTab == .queue
                                         ? .black.opacity(0.75) : .white.opacity(0.45))
                        .blendMode(showQueue && queueTab == .queue ? .normal : .plusLighter)
                                                .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(.white.opacity(showQueue && queueTab == .queue ? 0.6 : 0))
                                .frame(width: 38, height: 38)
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
                .padding(.leading, 81.1) // FIX(np-row): left-centre ink gap
                queueButton
                .padding(.leading, 70.0) // FIX(np-row): centre-right ink gap
            }
            .foregroundStyle(.white)
            .buttonStyle(.plain)
            .padding(.leading, 10.6) // FIX(np-row): re-centre asymmetric row
            // FIX(bar-push): matches the 1.8pt shave above the volume row.
            // FIX(np-gap2): measured volume->bottom centre gap 54.0 vs 43.85
            // official -> -10.15 here (was 23.37, already incl. 1.8 bar-push shave).
            .padding(.top, compact ? 8 : 21.05)
            .padding(.bottom, compact ? 0 : 56.67) // trace bottom row ends 2362px; screen 2532px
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
        RoundedRectangle(cornerRadius: 2.5)
            .fill(.white.opacity(0.28))
            .frame(width: 60, height: 4)
            .blendMode(.plusLighter)
            .padding(.top, 54)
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
                HStack(spacing: 16) {
                    // Favorite star for the CURRENT song (per-track, persisted).
                    Button {
                        if let currentTrack { favorites.toggle(currentTrack) }
                    } label: {
                        // Semibold: Apple's stroke measured 1.29x ours at regular (IMG_0404).
                        // FIX(star-center): the SF star glyph carries extra
                        // whitespace below its optical center (offsetY).
                        IconBox(systemName: songFavorited ? "star.fill" : "star",
                                size: 32,
                                font: .system(size: 20.5, weight: .semibold),
                                offsetY: -0.75)
                            .foregroundStyle(.white)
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
                            if let currentTrack { favorites.toggle(currentTrack) }
                        },
                        onAddToPlaylist: {
                            if let track = currentTrack { pendingAdd = PendingPlaylistAdd(items: [track]) }
                        },
                        onTrackInfo: {
                            if let track = currentTrack { infoTrackItem = track }
                        },
                        plain: true,
                        track: currentTrack,
                        navRows: { artistMenuRows(albumSymbol: "music.note.square") }
                    )
                .frame(width: 32, height: 32)
                // Original D5 presentation: a genuine SwiftUI popover with
                // the view's own ideal size — single glass by nature.
                // Item-based so it can never open empty.
                .popover(item: $infoTrackItem) { track in
                    TrackInfoPopoverView(track: track, in: player.queue)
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
                VStack(alignment: .leading, spacing: 0.9) {
                    // BASE text — ALWAYS mounted, NEVER hidden. Touch-down used
                    // to swap in overlay copies, remounting MarqueeText and
                    // snapping mid-scroll long titles back to 0 (the "reset
                    // from the opposite direction"). Now the same instances
                    // ride the finger via offset; only the incoming card
                    // mounts/unmounts. Non-drag swaps (transport button /
                    // auto-next) animate via .id + .transition as before.
                    // The badge sits right after the text; a long title scrolls in what's left of the window.
                    let explicit = currentTrack?.isExplicit == true
                    let titleWidth = Self.textWidth(shownTitle, size: 20, weight: .semibold).rounded(.up)
                    let badgedWindow = Self.textWindowWidth - 21.67
                    HStack(spacing: 6.67) {
                        MarqueeText(text: shownTitle, size: 20, weight: .semibold, color: .white,
                                    restInset: 32.67,
                                    visibleWidth: explicit ? min(titleWidth, badgedWindow) : Self.textWindowWidth,
                                    // A window hugging a short badged title must not fade its last letters.
                                    edgeFade: explicit && titleWidth <= badgedWindow ? 0 : 18,
                                    resetTrigger: isOpen)
                        if explicit {
                            ExplicitBadge(width: 15, height: 14.67, cornerRadius: 3, fontSize: 11.1,
                                          fill: .white.opacity(0.85))
                        }
                    }
                        .frame(height: 23.555, alignment: .top)
                        // Onboarding: on the title, which is always visible (in tall-cover mode
                        // the square art is hidden, and the tip pointed at nothing near the top);
                        // anchored to the title's own width so the arrow hits its middle.
                        .overlay(alignment: .topLeading) {
                            Color.clear
                                .frame(width: min(titleWidth, Self.textWindowWidth), height: 23.555)
                                .allowsHitTesting(false)
                                .popoverTip(isOpen && !showQueue ? npTips.currentTip as? NowPlayingSwipeTip : nil, arrowEdge: .bottom)
                        }
                    // Apple's secondary controls ADD a fixed brightness to whatever is behind them
                    // Additive (plusLighter), like every translucent Now Playing control.
                    let artistWidth = Self.textWidth(shownArtists, size: 19.85, weight: .regular)
                    // A name that fits is drawn by the menu button itself (so it lifts like the
                    // 3-dot when the menu opens); a scrolling one stays with the marquee.
                    // Always the SwiftUI marquee (additive like every other
                    // translucent control). The UIKit button's own label never
                    // rendered its plusL filter, so the artist alone stayed
                    // plain; the button is now only the tap target.
                    let artistInButton = false
                    MarqueeText(text: shownArtists, size: 19.85, weight: .regular, color: .white.opacity(0.45),
                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                        .frame(height: 22.377, alignment: .top)
                        .blendMode(.plusLighter)
                        .opacity(artistInButton ? 0 : 1)
                        // Tip anchored to the NAME's width (the marquee's frame is the whole
                        // 240pt window, so the arrow missed the middle of short names).
                        .overlay(alignment: .topLeading) {
                            Color.clear
                                .frame(width: min(artistWidth, 240.33), height: 22.377)
                                .allowsHitTesting(false)
                                .popoverTip(isOpen && !showQueue ? npTips.currentTip as? ArtistMenuTip : nil, arrowEdge: .top)
                        }
                        // Tap the artist: Apple's Go to Album / Go to Artist menu. Covers the text only.
                        .overlay(alignment: .topLeading) {
                            TapMenuButton(children: artistMenuRows,
                                          text: artistInButton ? shownArtists : nil,
                                          fontSize: 19.85, whiteAlpha: 0.45)
                                .frame(width: min(artistWidth, 240.33))
                                .simultaneousGesture(TapGesture().onEnded {
                                    ArtistMenuTip().invalidate(reason: .actionPerformed)
                                })
                                // The skip-swipe band covers this line; it lets taps here through.
                                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                                    skipGate.artistTapRect = $0
                                }
                        }
                }
    }

    /// Incoming drag card column, split out of `titleRow` (solver timeout).
    private func incomingTitleColumn(next: SwipePreview) -> some View {
                                VStack(alignment: .leading, spacing: 0.9) {
                                    MarqueeText(text: next.title, size: 20, weight: .semibold, color: .white,
                                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                                            .frame(height: 23.555, alignment: .top)
                                    MarqueeText(text: next.artists, size: 19.85, weight: .regular, color: .white.opacity(0.45),
                                                restInset: 32.67, visibleWidth: 240.33, resetTrigger: isOpen)
                                            .frame(height: 22.377, alignment: .top)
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
                .transition(textTransition)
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
            }
            .padding(.leading, 32)
            .padding(.trailing, 32)
            .padding(.top, compact ? 0 : 90.33)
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
    }

    /// Queue-header roundness: the flight shrinks the art by 72/249.33,
    /// which would shrink its 10pt corners to ~2.9 (square-ish). Compensate
    /// so the header art keeps the same 10pt look — the shrink flipped to
    /// the same proportions. Exact in every orientation: the queue keeps
    /// the portrait stack (isLandscapeNP is false while it is open).
    private var queueHeaderCornerRadius: CGFloat { 10 * 249.33 / 72 }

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
                    .frame(width: 249.33, height: 249.33)
                    .background(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: showQueue ? queueHeaderCornerRadius : 10))
            } else if let artworkURL {
                ArtworkView(url: artworkURL, size: 249.33,
                            cornerRadius: showQueue ? queueHeaderCornerRadius : nil)
                    // Apple's animated cover for the playing track's exact album
                    // (title + artist must match; fetched on first sight, then saved).
                    .animatedCover(album: tallCoverURL == nil && modSettings.animatedCovers ? currentTrack?.albumTitle : nil,
                                   artist: currentTrack?.albumArtistName ?? currentTrack?.artistName,
                                   cornerRadius: showQueue ? queueHeaderCornerRadius : 10,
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
                ArtworkView(url: nil, size: 249.33,
                            cornerRadius: showQueue ? queueHeaderCornerRadius : nil)
                    .artworkOutline(size: 249.33, cornerRadius: showQueue ? queueHeaderCornerRadius : 10)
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
    /// (mini player slot or `nativeArtSource`) like Apple's ArtworkView (isSource: false).
    @ViewBuilder private var nativeArtFollower: some View {
        if let m = nativeMorph, nativeMorphActive {
            // Apple's ArtworkView order: Color.clear.overlay(art)...matchedGeometryEffect LAST,
            // so the whole art takes the slot's frame (effect first = art sized to the screen).
            Color.clear
                .overlay {
                    GeometryReader { g in
                        artSlot
                            .scaleEffect(g.size.width / 249.33)
                            .frame(width: g.size.width, height: g.size.height)
                            // The slot's own radius scales with it (~1pt at mini size); keep at
                            // least the mini player's 6pt, the full radius once it is big.
                            .clipShape(RoundedRectangle(cornerRadius: max(6, 10 * g.size.width / 249.33),
                                                        style: .continuous))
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
            // was never decoded from Apple's binary. gs4/backgroundLayer have
            // no artwork texture and no UI-layer bleed term, so the only
            // evidence for it was a band diff that 45T showed the field model
            // cannot separate from its own residual. On device it read as the
            // cover's own white/amber shapes showing through as blobs.
            //
            // If a bleed is ever wanted again it needs a captured reference,
            // not a guess — see GOAL.md ROUND 45T for the blocked measurement.
            Group { if nativeMorphActive { Color.clear.frame(width: 249.33, height: 249.33) } else { artSlot } }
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
            // Paused values fitted to Apple's screenshot; the flight mirrors both in amrRunArtShadow.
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
                // Queue state: the big art shrinks to 72pt and flies up-left into
                // the compact header slot (32..104 x, 79..151 y). Layout slot is
                // reserved so nothing below ever moves. Centers: big (195, 251),
                // header (68, 115) -> offset (-127, -136).
                .offset(x: showQueue ? -127 : 0, y: showQueue ? -136 : 0)
                // Vitrine entry: a plain tap on the cover opens the animated
                // fullscreen art + synced lyrics. Guarded to the Now Playing
                // state (queue owns taps while open) and to real tracks.
                // Safe beside the skip layer: taps never travel far enough to
                // arm a skip, and the art slot holds no other tap action.
                .onTapGesture {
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
    }

    /// Portrait stack: the traced single column, verbatim.
    private var portraitStack: some View {
        VStack(spacing: 0) {
            // drag bar box: 495,159 180x15 -> 60x5pt, top at y=53.
            dragBar
            artFlight
                .overlay { nativeArtSource }
                .padding(.top, 68.33)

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
                           audioFileURL: backdropAudioURL,
                           songKey: incomingKey)

            // gap times line-box bottom(585.86) -> play box top(630) = 44.14
            // transport boxes: backward 205,1908 119x68 | play 543,1890 95x107 | forward 846,1908 119x68
            // box gaps: 73 / 69.33; backward+forward centers sit 0.5pt above play center
            transportRow()

            // gap transport.bottom(665.67) -> volume row top(723.83) = 58.17
            // speaker1 box 105,2180 25x37 | bar frame 278.67x17.33 (collapsed capsule 265.3x7
            // centered -> visual top 729 = trace 2187/3) | speaker2 box 1009,2178 55x41
            // frame gaps: speaker1->bar 8, bar->speaker2 6.33 (capsule margins included)
            volumeRow()

            // gap volume row bottom(741.17) -> bottom row glyph top(766.33) = 25.17
            // Lyrics 209,2299 67x63 | share 555,2301 61x60 | list 896,2308 62x45
            // FIX(np-row): trace box gaps 93/93.33 are ink gaps; our 44pt hit
            // frames inflate them, so uniform spacing can't match. Measured ink
            // centres 80.7/195/308.7 -> explicit gaps 81.1 + 70.0, row shifted
            // right 5.3 via leading 10.6 so left ink lands at 69.7.
            bottomRow()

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
                                    canSkipPrevious: currentTrack != nil,
                                    onNext: { NowPlayingSwipeTip().invalidate(reason: .actionPerformed); onNext() },
                                    onPrevious: { NowPlayingSwipeTip().invalidate(reason: .actionPerformed); onPrevious() })
                        // Matches the largest landscape art visual (playing
                        // 325pt) so swipe-on-art works in both states.
                        .frame(width: 325, height: 325)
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
                    .padding(.bottom, 14.69)
                Spacer(minLength: 0)
                volumeRow(compact: true)
            }
            .padding(.top, 32.67)
            .padding(.bottom, 32.67)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, 24)
    }

    /// The tall cover: behind the UI, above the backdrop. Full-screen it fades into the backdrop at
    /// its bottom edge; with the queue/lyrics open it shrinks onto the (invisible) square slot's frame.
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
                    // The fade dissolves as it shrinks (a solid layer's opacity animates, stops don't).
                    .mask {
                        ZStack {
                            LinearGradient(stops: [.init(color: .black, location: 0.8),
                                                   .init(color: .clear, location: 1)],
                                           startPoint: .top, endPoint: .bottom)
                            Color.black.opacity(showQueue ? 1 : 0)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: showQueue ? 10 : 0))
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
        let _ = nativeMorph.map { print("[AMR][npdbg] body active=\(nativeMorphActive) style=\($0.state.style) land=\(isLandscapeNP) vSize=\(String(describing: vSize))") }
        Group {
            if isLandscapeNP { landscapeStack } else { portraitStack }
        }
        // Native morph: the full-player UI shows only in .fullScreen (the art is not in here).
        .opacity(nativeMorphActive && nativeMorph?.state.style != .fullScreen ? 0 : 1)
        // Landed = open AND the measured flight position at the top (the
        // `transitioning` flag lags a few frames, which flashed before).
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .overlay { nativeArtFollower }
        // Now Playing lives in LNPopup's own hosting controller: give its tips the style too.
        .tipViewStyle(CenteredIconTipStyle())
        .tipBackground(Color.clear)
        .animation(.easeInOut(duration: 0.45), value: fullBleedActive)
        .task(id: "\(currentTrack?.albumTitle ?? "")|\(currentTrack?.albumArtistName ?? currentTrack?.artistName ?? "")|\(modSettings.animatedCovers)") {
            // The old cover stays until the next is known, then they crossfade (like the backdrop).
            var found: URL?
            if let track = currentTrack, let album = track.albumTitle, !album.isEmpty {
                // Saved on disk: swap now, before the static cover gets a frame on screen.
                let artist = track.albumArtistName ?? track.artistName
                if let cached = AnimatedArtworkService.shared.cachedAlbumMotionVideo(
                    albumTitle: album, artist: artist, type: "tall"), cached != tallCoverURL {
                    withAnimation(Self.coverSwap) { tallExiting = false; tallCoverURL = cached }
                }
                found = await AnimatedArtworkService.shared.albumMotionVideo(
                    albumTitle: album, artist: track.albumArtistName ?? track.artistName, type: "tall",
                    storeID: track.appleStoreID)
            }
            guard !Task.isCancelled, found != tallCoverURL else { return }
            if found == nil, tallCoverURL != nil, isOpen {
                // Tall -> static: crossfade, then drop the video.
                withAnimation(Self.coverSwap) { tallExiting = true }
                try? await Task.sleep(nanoseconds: 400_000_000)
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
        .onChange(of: fullBleedActive, initial: true) { _, now in
            FrameVideoSource.fullBleedActive = now
            amrCoverLog("fullBleed=\(now) tall=\(tallCoverURL?.lastPathComponent ?? "nil")")
        }
        .onChange(of: tallCoverURL) { old, new in
            amrCoverLog("tall \(old?.lastPathComponent ?? "nil") -> \(new?.lastPathComponent ?? "nil") track=\(currentTrack?.title ?? "nil")")
        }
        .sheet(item: $destination) { dest in
            NavigationStack { dest.page }
            .tint(nil)
                .preferredColorScheme(.dark)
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
        // (Apple Music's fullscreen field). This is the CHEAP version — the
        // native GPU MeshGradient alone, no 36pt blur / drawingGroup
        // re-raster (the old combo re-rendered every frame, stuttered behind
        // the pull-to-dismiss drag, and read as liquid glass). The mesh
        // already smooths its colors; the wash (saturation/brightness/veil)
        // keeps it looking like Apple's muted field.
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
                // Native path: the sheet's own glass (companion view) replaces the pane.
                if !nativeMorphActive { GlassPane() }
                // Backdrop + tall cover are ONE piece: in full-bleed the open/close flight
                // morphs it (screen-sized) to the bar thumb, under the UI.
                ZStack(alignment: .topLeading) {
                    ChoreographedBackdrop(
                        artworkURL: artworkURL,
                        // No bundled debug art: empty falls back to the
                        // shader's flat gray (BackdropEngine guards !isEmpty).
                        fallbackName: "",
                        audioFileURL: backdropAudioURL,
                        // Native path: Apple pauses the backdrop unless expanded + full screen.
                        isPlaying: isPlaying && (nativeMorph.map { $0.state.backdropRuns } ?? true))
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
                            canSkipPrevious: currentTrack != nil,
                            onNext: { NowPlayingSwipeTip().invalidate(reason: .actionPerformed); onNext() },
                            onPrevious: { NowPlayingSwipeTip().invalidate(reason: .actionPerformed); onPrevious() })
                .frame(maxWidth: .infinity)
                .frame(height: LNPopupSkipGate.swipeBandBottom)
            }
        }
        // Queue state (Frame 3): only the CHANGED elements live here — header
        // texts/circles, mode pills, empty-queue text. The playback bar, times,
        // transport, volume row and bottom row stay in place, so they're untouched.
        // FIX(queue-hit): pin to top and hug content so the overlay never
        // covers the bottom row — the queue button stays tappable to close.
        // FIX(lyrics-hit): the overlay is a full-width VStack whose cells hug
        // their CONTENT — but SwiftUI still hit-tests its FRAME, and the
        // lyrics branch stretches that frame DOWN OVER the bottom row
        // (play/transport/queue buttons read as lyric taps). Reclaim the
        // bottom 104pt for the player controls: the overlay stops there and
        // hits below fall through. The bottom row starts ~740pt on the
        // traced 390x844 layout — 844-104 clears it completely.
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
                onPlayHistory: onPlayHistory,
                tab: $queueTab,
                currentTrack: currentTrack,
                clock: clock,
                onSeek: onScrub,
                menuNavRows: { artistMenuRows(albumSymbol: "music.note.square") }
            )
            .frame(maxHeight: 844 - 104, alignment: .top)
            // Hidden queue state must never intercept: in landscape this
            // frame covers the whole screen and would eat every tap.
            .allowsHitTesting(showQueue)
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
                newSlide = 0
                // dragX = 0 fires the $dragX handler synchronously; with
                // commitInFlight still true its guard skips the "released
                // early" spring-back, which otherwise slid the landed title in
                // from the opposite side. Clear the flag only afterwards.
                skipGate.dragX = 0
                commitInFlight = false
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
                newSlide = 0
            }
            // Fire the transport NOW so the real track lands ASAP (local
            // tracks land in ms and the pose resolves invisibly).
            if dir == .next { onNext() } else { onPrevious() }
            // Timeout: nothing landed (slow resolve that outlasts the pose,
            // or a failed skip) — drop the pose and glide home truthfully.
            // 2.5s: a search track resolves its stream first, and landing after 1.2s fell through
            // to the plain swap, which crossfades the text.
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                guard commitInFlight else { return }
                commitInFlight = false
                commitPreview = nil
                skipGate.dragDirection = nil
                skipGate.dragging = false
                skipGate.dragX = 0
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
        // Vitrine animated fullscreen album art (Apple Music motion cover,
        // fluid fallback) with time-synced lyrics over it. Clock-observed so
        // the sung line tracks the music; seek goes through the real scrub.
        #if DEBUG
        .fullScreenCover(isPresented: $showVitrineFullscreen) {
            if let track = currentTrack {
                VitrineNowPlayingHost(
                    track: track,
                    clock: clock,
                    duration: duration,
                    onSeek: onScrub,
                    onClose: { showVitrineFullscreen = false },
                    prefetchNext: upNext.first
                )
            }
        }
        #endif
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

}

/// A capsule scrubber (playback position or volume) with the 44pt grab
/// catcher, finger-relative dragging, and the expand/collapse spring. Split
/// out of `NowPlayingView` so both bars share one implementation and so the
/// playback one can live next to the clock that drives it.
///
/// Bar UI is the ORIGINAL main-branch code: plain capsules redrawn at their
/// current size (perfectly round ends at rest and expanded) with a smooth
/// spring expansion on touch — nothing changed visually.
private struct ProgressBarView: View {
    @Binding var progress: CGFloat

    @Binding var expanded: Bool
    let width: CGFloat
    let expandedWidth: CGFloat
    var expandedHeight: CGFloat = 17
    var commit: ((CGFloat) -> Void)? = nil
    var scrubActive: Binding<Bool>? = nil

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)
    /// Fill overhang (pt): the white fill is kept a hair TALLER and longer on
    /// the LEFT than the background capsule so hairline anti-aliasing seams
    /// can never show the grey track behind it while the bar springs between
    /// expanded and collapsed on release.
    private let barFillOverhang: CGFloat = 1.5
    /// Where a bar drag began: progress + touch x captured on the FIRST change.
    /// The finger then only nudges the EXISTING position by its delta, so a
    /// tap or a stray landing never teleports the knob to the touch point.
    @State private var dragStartProgress: CGFloat?
    @State private var dragStartX: CGFloat = 0

    var body: some View {
        let w: CGFloat = expanded ? expandedWidth : width
        let h: CGFloat = expanded ? expandedHeight : 7
        return Capsule()
            // Additive like the icons: Apple's tracks add a constant 0.184 white over backgrounds
            // from 18 to 157 (IMG_0396, IMG_0404); a plain opacity drifted 0.20-0.32 across them.
            .fill(.white.opacity(0.184))
            .blendMode(.plusLighter)
            .frame(width: w, height: h)
            // The fill is an OVERLAY, not a ZStack sibling: its layout width
            // is 40 + w*progress, which passes the track width at ~85% and
            // used to widen the stack, so the centering frame below slid the
            // whole track left (up to ~20pt at 100%). An overlay never changes
            // the track's size.
            .overlay(alignment: .leading) {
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
                .fill(expanded ? .white : .white.opacity(0.65))
                .frame(
                    // The overhang fades to 0 with the fill: at 0:00 / 0% a full
                    // 1.5pt of it stuck out past the track start as a sliver.
                    width: 40 + min(max(w * progress, 0), w) + min(barFillOverhang, max(w * progress, 0)),
                    height: h + barFillOverhang * 2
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
        // FIX(vol-push): the slot a bar OCCUPIES in its row is fixed at the
        // expanded width. The state-sized slot above made the volume row's
        // HStack 13.4pt wider the instant you grabbed the bar, which shoved
        // the whole stack sideways (name left, buttons right, instantly — no
        // animation scopes layout). With a fixed slot the capsule grows
        // symmetrically inside it and the row is width-stable forever. The
        // expanded geometry is the traced one, so collapsed-state speaker
        // gaps come out of the centering (14.7/13.0 = 8/6.33 + 6.68/side).
        .frame(width: max(width, expandedWidth), height: expandedHeight,
               alignment: .center)
        // Animation only scopes the capsule's own geometry (no gesture below
        // it anymore — see the catcher).
        .animation(spring, value: expanded)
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
                            let wasExpanded = expanded
                            expanded = true
                            scrubActive?.wrappedValue = true
                            // First change = touch down: capture where the touch
                            // landed relative to the CURRENT position. Every later
                            // change moves the value by the finger's DELTA — never by
                            // where the finger happens to be — so the knob is nudged
                            // from where it is, not teleported to the touch point.
                            if dragStartProgress == nil {
                                dragStartProgress = progress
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
                                DispatchQueue.main.async { progress = p }
                            } else {
                                progress = p
                            }
                        }
                        .onEnded { _ in
                            scrubActive?.wrappedValue = false
                            dragStartProgress = nil
                            dragStartX = 0
                            if commit != nil {
                                // Play bar: commitScrub seeks, collapses, and glides.
                                commit?(progress)
                            } else {
                                // Volume bar: spring closed on release (main behavior).
                                expanded = false
                            }
                        }
                )
        }
    }
}

/// The playback scrubber + elapsed/remaining labels.
///
/// This is the only view that observes `PlaybackClock`, so the player's 0.2s
/// tick redraws just these few views instead of the entire Now Playing tree
/// (and the popup content, which ContentView used to rebuild on every
/// `currentTime` publish).
private struct PlaybackBarRow: View {
    @ObservedObject var clock: PlaybackClock
    let duration: TimeInterval
    let isPlaying: Bool
    let onScrub: (TimeInterval) -> Void
    var audioFileURL: URL? = nil
    var songKey: String = ""

    @ObservedObject private var modSettings = ModSettings.shared
    @State private var scrub: TimeInterval?
    @State private var playExpanded = false
    @State private var isScrubbing = false
    @State private var waveformBars: [Float] = []
    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)

    /// Fraction shown while the finger is down; falls back to live playback.
    private var playFraction: CGFloat {
        guard duration > 0 else { return 0 }
        let seconds = scrub ?? clock.time
        return CGFloat(min(max(seconds / duration, 0), 1))
    }

    /// Seconds shown by the time labels (live, or the scrub position).
    private var displayTime: TimeInterval {
        scrub ?? clock.time
    }

    var body: some View {
        VStack(spacing: 0) {
            // During a scrub the bar follows the finger smoothly (no grid
            // snapping of the knob); on release it animates to the snapped
            // whole-second position and the player seeks there.
            Group {
                if modSettings.waveformScrubber {
                    WaveformScrubBarView(
                        progress: Binding(
                            get: { playFraction },
                            set: { scrub = Double($0) * duration }
                        ),
                        expanded: $playExpanded,
                        bars: waveformBars.isEmpty
                            ? AudioEnvelope.syntheticBars(seed: songKey)
                            : waveformBars,
                        width: 326,
                        expandedWidth: 342,
                        expandedHeight: 17,
                        commit: { fraction in commitScrub(fraction: fraction) },
                        scrubActive: Binding(
                            get: { isScrubbing },
                            set: { isScrubbing = $0 }
                        )
                    )
                } else {
                    ProgressBarView(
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
                }
            }
            .padding(.top, 28.18)
            .task(id: songKey) {
                if let url = audioFileURL, let env = await AudioEnvelope.load(url: url), !env.waveformBars.isEmpty {
                    waveformBars = env.waveformBars
                } else {
                    waveformBars = AudioEnvelope.syntheticBars(seed: songKey)
                }
            }

            // gap bar slot bottom(566) -> times line-box top(571.73) = 5.73;
            // the capsule grows centered (all directions) inside its fixed
            // slot while the times shift down 4.27 visually on expand, so
            // the ink gap holds ~13.6 in both states (trace: ink top 579).
            // digits have no descenders: trace box bottom (1750px) IS the baseline ->
            // times baseline 583.33pt; line box = ascent 11.602 + descent 2.531 = 14.133pt tall
            // Times row shares the bar's EXACT width (326 <-> 342, same spring,
            // same flip) and centers like the bar — its outer edges stay glued
            // to the bar's ends through the whole expansion. One width, one spring:
            // they can't run apart.
            HStack {
                // Times bloom OUTWARD + down (left label pinned top-trailing,
                // right label top-leading): the inner edges never move, so the
                // two labels can never grow toward each other and visually
                // collide mid-row. Tops are pinned so the bar-to-text gap stays
                // exactly 5.73 in both states — nothing ever grows up into it.
                Text(clockString(displayTime))
                    .font(.system(size: 12, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    // Digits NEVER animate on content change: identity content
                    // transition + tabular figures kill the old/new-number
                    // crossfade ghost and the per-second layout jitter.
                    // Brightness rides the row's spring below, so it FADES to
                    // white on expand.
                    .contentTransition(.identity)
                    .foregroundStyle(.white.opacity(playExpanded ? 1.0 : 0.25))
                    .blendMode(.plusLighter)
                    // Trace "Expanded Playback Bar.svg" (1171x2534 @3x):
                    // "1:25" ink box h29px = 9.67pt; 9.67 / SF cap 0.696 =
                    // 13.5pt visual from the 12pt base => scale 1.125.
                    .scaleEffect(playExpanded ? 1.125 : 1, anchor: UnitPoint(x: 1, y: 0))
                    .frame(height: 14.133, alignment: .top)
                Spacer()
                Text("\u{2212}\(clockString(max(0, duration - displayTime)))")
                    .font(.system(size: 12, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .contentTransition(.identity)
                    .foregroundStyle(.white.opacity(playExpanded ? 1.0 : 0.25))
                    .blendMode(.plusLighter)
                    .scaleEffect(playExpanded ? 1.125 : 1, anchor: UnitPoint(x: 0, y: 0))
                    .frame(height: 14.133, alignment: .top)
            }
            .frame(width: playExpanded ? 342 : 326)
            // Trace verticals: bar slot bottom 1696px = 565.33pt, times ink
            // top 1737px = 579pt => expanded visual gap 13.67. The expanded
            // line top must be 575.35 — 4.27 below the collapsed 571.06. That
            // 4.27 rides as OFFSET (visual only), never padding. Same
            // spring/value as the width, so offset and width can't desync.
            .padding(.top, 5.73)
            .offset(y: playExpanded ? 4.27 : 0)
            .animation(spring, value: playExpanded)
        }
    }

    /// Release a scrub: seek immediately, then let go. The snapped value jumps
    /// in UNANIMATED (a <=0.5s hop, truly invisible) and only the collapse
    /// animates — setting scrub inside the spring used to crossfade old/new
    /// digits against each other (ghost fragments on release).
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

    private func clockString(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

/// Interactive waveform scrubber that replaces `ProgressBarView` in `PlaybackBarRow`
/// when `ModSettings.shared.waveformScrubber` is enabled.
/// Preserves the exact same outer slot (`342 × 17`), collapsed/expanded widths
/// (`326 ↔ 342`), spring animation, and finger-relative delta drag gesture.
private struct WaveformScrubBarView: View {
    @Binding var progress: CGFloat
    @Binding var expanded: Bool
    let bars: [Float]
    let width: CGFloat
    let expandedWidth: CGFloat
    var expandedHeight: CGFloat = 17
    var commit: ((CGFloat) -> Void)? = nil
    var scrubActive: Binding<Bool>? = nil

    private let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)
    @State private var dragStartProgress: CGFloat?
    @State private var dragStartX: CGFloat = 0

    var body: some View {
        let w: CGFloat = expanded ? expandedWidth : width
        let h: CGFloat = expanded ? expandedHeight : 9.5
        return ZStack(alignment: .leading) {
            WaveformShape(bars: bars)
                .fill(.white.opacity(0.25))
                .frame(width: w, height: h)

            // Press/release reads exactly like the plain bar: the played
            // fill goes full white while the finger is down and eases back
            // to 0.65 on release, on the same spring as the geometry — so
            // brightness and size can't desync mid-flight.
            WaveformShape(bars: bars)
                .fill(.white)
                .opacity(expanded ? 1.0 : 0.65)
                .animation(spring, value: expanded)
                .frame(width: w, height: h)
                .mask(alignment: .leading) {
                    Rectangle()
                        .frame(width: min(max(w * progress, 0), w), height: h + 4)
                }
        }
        // No outer mask: both layers are the same shape at the same animated
        // frame, so the played fill can't leave the track. The old mask grew on
        // the spring around bars already drawn at full size (a fixed Path),
        // which cropped them into a pill and made them snap (owner).
        .frame(width: w, height: expandedHeight, alignment: .center)
        .frame(width: max(width, expandedWidth), height: expandedHeight, alignment: .center)
        .animation(spring, value: expanded)
        .overlay(alignment: .center) {
            Color.clear
                .frame(width: expandedWidth + 16, height: 44)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let wasExpanded = expanded
                            expanded = true
                            scrubActive?.wrappedValue = true
                            if dragStartProgress == nil {
                                dragStartProgress = progress
                                dragStartX = value.location.x
                            }
                            let delta = (value.location.x - dragStartX) / (expandedWidth + 16)
                            let p = min(max((dragStartProgress ?? 0) + delta, 0), 1)
                            if !wasExpanded {
                                DispatchQueue.main.async { progress = p }
                            } else {
                                progress = p
                            }
                        }
                        .onEnded { _ in
                            scrubActive?.wrappedValue = false
                            dragStartProgress = nil
                            dragStartX = 0
                            if commit != nil {
                                commit?(progress)
                            } else {
                                expanded = false
                            }
                        }
                )
        }
    }

}

/// The waveform's bars, laid out from the frame it's given, so an animated
/// frame redraws them at every in-between size (a fixed `Path` jumped to the
/// final size at once).
private struct WaveformShape: Shape {
    let bars: [Float]

    func path(in rect: CGRect) -> Path {
        Path { path in
            guard !bars.isEmpty else { return }
            let count = bars.count
            let gap: CGFloat = 2.0
            let barW = max(1.6, (rect.width - CGFloat(count - 1) * gap) / CGFloat(count))
            let step = barW + gap
            for i in 0..<count {
                let amp = CGFloat(min(max(bars[i], 0.16), 1.0))
                let barH = max(2.5, rect.height * amp)
                let bar = CGRect(x: rect.minX + CGFloat(i) * step, y: rect.midY - barH / 2.0,
                                 width: barW, height: barH)
                path.addRoundedRect(in: bar, cornerSize: CGSize(width: barW / 2, height: barW / 2))
            }
        }
    }
}

// FIX(airplay): native route picker. Tapping it opens the system AirPlay
// menu automatically — no action closure needed.
private struct AirPlayRoutePicker: UIViewRepresentable {
    /// The picker eats the touch, so its inner button reports press state for the glyph's dim.
    @Binding var pressed: Bool

    final class Coordinator: NSObject {
        var pressed: Binding<Bool>
        init(pressed: Binding<Bool>) { self.pressed = pressed }
        @objc func down() { pressed.wrappedValue = true }
        @objc func up() { pressed.wrappedValue = false }
    }

    func makeCoordinator() -> Coordinator { Coordinator(pressed: $pressed) }

    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView(frame: .zero)
        // shortcut: relies on AVRoutePickerView's private inner UIButton; if a future iOS drops it,
        // the glyph just stops dimming on press (the picker still works).
        DispatchQueue.main.async {
            guard let button = picker.subviews.compactMap({ $0 as? UIButton }).first else { return }
            button.addTarget(context.coordinator, action: #selector(Coordinator.down), for: .touchDown)
            button.addTarget(context.coordinator, action: #selector(Coordinator.up),
                             for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])
        }
        picker.activeTintColor = .white
        picker.tintColor = .white
        picker.backgroundColor = .clear
        // FIX(airplay): music app — prefer audio routes so picking the Mac
        // streams sound to its speakers instead of opening a video session.
        picker.prioritizesVideoDevices = false
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}

/// The play button's pressed state from `NowPlayingButton.svg` (official-app
/// trace): a 10%-white circle blooming behind the glyph at 57.33pt while the
/// glyph shrinks to 0.80x, synced to one spring. Rest state: circle 71.5pt
/// (same circle:glyph ratio as the SVG's pressed pose, scaled to the unpressed
/// glyph) at 0% opacity. Background-only + scale-only, so layout never moves.
struct PlayCirclePressStyle: ButtonStyle {
    /// SVG: circle 172px/3 = 57.33pt pressed; 71.5pt rest keeps the
    /// 57.33 : (25.67x28.33) ratio consistent with the unpressed glyph frame.
    static let pressedCircle: CGFloat = 57.33
    static let restCircle: CGFloat = 71.5
    /// SVG pressed glyph 77x85px vs our 95.1x107.1px frame -> ~0.80.
    static let pressedGlyphScale: CGFloat = 0.80
    /// #D9D9D9 @ 0.1 in the trace ~= white 10%.
    static let pressedOpacity: Double = 0.1

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? Self.pressedGlyphScale : 1.0)
            .background(
                Circle()
                    .fill(.white.opacity(configuration.isPressed ? Self.pressedOpacity : 0))
                    .frame(width: configuration.isPressed ? Self.pressedCircle : Self.restCircle,
                           height: configuration.isPressed ? Self.pressedCircle : Self.restCircle)
            )
            // ONE curve for glyph scale + circle size + circle opacity: the
            // circle's shrink is always in sync with the SF symbol's.
            .animation(.spring(response: 0.28, dampingFraction: 0.75),
                       value: configuration.isPressed)
    }
}

// FIX(queue-hit): instant touch-down feedback, no spring fade.
// Plain style gives zero press indication, so taps feel dead until
// release. This scales immediately while pressed and snaps back.
/// Lyrics / AirPlay / queue: Apple's dim on press, never a size change (0.5 is the owner's estimate).
struct DimPressStyle: ButtonStyle {
    static let pressedOpacity = 0.5
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? Self.pressedOpacity : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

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
    /// Apple's `-[MarqueeView _applyMarqueeFade]`: a linear edge fade, only when the text doesn't
    /// fit. The binary gets the width from its caller; 18pt is measured from Apple's screenshot.
    var edgeFade: CGFloat = 18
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
            HStack(spacing: 0) {
                Color.black
                LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)
                    // +1: a title that only just fits still fades on Apple's (measured).
                    .frame(width: textWidth + 1 > visibleWidth ? edgeFade : 0)
            }
            .frame(width: visibleWidth + restInset)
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
    /// False while the surface is off screen: the Metal renderer is only
    /// built once this turns true (see AppleBackdropView.isActive) — the
    /// popup content is mounted at launch, so building eagerly cost seconds
    /// of shader compilation before the Library was usable.
    var isActive: Bool = true

    var body: some View {
        Group {
            if NativeBackdrop.available {
                // Built only while the popup is open (same launch-cost rule as isActive).
                if isActive { NativeBackdropView(artworkURL: artworkURL, fallbackName: fallbackName) }
            } else {
                AppleBackdropView(
                    artworkURL: artworkURL,
                    fallbackName: fallbackName,
                    audioFileURL: audioFileURL,
                    isPlaying: isPlaying,
                    isActive: isActive
                )
            }
        }
        .ignoresSafeArea()
    }
}

/// Where the artist menu goes: the library page when the library has it, else Apple's page,
/// found exactly through the song's store id (search plays).
enum TrackDestination: Identifiable {
    case localAlbum(LocalAlbum)
    case onlineAlbum(OnlineAlbum)
    case localArtist(String)
    case onlineArtist(OnlineArtist)

    var id: String {
        switch self {
        case .localAlbum(let a): "la:\(a.id)"
        case .onlineAlbum(let a): "oa:\(a.id)"
        case .localArtist(let n): "lr:\(n)"
        case .onlineArtist(let a): "or:\(a.id)"
        }
    }

    @MainActor @ViewBuilder var page: some View {
        switch self {
        case .localAlbum(let a): LocalAlbumView(album: a)
        case .onlineAlbum(let a): OnlineAlbumView(album: a)
        case .localArtist(let n): LocalArtistCatalogView(artistName: n)
        case .onlineArtist(let a): OnlineArtistView(artist: a)
        }
    }

    @MainActor static func album(for track: MediaItem) async -> TrackDestination? {
        let key = ArtworkStore.albumKey(for: track) ?? ""
        if let local = MediaLibrary.shared.albums.first(where: { $0.id == "album.\(key)" }) {
            return .localAlbum(local)
        }
        guard let song = await appleSong(track), let id = song["collectionId"] else { return nil }
        return .onlineAlbum(OnlineAlbum(
            provider: .itunes, albumID: "\(id)",
            title: song["collectionName"] as? String ?? track.albumTitle ?? "",
            artistName: song["artistName"] as? String ?? track.artistName,
            artworkURL: track.artworkURL, trackCount: song["trackCount"] as? Int, year: track.year))
    }

    @MainActor static func artist(for track: MediaItem) async -> TrackDestination? {
        let name = track.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
        let inLibrary = LocalSearchIndex.shared.songs.contains {
            $0.artistName.caseInsensitiveCompare(name) == .orderedSame
                || $0.albumArtistName?.caseInsensitiveCompare(name) == .orderedSame
        }
        if inLibrary { return .localArtist(name) }
        let id = await appleSong(track)?["artistId"].map { "\($0)" } ?? name
        return .onlineArtist(OnlineArtist(provider: .itunes, artistID: id, name: name,
                                          artworkURL: nil, subtitle: "Artist"))
    }

    /// The iTunes `lookup` row for a catalog song, or nil (library files, other providers).
    private static func appleSong(_ track: MediaItem) async -> [String: Any]? {
        guard let storeID = track.appleStoreID,
              let url = URL(string: "https://itunes.apple.com/lookup?id=\(storeID)"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return (json["results"] as? [[String: Any]])?.first
    }
}



