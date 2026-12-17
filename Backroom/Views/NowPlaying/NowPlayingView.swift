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
    @ObservedObject var player = MusicBackend.shared.player
    /// Captured at tap time so Track Info can never open empty.
    @State var infoTrackItem: MediaItem?
    @State var cleanTrack: MediaItem?
    /// Scrubbing position in seconds while the finger is down; nil = live.
    @State var volExpanded = false
    @State var showQueue = false
    /// Cover videos pause while Now Playing sits closed (review PR #8: they kept
    /// decoding in the background all session). They resume as soon as an open
    /// starts, so the flight still draws a running cover.
    var coversAtRestClosed: Bool { !isOpen && transition.progress <= 0.001 }
    /// Onboarding tips for Now Playing's hidden gestures, one at a time.
    @State var npTips = TipGroup(.ordered) {
        NowPlayingSwipeTip()
        ArtistMenuTip()
    }
    /// Vitrine animated fullscreen art + time-synced lyrics (tap the cover).
    #if DEBUG
    @State var showVitrineFullscreen = false
    #endif
    /// Last layout frame reported by the art slot's `onGeometryChange`.
    /// The play-zoom is a `scaleEffect`, which does NOT change layout — so
    /// the geometry callback never re-fires when `isPlaying` flips, and the
    /// morph endpoint stayed frozen at the paused 249.33 box even while
    /// playing (pixel-proven: playing=true, npArt=249.33 for every frame).
    /// Cache the layout frame and re-derive the endpoint whenever the visual
    /// size inputs change.
    @State var lastArtFrame: CGRect = .zero
    /// The catalog's tall animated cover for this album, when it has one. It replaces the square art:
    /// full-screen behind the UI, shrunk (center-cropped) into the queue/lyrics header slot.
    @State var tallCoverURL: URL?
    @State var airplayPressed = false
    /// Tall -> static: the tall video fades out in place as the square fades in.
    @State var tallExiting = false
    /// Page opened from the artist menu.
    /// Volume while dragged. Writing the player's published volume on every touch event re-rendered
    /// the whole player and drove the system slider per event, so the drag lagged the finger.
    @State var volumeDrag: CGFloat?
    @State var volumePushedAt = Date.distantPast
    @ObservedObject var modSettings = ModSettings.shared
    static let commentsArtLift: CGFloat = SongComments.enabled ? 9 : 0
    static let commentsTitleLift: CGFloat = SongComments.enabled ? 13 : 0
    static let commentsBubbleRoom: CGFloat = SongComments.enabled ? 10 : 0
    static let commentsOpenDrop: CGFloat = Design.NowPlaying.commentsOpenDrop
    static let space = "NowPlaying"
    @State var paneBottom: CGFloat = .infinity
    @State var volumeRowHeight: CGFloat = 0
    @State var artRest: CGRect = .zero
    @State var queueArtSlot: CGRect?
    /// Which pane the queue overlay shows. Opening the overlay from the lyrics
    /// button lands directly on `.lyrics`.
    @State var queueTab: QueueTab = .queue
    @ObservedObject var transition = PopupTransitionProgress.shared
    /// Progress at the moment a dismiss drag was released (1 for a tap close).
    @State var dragBarReleaseP: CGFloat = 1
    @Environment(\.verticalSizeClass) private var vSize
    /// Native Now Playing morph (nil on the LNPopup path): the art is drawn ONCE as a
    /// follower and this layout only holds its slot. docs/NOW-PLAYING-FLIGHT-SPEC.md
    @Environment(\.nativeMorph) var nativeMorph
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    /// iPhone landscape (compact height): Now Playing splits into
    /// art-left / controls-right. Queue state keeps the portrait stack
    /// (its header-slot choreography has no landscape mapping).
    var isLandscapeNP: Bool { vSize == .compact && !showQueue }
    /// Queue list scrolled down: the compact header (incl. the album art that
    /// lives here) hides so more rows fit. Owned here so the art reacts.
    @State var queueCollapsed = false
    // ---- text swap state (art swipes / track changes) ----
    // The cover art stays put on a swipe; only the title/artist lines animate,
    // mirroring how the floating popup bar swaps its text. The params change
    // the moment the player advances, so the visible text is mirrored here and
    // swapped inside a withAnimation when the incoming track actually lands.
    @State var shownTitle = ""
    @State var shownArtists = ""
    // ---- deterministic drag render state (skip pan) ----
    /// Current (shown) text layer's offset while the finger drags — rides
    /// the finger, rubber-banded past ~200pt.
    @State var oldSlide: CGFloat = 0
    /// Frozen preview for the commit pose: the card MUST NOT read live
    /// previews — advance() moves queuePosition synchronously at release,
    /// so live previews recompute to next-next and the parked card shows a
    /// song 2 ahead, then "corrects" at landing. Snapshot at commit instead.
    @State var commitPreview: SwipePreview? = nil
    /// True once a commit fires until the settle finishes and gate resets.
    @State var commitInFlight = false
    @State var poseWaitsForLoad = false
    @State var barRowWidth: CGFloat = 0
    @StateObject var restClock = PlaybackClock()
    @State private var commits = Newest()
    /// True while a cancelled release GLIDES home (keeps the drag layers
    /// mounted so the spring actually slides; without it the branch swap
    /// crossfades the text instead).
    @State var retreating = false

    var songFavorited: Bool {
        guard songID != nil else { return false }
        return currentShown?.isFavorite == true
    }

    var currentShown: SongShown? {
        currentTrack.map { LibraryState.shared.shown($0) }
    }

    let spring = Animation.spring(response: 0.45, dampingFraction: 0.8)

    /// Transport controls, split out of `body` (solver timeout).
    /// TAP PULSE (transport): `isPressed`-driven styles only paint when the
    /// press lasts long enough to render — a quick tap flips isPressed for
    /// ~1 frame, so the press spring starts from rest values and nothing is
    /// visible (the "only animates on hold-and-release" bug). This explicit
    /// pulse runs its full course on EVERY tap, independent of press
    /// duration; the press styles stay for genuine holds.
    @State var pulsePrev = false
    @State var pulsePlay = false
    @State var pulseNext = false
    /// Deferred shadow mirror (see the shadow comment below): flips a frame
    /// after `transitioning`, so the shadow's fade runs in its own
    /// transaction and never animates the art's hide.
    @State var shadowLanded = true
    @State var shadowTask: Task<Void, Never>?

    // shortcut: copies the backdrop's eased crossfade (MediaCoreUI curve 0,0,.3,1), not yet read
    // from Music's own NP code; replace once the binary gives the real values.
    static let coverSwap = Animation.timingCurve(0, 0, 0.3, 1, duration: 0.4)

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
                },
                onArtSlot: { slot in if !slot.isEmpty { queueArtSlot = slot } }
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
            Group {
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
            .coversBars()
        }
        #endif
    }
}
