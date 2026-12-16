import SwiftUI
import TipKit
import UIKit
import LNPopupUI

enum AppTab: Hashable {
    /// The Library tab glyph, with a safe fallback: if the requested symbol
    /// does not exist on this OS (UIImage returns nil), keep the old glyph
    /// instead of rendering a blank tab.
    static var libraryTabIcon: String {
        let wanted = "music.note.square.stack.fill"
        if UIImage.icon(systemName: wanted) != nil { return wanted }
        return "square.stack"
    }
    case home
    case radio
    case library
    case create
    case queue
}

/// The root: the five tabs plus the LNPopup mini bar / Now Playing wiring.
///
/// What this view owns, and nothing else should: the selected tab, the search
/// text and focus (so they survive tab switches), whether the popup is open
/// (`router.isPopupOpen`), the bar's baked artwork, and the latch that keeps the Now
/// Playing tree mounted. Playback state is the coordinator's
/// (`MusicBackend.shared.player`); this view only reads it.
///
/// Modifier order in `body` is load-bearing in two places, both commented
/// where they sit: everything LNPopup reads from the environment must come
/// AFTER `.popup(...)`, and the popup items must be on the Group in
/// `popupContent`, outside its `if`.
struct ContentView: View {
    /// Tab, Now Playing and search text live in the router so the guided tour can drive them.
    @ObservedObject private var router = AppRouter.shared
    @ObservedObject private var unread = HomeUnread.shared
    @ObservedObject private var recipeInbox = TrackerRecipeInbox.shared
    /// `-AMR-autoalbum <substring>`: presents that album on launch and writes a
    /// snapshot, so an album page can be captured and measured without anyone
    /// tapping the camera or navigating to it. Never set without the launch
    /// argument, so it costs nothing in a normal run.
    @State private var autoAlbum: LocalAlbum? = nil
    /// Observed so the tab tint follows the redesign switch live (selected
    /// tab red with the redesign, basic blue without — same convention as
    /// the artwork-selection ring in Settings).
    @ObservedObject private var mod = ModSettings.shared

    // LNPopup owns the bar + sheet again (OwnSheet MiniBar reverted —
    // LNPopupBar is the mini player). router.isPopupOpen is the sheet state.
    @State private var barArt = Shelf<String, UIImage>("BarArt", limit: 3)
    @State private var barArtVersion = 0
    @State private var barShown: (picture: String, image: UIImage)?

    private var barCoverKey: String {
        guard let track = player.currentTrack else { return "" }
        let cover = player.displayCover(for: track)
        return "\(track.id)|\(cover.url?.absoluteString ?? "")|\(cover.dimmed)"
    }
    // ANIMATION SPEC: shared open/dismiss progress — drives the bar-content
    // blanking here and (via the controller) the art morph.
    // NOT observed: `progress` publishes every frame of a flight, and observing the
    // object re-ran this whole body (Now Playing + every bar item) per frame, 30-60ms
    // each (AMR_STALLS=25, Nov 10 2026). Only these edges are mirrored, see onReceive.
    private let transition = PopupTransitionProgress.shared
    @State private var inFlight = false
    @State private var transitioning = false
    @State private var dismissing = false
    @State private var skipGate = LNPopupSkipGate()
    @ObservedObject private var player = MusicBackend.shared.player
    @Environment(\.scenePhase) private var scenePhase
    /// Watches the real popup bar for docking (PopupBarMinimizationWatch,
    /// Views/PopupBar.swift).
    // @State, not @StateObject: owned but NOT observed here. Observing it
    // re-rendered this whole tree on every minimize/expand and re-sent every
    // bar item, which blinked the title/artist. Only PopupBarTransport (the
    // buttons) observes `minimized`.
    @State private var minimizationWatch = PopupBarMinimizationWatch()
    /// LATched "Now Playing is built" flag — see `popupContent`.
    ///
    /// This exists to keep the launch saving WITHOUT the close-path flicker.
    /// Building the tree only while `router.isPopupOpen || progress > 0 ||
    /// transitioning` was too eager at the TEARDOWN end: on a close the three
    /// flags all drop to false at the moment the animation settles, so SwiftUI
    /// destroyed the whole Now Playing subtree in the same frame the popup
    /// controller was finishing its own dismantle and the tab bar was
    /// re-appearing. That is a large structural change landing on a settling
    /// layout — the tab bar visibly flickers. Latching keeps the cost where it
    /// actually helped (nothing is built before the first open) and moves the
    /// teardown out of the close entirely.
    @State private var nowPlayingMounted = false

    // FIX(build): extracted from body — the compiler cannot type-check
    // the full TabView + .task + .popup expression as one unit in Release
    // ("unable to type-check this expression in reasonable time").
    private var popupContent: some View {
        Group {
            // The popup's content view exists from launch (a restored session
            // keeps the bar up), but the traced Now Playing tree — thousands
            // of views, plus its Metal backdrop — is NOT built until the popup
            // is actually opening. Building it at launch cost ~3.9s before the
            // Library's first frame (measured build 44), i.e. the app was
            // unresponsive while assembling a screen nobody could see.
            //
            // The gate is the live flags OR'd with a STICKY latch
            // (`nowPlayingMounted`). Before the first open that is exactly the
            // old condition, so first-open timing is unchanged (no empty
            // popup flash); from the first open onward the latch holds the
            // tree up, so the close can never tear it down. See the state's
            // own comment for why the teardown was the flicker.
            if player.currentTrack != nil,
               nowPlayingMounted || router.isPopupOpen || inFlight || transitioning {
                NowPlayingScreen(player: player, isOpen: router.isPopupOpen, skipGate: skipGate,
                                 onDismiss: { router.isPopupOpen = false })
            } else {
                Color.black
            }
        }
        // Applied to the Group, NOT inside the `if` above: the bar's items
        // (title, subtitle, art) must exist from launch. Inside the branch they
        // only appeared after the first open, so a restored session showed an
        // empty bar until Now Playing had been opened and dismissed once.
        // TOP RESTING BAR (user spec): now framework-true — the REAL
        // popup bar parks just above the screen top while the popup
        // is open (_frameForOpenPopupBar) at 0 opacity (chrome driver
        // hides it at rest-open), which IS the "rests at the top of
        // the view" destination. The hand-rolled TopRestingBar
        // duplicate collapsed into the real bar at a different spot
        // (device round-5) and is removed.
        //
        // THE GRAY SHEET (device round-4 root cause): this used to
        // paint the content backing solid `Palette.controlBackground`
        // — an opaque layer UNDER the entire choreography that never
        // faded, masked the liquid glass, and made the backdrop's
        // fade read as dead. nil = translucent backing (the
        // framework's own documented path); the framework's
        // systemBackground effect view is hidden by the driver.
        .popupContentBackgroundColor(nil)
        .popupItems(selection: queueTrackID) {
            LibraryState.shared.barSongs.map { popupItem(for: $0) }
        }
        // Keep the bar's thin progress line live off the clock alone:
        // the 5 Hz rebuild of this whole tree (and every popup item)
        // is exactly what made the app feel heavy while music played.
        .background(PopupBarProgressSink(clock: player.clock,
                                         duration: player.duration))
        .onChange(of: router.isPopupOpen) { _, open in
            if open { MiniBarTip().invalidate(reason: .actionPerformed) }   // opened the player
        }
    }

    private func appTab<C: View>(_ title: String, icon: String, value: AppTab,
                                 @ViewBuilder content: () -> C) -> Tab<AppTab, C, DefaultTabLabel> {
        Tab(title, icon: icon, value: value, content: content)
    }

    @ViewBuilder private var tabs: some View {
        // Hoisted: keeps the TabView overload solver fast (was timing out).
        let libraryIcon = AppTab.libraryTabIcon
        let libraryBadge: Text? = HomePage.badgeText(unread.count).map { Text($0) }
        let selection = Binding(get: { router.tab }, set: { router.select($0) })
        TabView(selection: selection) {
            appTab("Trackers", icon: "location.fill", value: .home) {
                HomeExploreView()
                    .tint(.white)
            }

            appTab("History", icon: "chart.bar.xaxis", value: .radio) {
                RadioView()
                    .tint(.white)
            }

            appTab("Library", icon: libraryIcon, value: .library) {
                LibraryView()
                    .tint(.white)
            }
            .badge(libraryBadge)

            appTab("Create", icon: "square.and.arrow.up.on.square", value: .create) {
                CreateView()
                    .tint(.white)
            }

            appTab("Queue", icon: "list.bullet.rectangle", value: .queue) {
                QueueTabView()
                    .tint(.white)
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .modifier(TabSwitchLog(tab: router.tab))
        .modifier(TabBarStripBlocker())
        // Native Now Playing (off by default): the mini player is the tab bar's real
        // bottom accessory instead of the LNPopup bar. docs/NOW-PLAYING-FLIGHT-SPEC.md
        .modifier(NativeMiniPlayerAccessory(enabled: NowPlayingHost.current == .native && player.currentTrack != nil,
                                            player: player, skipGate: skipGate))
        .modifier(NowPlayingHostMount(host: NowPlayingHost.current, player: player, skipGate: skipGate))
        .tint(ModSettings.accent)
    }

    @ViewBuilder private var tabsWithTasks: some View {
        tabs
        // Album page the `-AMR-autoalbum` probe opens (nil in every normal run).
        .fullScreenCover(item: $autoAlbum) { album in
            NavigationStack { AlbumVersionsPage(album: album) }
            .tint(nil)
            .coversBars()
        }
        .sheet(item: $recipeInbox.arrived) { arrived in
            NavigationStack { TrackerModuleBuilderView(json: arrived.json) }
                .tint(nil)
                .preferredColorScheme(.dark)
                .fittedSheetHeights()
        }
    }

    @ViewBuilder
    private var tabsAndLaunchWork: some View {
        tabsWithTasks
        .undoToasts()
        .overlay(alignment: .top) { BackroomWatermark() }
        .background { PastRecapSync() }
        // (-AMR-capture blackout REMOVED: frames are captured as geometry text
        // now, not pixels, so the overlay only made the screen unusable. The
        // flag still enables the frame log.)
        .task {
            // One system music library auth prompt at launch + flush any Last.fm
            // scrobbles cached while the app was closed.
            await MusicBackend.shared.warmUp()
            // Finish any album download the app was killed in the middle of.
            Task { await AlbumDownloads.resumeAtLaunch() }
            // Hands-off launch hooks (AMR_* variables, -AMR-* arguments): nothing
            // runs unless one is set. Kept last in this task: `-AMR-cycle` ends it.
            await LaunchHooks.runPlayerProbes(
                player: player,
                setPopupOpen: { open in
                    #if MCUI_LIVE
                    if NowPlayingHost.current == .mcui { MCUISession.shared.setOpen(open); return }
                    #endif
                    router.isPopupOpen = open
                },
                presentAlbum: { autoAlbum = $0 })
        }
        // Build Now Playing in the background shortly after a track is loaded, so the first
        // open flies like the later ones. Its own task: behind warmUp (auth + a network
        // scrobble flush) it ran too late, the first open built the tree mid-flight (log:
        // userView=nil) and the see-through time labels blinked as the parts arrived.
        // No real delay: any open before the build flies a black placeholder (owner hit it
        // opening within 1s of launch). The build costs ~140ms on the main thread now
        // (AMR_STALLS, Nov 10 2026), not the old 3.9s; one short wait lets the Library draw first.
        .task(id: player.currentTrack != nil) {
            guard player.currentTrack != nil, !nowPlayingMounted else { return }
            try? await Task.sleep(nanoseconds: 50_000_000)
            if !Task.isCancelled { nowPlayingMounted = true }
        }
        // Scrobbles send automatically while listening AND when the app goes
        // to the background — anything still cached goes out right away.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await Lantern.refresh() } }
            if phase == .background {
                // Two things must not wait for the ticker:
                // 1. the scrobbles still cached
                // 2. the playback session — the ticker only writes every 5s,
                //    and a swipe-up kill is the most common way to lose a
                //    position.
                MusicBackend.shared.player.persistSession()
                Work.io.flushBlocking()
                Task { await MusicBackend.shared.scrobbleService.flushCache() }
            }
        }
        .task(id: barCoverKey) {
            // Cover art for the popup bar items (real artwork from the file's
            // own tags or the catalog — no more stock glyph). Baked with the
            // traced border: the bar image view is framework-rendered.
            // Retries while missing (bounded ~30s; the task cancels on track
            // change anyway): a transient remote blip must not blank the bar
            // for the whole song — the views keep retrying too. The URL is
            // re-read per attempt so a mid-flight repair still lands.
            guard let trackID = player.currentTrack?.id else {
                barArt.removeAll()
                barArtVersion &+= 1
                return
            }
            let picture = PictureAddress.identity(player.currentTrack.map(player.displayCover)?.url)
            if let shown = barShown, shown.picture == picture, !picture.isEmpty, barArt.peek(trackID) == nil {
                barArt.put(shown.image, for: trackID)
                barArtVersion &+= 1
            }
            var loaded: UIImage? = nil
            _ = await Work.retry(waits: Array(repeating: .milliseconds(1500), count: 19)) {
                let cover = player.currentTrack.map(player.displayCover) ?? .none
                let url = cover.url
                loaded = await ArtworkLoader.barImage(from: url, dimmed: cover.dimmed)
                if loaded == nil, let url {
                    // The bar's own load failed while fullscreen shows art:
                    // reuse whatever the grid/fullscreen pipeline already
                    // decoded (its pre-warm runs in the task below), baked to
                    // the bar treatment synchronously.
                    if let img = await Covers.load(url, pixels: Covers.pixels(points: 90))?.uiImage {
                        loaded = await ArtworkLoader.bakedBar(src: img, key: url.absoluteString + ".bar90", dimmed: cover.dimmed)
                    }
                }
                return loaded != nil || url == nil
            }
            guard !Task.isCancelled else { return }
            let state = LibraryState.shared
            let neighbours = [state.queuePosition + 1, state.queuePosition - 1]
                .filter { state.queue.indices.contains($0) }
                .compactMap { state.song(state.queue[$0]) }
            barArt.removeAll { key, _ in !neighbours.contains { $0.id == key } }
            if let loaded {
                barArt.put(loaded, for: trackID)
                barShown = (picture, loaded)
            } else {
                barArt.remove(trackID)
            }
            barArtVersion &+= 1
            #if DEBUG
            if loaded == nil, let url = player.currentTrack?.artworkURL {
                debugLog("[AMR] bar art missing for %@", url.lastPathComponent)
            }
            #endif
            for song in neighbours where barArt.peek(song.id) == nil {
                guard !Task.isCancelled else { return }
                guard let image = await ArtworkLoader.barImage(from: song.artworkURL) else { continue }
                guard !Task.isCancelled else { return }
                barArt.put(image, for: song.id)
                barArtVersion &+= 1
            }
        }
        // Download success haptic — ONLY when the Library tab is actually
        // visible. Now Playing open with Library behind it doesn't count
        // (router.isPopupOpen), and neither do other tabs.
        .onChange(of: LibraryState.shared.downloadBatches) {
            guard router.tab == .library, !router.isPopupOpen else { return }
            Haptics.success()
        }
        // Onboarding: on the TAB view, outside the popup. Inside the popup content
        // this overlay's empty popup-items preference overwrote the real ones and
        // the music bar went blank.
        .overlay { MiniBarTipAnchor(enabled: player.currentTrack != nil && !router.isPopupOpen) }
        .tipViewStyle(CenteredIconTipStyle())
        .tipBackground(Color.clear)   // tips are glass only, no dark fill (owner)
    }

    var body: some View {
        let _ = LaunchProbe.mark("first content body")
        tabsAndLaunchWork
        .popup(
            // LNPopup bar restored: the real bar presents while a track is
            // loaded; MiniBar/SheetContainer are out.
            isBarPresented: Binding(
                // Native Now Playing replaces the LNPopup bar when enabled.
                get: { player.currentTrack != nil && NowPlayingHost.current == .lnPopup },
                set: { if !$0 && player.currentTrack == nil { router.isPopupOpen = false } }
            ),
            isPopupOpen: Binding(
                get: { router.isPopupOpen },
                set: { TouchLog.log("popup open set \($0)"); router.isPopupOpen = $0 }
            )
        ) {
            popupContent
        }
        // Environment for the popup machinery is read from context.environment
        // of the wrapper INSIDE .popup() — SwiftUI environment only flows
        // downward, so these must be applied AFTER .popup(), never before.
        // Reference-app dismiss: the whole player follows the finger down 1:1 and
        // closes on release (a real pull or a downward fling); horizontal
        // art-swipes never trigger it — they're owned by the player's full-
        // width top-region swipe layer (see swipeToSkipLayer in NowPlayingView)
        // and only ever skip tracks. (.snap rubberbanded the pull and only
        // closed past a huge snap-percent — that's why dismissal felt like it
        // needed force and sprang back.)
        .popupInteractionStyle(.drag)
        .popupCloseButtonStyle(.none) // no red X in Now Playing
        // framework haptics: fires once at the start of open (soft) — left/right
        // item paging keeps its own haptic via allowHapticFeedbackGenerationOnItemPaging
        .popupHapticFeedbackEnabled(false)   // owner: no haptic on tap-open
        // Formal minimization into the tab bar (scroll-down): without this
        // the bar never docks — it just sits there while the tab bar
        // collapses around it. Defaults true, but explicit beats sorry.
        .popupBarInheritsBottomBarMetrics(true)
        // Minimization watch: polls the real bar, feeds
        // minimizationWatch.minimized (read by PopupBarButtons). Customizers are
        // environment, read from the wrapper's context — so they live here,
        // AFTER .popup(), never inside popupContent (modifiers there never
        // reach the proxy).
        .popupBarCustomizer { [minimizationWatch] bar in
            minimizationWatch.watch(bar)
            if NowPlayingHost.current == .lnPopup {
                MiniBarFrame.shared.bar = bar
                MiniBarMenu.install(on: bar)
                MiniBarLoading.install(on: bar)
                MiniBarSlide.install(on: bar)
            }
        }
        // Solid popup backing: kills LNPopupContentView's internal glass so
        // there's no blur lagging behind the pull-to-dismiss drag.
        .popupContentViewCustomizer { contentView in
            contentView.isTranslucent = false
            PopupCloseProbe.shared.watch(contentView)
            contentView.backgroundEffect = nil
            // ANIMATION SPEC (now-playing-animation.md): the iOS 26 snapshot
            // content morph is why TAP opened differently from SWIPE — with
            // it off, both paths run the framework's classic translate of
            // the content view, and the owner's choreography rides that one
            // shared motion (tap ≡ swipe, invariant 1).
            contentView.allowsContentTransition = amrFrameworkTransition
            // ONE shared progress drives the whole choreography (blur ease,
            // art morph, bar-content blanking). Attached while closed so the
            // observer learns the bar-state frame.
            // TEST 1e: attached for read-only progress (drag bar, blur fade); with
            // amrFrameworkTransition the tick publishes progress and does nothing else.
            PopupTransitionProgress.shared.attach(contentView: contentView)
            // Rounded top corners while dragging down (screen radius; invisible at rest).
            if amrFrameworkTransition { contentView.ln_amrSetGlassCornerRadius(-2) }
            if !amrFrameworkTransition {
                PopupTransitionProgress.shared.barArtProvider = {
                    // ContentView is a struct — plain capture (a copy) reads the
                    // live @State backing; no weak applies.
                    guard let bar = minimizationWatch.currentBar else { return nil }
                    // GEOMETRY from the bar's real image view (public API), in
                    // window coordinates. The driver only calls this while the
                    // popup is QUIESCENT and sanity-checks the frame — v1's
                    // mid-relayout y=-20 capture is impossible now.
                    let iv = bar.imageView
                    let frame = iv.convert(iv.bounds, to: nil)
                    return (frame, player.currentTrack.flatMap { barArt.peek($0.id) })
                }
                // The BAR view itself, for the chrome choreography: mid-flight
                // the bar hides (it sits above the blur in the framework's
                // z-order) and reappears at ¼ dismissal per the spec.
                PopupTransitionProgress.shared.barViewProvider = {
                    minimizationWatch.currentBar
                }
            }
        }
        // ANIMATION SPEC: the morph carries FULL-RESOLUTION artwork — the
        // bar's baked 90px thumbnail turns to mush when blown up to the NP
        // slot. One async load per current track (cached in ArtworkLoader).
        .task(id: player.currentTrack?.id) {
            PopupTransitionProgress.shared.loadFullArt(from: player.currentTrack?.artworkURL)
            // Pre-warm the NP slot size (249.33pt) so the in-view art
            // cache-hits at the landing handoff instead of flashing the
            // placeholder square while AsyncImage resolves. Largest-wins:
            // never downgrades a bigger cached rendering.
            if let url = player.currentTrack?.artworkURL {
                _ = await Covers.load(url, pixels: Covers.pixels(points: 249.33))
            }
        }
        // Before Now Playing is mounted nothing publishes the morph's end size,
        // so the FIRST open flew to the traced paused box (249pt) even while the
        // art is zoomed to 342pt. Publish it from here until the view exists and
        // takes over (portrait only; landscape keeps the view's own correction).
        .onChange(of: player.isPlaying, initial: true) { _, playing in
            guard !nowPlayingMounted,
                  UIScreen.main.bounds.height > UIScreen.main.bounds.width else { return }
            PopupTransitionProgress.shared.npArtSide = playing ? 342.0 : 249.33
        }
        // removeDuplicates: the per-frame progress only reaches this body when an edge flips.
        .onReceive(transition.$progress.map { $0 > 0 }.removeDuplicates()) { inFlight = $0 }
        .onReceive(transition.$transitioning.removeDuplicates()) { transitioning = $0 }
        .onReceive(transition.$isDismissing.removeDuplicates()) { dismissing = $0 }
        .onChange(of: transitioning) { _, t in
            if t {
                // Build (or rather: keep) the Now Playing tree from the moment
                // a transition starts. Once set it is never cleared — the tree
                // costs nothing while the popup is shut, and NOT unmounting it
                // on close is what keeps the close-path teardown off the tab
                // bar's settling frame. See `nowPlayingMounted`.
                nowPlayingMounted = true
                // A menu dismissing exactly as the transition starts is the
                // one whose dismissal gets hijacked into an off-screen
                // zombie, so rip it before it can park. See MenuHealth.
                MenuHealth.healIfStuck(force: true)
            } else {
                let cap = TransitionFrameCapture.shared.recordedFrames
                TransitionFrameCapture.shared.saveLatest()
                if cap > 0 {
                    debugLog("[AMR] settle cap=\(cap)")
                }
                // Settle: the first tap after returning from Now Playing is
                // the one that used to die, so heal before the user can make
                // it (wedged pans are left behind by the transition itself).
                MenuHealth.healIfStuck()
            }
        }
        .onChange(of: router.isPopupOpen) { _, open in
            if open {
                // Belt to the transitioning edge's braces: a tap-open can
                // commit `router.isPopupOpen` without a transition pass having run
                // first. Sticky, so it also survives the close. See
                // `nowPlayingMounted`.
                nowPlayingMounted = true
                // No menu survives the transition: one left open across it
                // wedges and eats menu-item touches until restart.
                MenuHealth.healIfStuck(force: true)
            } else {
                // Two backstops: save the full post-landing trajectory for
                // the width/bottom investigation, plus the bar's rest chrome
                // (what the overlay's end state hands off to).
                for delay in [2.0, 6.0] {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        if !router.isPopupOpen {
                            TransitionFrameCapture.shared.saveLatest()
                            // Backstop the settle heal: anything that wedges
                            // as the dismissal finishes lands after the
                            // transition-changing edge, and nothing else
                            // samples it until a manual check.
                            MenuHealth.healIfStuck()
                        }
                    }
                }
            }
        }
    }

    // The popup bar pages by TRACK ID, not queue position: removing or
    // reordering an entry used to leave the bar showing one song while
    // another played (and tapping it played the wrong one). Duplicates of
    // one track share an id, so the set-path takes the first copy — the
    // remove/reorder case, the one that actually happens, is exact.
    private var queueTrackID: Binding<String> {
        Binding(
            get: {
                LibraryState.shared.nowPlaying?.id ?? ""
            },
            // Bar-driven pages land here (swiping the mini bar pages the item
            // list, then LNPopup writes the new id): that IS the skip. It was a
            // no-op, so the bar paged to the next song's title while the audio
            // stayed put. Duplicates of one track share an id, so prefer the
            // queue neighbour the user actually swiped to over the first copy.
            set: { id in
                MiniBarTip().invalidate(reason: .actionPerformed)   // swiped the bar
                let queue = LibraryState.shared.queue
                let position = LibraryState.shared.queuePosition
                guard queue.indices.contains(position), queue[position] != id else { return }
                let target = [position + 1, position - 1].first { queue.indices.contains($0) && queue[$0] == id }
                    ?? queue.firstIndex { $0 == id }
                if let target { player.playAtQueueIndex(target) }
            }
        )
    }

    private func popupItem(for track: MediaItem) -> PopupItem<String> {
        // ANIMATION SPEC (now-playing-animation.md Q5/Q15/Q16): the bar's
        // text/buttons vanish almost immediately on open; on dismissal the
        // whole bar UI (text included) reappears IMMEDIATELY, no fade, at ¼
        // of the way down — the chrome driver owns that timing, so here the
        // text just blanks for the whole open-transition window.
        let blank = transitioning && !dismissing
        // Missing audio: dimmed cover, no artist, title "Now Playing".
        let missing = track.id == player.currentTrack?.id && player.isTrackMissing(track)
        return PopupItem(
            id: track.id,
            title: blank ? "" : (missing ? "Now Playing" : track.title),
            subtitle: blank ? "" : (missing ? "" : Self.subtitle(for: track)),
            image: Image(uiImage: (barArtVersion > 0 ? barArt.peek(track.id) : nil) ?? ArtworkLoader.barPlaceholder),
            progress: player.duration > 0 ? Float(player.clock.time / player.duration) : 0
        ) {
            PopupBarTransport(minimized: minimizationWatch, player: player)
        }
    }

    static func subtitle(for track: MediaItem) -> String {
        if !track.artistName.isEmpty { return track.artistName }
        if let albumArtist = track.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return track.albumTitle ?? ""
    }

}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}

private struct TabSwitchLog: ViewModifier {
    let tab: AppTab

    func body(content: Content) -> some View {
        content.onChange(of: tab) { old, new in TouchLog.log("tab switch \(old) -> \(new)") }
    }
}
