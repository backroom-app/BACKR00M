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
        if UIImage(systemName: wanted) != nil { return wanted }
        return "square.stack"
    }
    case home
    case radio
    case library
    case search
}

struct ContentView: View {
    @State private var selection: AppTab = ContentView.snapshotTab ?? .library
    /// `-AMR-autoalbum <substring>`: presents that album on launch and writes a
    /// snapshot, so an album page can be captured and measured without anyone
    /// tapping the camera or navigating to it. Never set without the launch
    /// argument, so it costs nothing in a normal run.
    @State private var autoAlbum: LocalAlbum? = nil
    /// Observed so the tab tint follows the redesign switch live (selected
    /// tab red with the redesign, basic blue without — same convention as
    /// the artwork-selection ring in MusicViews).
    @ObservedObject private var mod = ModSettings.shared
    /// Shared search text: SearchView binds it for results, and the
    /// detached-search mode binds it to the TabView-level searchable field
    /// (the tab-chrome morph) through TabChromeSearch below.
    @State private var tabSearchQuery = ""
    /// Search field focus. Set only by RE-tapping the selected Search tab:
    /// the first tap just opens the tab (keyboard stayed up and covered the
    /// toolbar's module menu).
    @State private var searchFieldActive = false

    /// Search-activation wiring for the detached iOS 26 search tab only
    /// (connectedSearchTab ON; relaunch-applied like the role itself).
    /// System pattern per the iOS 26 docs: `.searchable` lives INSIDE the
    /// search tab's NavigationStack (see SearchView's ConnectedSearchField)
    /// so the detached button morphs into the field when selected — and the
    /// minimized pill keeps its search entry. The TabView itself only gets
    /// `.tabViewSearchActivation`, which routes tab-bar search taps to the
    /// search tab. With the joined pill (OFF) there is no search-role tab,
    /// so this applies nothing and no stray field appears on other tabs.
    private struct TabChromeSearch: ViewModifier {
        func body(content: Content) -> some View {
            if ModSettings.shared.connectedSearchTab {
                // NOT `.searchTabSelection`: that opened the field + keyboard on
                // every selection. Re-tapping the tab focuses it instead (see
                // the selection binding).
                content
            } else {
                content
            }
        }
    }

    /// Snapshot hook for the comparison rig: launching the simulator build with
    /// `-snapshotTab search` opens straight onto Search, so a capture needs no
    /// human tapping. Debug only — the phone build ignores it.
    static var snapshotTab: AppTab? {
        #if DEBUG
        // AMR_TAB=home|radio|library|search opens that tab (hands-off screenshots).
        switch ProcessInfo.processInfo.environment["AMR_TAB"] ?? UserDefaults.standard.string(forKey: "snapshotTab") {
        case "home": return .home
        case "radio": return .radio
        case "library": return .library
        case "search": return .search
        default: return nil
        }
        #else
        return nil
        #endif
    }

    // LNPopup owns the bar + sheet again (OwnSheet MiniBar reverted —
    // LNPopupBar is the mini player). isPopupOpen is the sheet state.
    @State private var isPopupOpen = false
    @State private var barArt: UIImage?
    // ANIMATION SPEC: shared open/dismiss progress — drives the bar-content
    // blanking here and (via the controller) the art morph.
    @ObservedObject private var transition = PopupTransitionProgress.shared
    @State private var skipGate = LNPopupSkipGate()
    @ObservedObject private var player = MusicBackend.shared.player
    @Environment(\.scenePhase) private var scenePhase
    /// Watches the real popup-bar frame (see PopupBarFrameWatch below).
    // @State, not @StateObject: owned but NOT observed here. Observing it
    // re-rendered this whole tree on every minimize/expand and re-sent every
    // bar item, which blinked the title/artist. Only PopupBarTransport (the
    // buttons) observes `minimized`.
    @State private var minimizationWatch = PopupBarMinimizationWatch()
    /// LATched "Now Playing is built" flag — see `popupContent`.
    ///
    /// This exists to keep the launch saving WITHOUT the close-path flicker.
    /// Building the tree only while `isPopupOpen || progress > 0 ||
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
               nowPlayingMounted || isPopupOpen
                   || transition.progress > 0 || transition.transitioning,
               let track = player.currentTrack {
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
                    SwipePreview(title: $0.title, artists: subtitle(for: $0))
                }
                let swipeNext = player.previewNext().map {
                    SwipePreview(title: $0.title, artists: subtitle(for: $0))
                }
                NowPlayingView(
                    song: missingSong ? Song(number: song.number, title: "Now Playing", durationSeconds: song.durationSeconds, backendIndex: song.backendIndex, sourceID: song.sourceID, discNumber: song.discNumber, unnumbered: song.unnumbered) : song,
                    artists: missingSong ? "" : subtitle(for: track),
                    artworkURL: missingSong ? nil : track.artworkURL,
                    isPlaying: Binding(
                        get: { player.isPlaying },
                        set: { player.setPlaying($0) }
                    ),
                    onTogglePlay: { player.togglePlayPause() },
                    onNext: { player.skipToNext() },
                    onPrevious: { player.skipToPrevious() },
                    onDismiss: { isPopupOpen = false },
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
                    isOpen: isPopupOpen,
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
            player.queue.indices.map { popupItem(at: $0) }
        }
        // Keep the bar's thin progress line live off the clock alone:
        // the 5 Hz rebuild of this whole tree (and every popup item)
        // is exactly what made the app feel heavy while music played.
        .background(PopupBarProgressSink(clock: player.clock,
                                         duration: player.duration))
        .onChange(of: isPopupOpen) { _, open in
            if open { MiniBarTip().invalidate(reason: .actionPerformed) }   // opened the player
        }
    }

    var body: some View {
        let _ = LaunchProbe.mark("first content body")
        // Hoisted: keeps the TabView overload solver fast (was timing out).
        let libraryIcon = AppTab.libraryTabIcon
        TabView(selection: Binding(get: { selection }, set: { tapped in
            // Re-tap of the tab you're on: Search focuses its field.
            if tapped == selection, tapped == .search { searchFieldActive = true }
            selection = tapped
        })) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                HomeExploreView()
            }

            Tab("Stats", systemImage: "chart.bar.xaxis", value: AppTab.radio) {
                RadioView()
            }

            Tab("Library", systemImage: libraryIcon, value: AppTab.library) {
                LibraryView()
            }

            Tab("Search", systemImage: "magnifyingglass", value: AppTab.search,
                // `.role: .search` (TabRole.search) is the DETACHED search
                // button — the system draws it apart from the other tabs, which
                // is the iOS 26 "separate search tab" look. `nil` is the plain
                // tab that sits in the bar with Home / Radio / Library, i.e.
                // the iOS 27 search tab.
                //
                // OWNER SETTING: ON = the iOS 26 separate tab, OFF = the iOS 27
                // connected tab (the default).
                role: ModSettings.shared.connectedSearchTab ? .search : nil
            ) {
                SearchView(query: $tabSearchQuery, fieldActive: $searchFieldActive)
            }
        }
        // Every tab minimizes on scroll-down, search included: the
        // search-role tab + its inner searchable field (see SearchView)
        // collapse search into its own minimized entry — current tab,
        // music bar, search — instead of dropping it.
        .tabBarMinimizeBehavior(.onScrollDown)
        // Scoped tab tint (plan B): the appearance proxy never recolored the
        // live glass bar, so the tint is back — on the TabView only, with
        // every previously-painted site explicitly neutralized (white
        // settings x, green switches, white Track Info buttons, monochrome
        // menus via plainMenuTint, explicit system-red destructives). Same
        // single source as every other red/blue switch: ModSettings.themeRed.
        // If anything OUTSIDE the tab bar changes color with that switch, the
        // screen is missing a neutralizer — report it.
        .tint(ModSettings.themeRed)
        .modifier(TabChromeSearch())
        // Album page the `-AMR-autoalbum` probe opens (nil in every normal run).
        .fullScreenCover(item: $autoAlbum) { album in
            NavigationStack { LocalAlbumView(album: album) }
        }
        // (-AMR-capture blackout REMOVED: frames are captured as geometry text
        // now, not pixels, so the overlay only made the screen unusable. The
        // flag still enables the frame log.)
        .task {
            // One Apple Music auth prompt at launch + flush any Last.fm
            // scrobbles cached while the app was closed.
            await MusicBackend.shared.warmUp()
            // Finish any album download the app was killed in the middle of.
            Task { await OfflineDownloadManager.shared.resumePendingBatches() }
            // Build Now Playing in the background shortly after launch, so the first open
            // flies like the later ones (its cover player and art zoom are already live).
            Task {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                if player.currentTrack != nil, !nowPlayingMounted { nowPlayingMounted = true }
            }
            #if DEBUG
            // FLIGHT FREEZE TEST: AMR_FREEZEOPEN=1 opens Now Playing on the restored track 5s after
            // launch; LNPopup's animator holds the open at 97% for 6s, then lands (screenshot both).
            if ProcessInfo.processInfo.environment["AMR_FREEZEOPEN"] != nil {
                try? await Task.sleep(nanoseconds: 5_000_000_000)
                if player.currentTrack != nil { isPopupOpen = true }
            }
            // UNATTENDED NOW PLAYING CAPTURE: AMR_NPCAPTURE="<album substring>" plays that album's
            // first track muted, pauses it at 0:00 and opens the player, ready for
            // `pymobiledevice3 developer dvt screenshot`. Replaces the queue, so test launches only.
            if let needle = ProcessInfo.processInfo.environment["AMR_NPCAPTURE"]?.lowercased() {
                await MediaLibrary.shared.refresh()
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                if let album = MediaLibrary.shared.albums.first(where: { $0.title.lowercased().contains(needle) }),
                   let track = album.tracks.first {
                    player.setVolume(0)
                    try? await player.play(track, queue: album.tracks)
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    player.pause()
                    player.seek(to: 0)
                    isPopupOpen = true
                }
            }
            #endif
            // UNATTENDED ALBUM CAPTURE: `-AMR-autoalbum "<album substring>"`
            // opens that album page on launch, waits for the list to settle and
            // writes Documents/snapshots/auto-latest.png — the same file the
            // artwork triple-tap writes, so the pull/measure loop needs no
            // hands on the phone. Combine with`--terminate-existing` on launch.
            // The needle can come from either channel: `devicectl` parses a
            // leading-dash argument of its own accord, so the environment
            // variable is the one the automation uses (AMR_AUTOALBUM=music).
            let probeArgs = ProcessInfo.processInfo.arguments
            let probeNeedle: String? = {
                if let probe = probeArgs.firstIndex(of: "-AMR-autoalbum") {
                    return probe + 1 < probeArgs.count ? probeArgs[probe + 1] : ""
                }
                return ProcessInfo.processInfo.environment["AMR_AUTOALBUM"]
            }()
            if let needle = probeNeedle?.lowercased() {
                await MediaLibrary.shared.refresh()
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                await MainActor.run {
                    let albums = MediaLibrary.shared.albums
                    let pick = albums.first { $0.title.lowercased().contains(needle) }
                        ?? albums.first
                    NSLog("[AMR-AUTOALBUM] pick=\(pick?.title ?? "none") needle=\(needle)")
                    autoAlbum = pick
                }
                // Layout, first paint and the blurred backdrop all land inside
                // this window; 2.5s is the measured settle for a full page.
                try? await Task.sleep(nanoseconds: 2_500_000_000)
                #if DEBUG
                DebugSnapshot.save(tag: "auto")
                NSLog("[AMR-AUTOALBUM] snapshot written")
                #endif
            }
            // ROUND 45 autonomous-probe hook: `-AMR-openplayer YES` loads the
            // first library track MUTED (system volume 0 — the Panache probe
            // must not blast audio uninvited) and opens the player, so the
            // 64x64 GPU probe fires without anyone touching the phone. This
            // is what makes the decoded-block A/B bisect loop unattended.
            if ProcessInfo.processInfo.arguments.contains("-AMR-openplayer") {
                // ROUND 46: `-AMR-album "<substring>"` picks WHICH album, matched
                // case-insensitively against the album title. The backdrop is now
                // verified per-album against three real Apple recordings
                // (reverse/measurements/apple_backdrop.json), and that comparison
                // only means something if all three can be captured unattended —
                // tapping through them by hand on every build was the bottleneck.
                let args = ProcessInfo.processInfo.arguments
                let needle = args.enumerated()
                    .first { $0.element == "-AMR-album" }
                    .flatMap { $0.offset + 1 < args.count ? args[$0.offset + 1] : nil }?
                    .lowercased()
                await MediaLibrary.shared.refresh()
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                await MainActor.run {
                    let albums = MediaLibrary.shared.albums
                    let pick = (needle == nil ? nil
                        : albums.first { $0.title.lowercased().contains(needle!) })
                        ?? albums.first
                    guard player.currentTrack == nil, let t = pick?.tracks.first else {
                        isPopupOpen = true
                        return
                    }
                    NSLog("[AMR-VERIFY] album=\(pick?.title ?? "?") track=\(t.title) needle=\(needle ?? "<first>")")
                    player.setVolume(Float(UserDefaults.standard.double(forKey: "AMR-volume"))) // default 0 = muted
                    Task { try? await player.play(t) }
                }
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                await MainActor.run { if player.currentTrack != nil { isPopupOpen = true } }
                // `-AMR-resume YES`: make sure playback is RUNNING (volume stays whatever -AMR-volume says, default 0).
                if UserDefaults.standard.bool(forKey: "AMR-resume") {
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    await MainActor.run { if !player.isPlaying { player.togglePlayPause() }; NSLog("[AMR-RESUME] isPlaying=\(player.isPlaying)") }
                }
            }
            #if DEBUG
            // Load-time test, hands-off: AMR_PLAYTEST="<album substring>" plays that
            // album's first 6 songs MUTED, 5s apart, as if tapped; the [AMR][timing]
            // lines in the console give tap -> audible per song.
            if let needle = ProcessInfo.processInfo.environment["AMR_PLAYTEST"]?.lowercased() {
                await MediaLibrary.shared.refresh()
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                let tracks: [MediaItem] = await MainActor.run {
                    let albums = MediaLibrary.shared.albums
                    let pick = albums.first { $0.title.lowercased().contains(needle) } ?? albums.first
                    NSLog("[AMR-PLAYTEST] album=\(pick?.title ?? "none")")
                    // Main-thread stall watchdog: logs any gap >120ms in main's response.
                    Thread.detachNewThread {
                        while true {
                            let sent = CFAbsoluteTimeGetCurrent()
                            let done = DispatchSemaphore(value: 0)
                            DispatchQueue.main.async { done.signal() }
                            done.wait()
                            let lag = CFAbsoluteTimeGetCurrent() - sent
                            if lag > 0.12 { NSLog("[AMR][stall] main blocked %dms", Int(lag * 1000)) }
                            Thread.sleep(forTimeInterval: 0.05)
                        }
                    }
                    player.setVolume(0)
                    return pick?.tracks ?? []
                }
                for t in tracks.prefix(6) {
                    await MainActor.run { Task { try? await player.play(t, queue: tracks) } }
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                }
                NSLog("[AMR-PLAYTEST] done")
            }
            // AMR_SEARCHTEST="query|query|…": search each, play the top song MUTED,
            // as a tap on a search result would; [AMR][timing] gives match/link/audible.
            if let list = ProcessInfo.processInfo.environment["AMR_SEARCHTEST"] {
                LaunchProbe.mark("searchtest")
                await MainActor.run { player.setVolume(0) }
                try? await Task.sleep(nanoseconds: 3_000_000_000) // modules warm up
                for query in list.split(separator: "|").map(String.init) {
                    let t0 = CFAbsoluteTimeGetCurrent()
                    let before = await MainActor.run { SearchService.shared.rows.map(\.id) }
                    await MainActor.run { SearchService.shared.search(query) }
                    var songs: [MediaItem] = []
                    for _ in 0..<100 {
                        try? await Task.sleep(nanoseconds: 100_000_000)
                        songs = await MainActor.run {
                            SearchService.shared.rows.compactMap { if case .song(let s) = $0 { return s }; return nil }
                        }
                        let head = await MainActor.run { SearchService.shared.rows.map(\.id) }
                        if !songs.isEmpty, head != before { break }
                    }
                    NSLog("[AMR-SEARCHTEST] \"%@\" results in %dms (%d songs)", query,
                          Int((CFAbsoluteTimeGetCurrent() - t0) * 1000), songs.count)
                    // Settle: the final (ranked) list is what a real tap gets.
                    for _ in 0..<60 {
                        if await MainActor.run(body: { !SearchService.shared.isSearching }) { break }
                        try? await Task.sleep(nanoseconds: 100_000_000)
                    }
                    songs = await MainActor.run {
                        SearchService.shared.rows.compactMap { if case .song(let s) = $0 { return s }; return nil }
                    }
                    NSLog("[AMR-SEARCHTEST] final top: %@", songs.prefix(3).map { "\($0.title) — \($0.artistName)" }.joined(separator: " | "))
                    guard let first = songs.first else { continue }
                    NSLog("[AMR-SEARCHTEST] playing \"%@\"", first.title)
                    if let id = first.appleStoreID {
                        let f0 = CFAbsoluteTimeGetCurrent()
                        let facts = await AppleSearchSuggestions.shared.albumFacts(forTrackID: id)
                        NSLog("[AMR-SEARCHTEST] album facts fetched in %dms (%@)",
                              Int((CFAbsoluteTimeGetCurrent() - f0) * 1000), facts == nil ? "none" : "ok")
                    }
                    await MainActor.run { Task { try? await player.play(first, queue: songs) } }
                    try? await Task.sleep(nanoseconds: 9_000_000_000)
                }
                NSLog("[AMR-SEARCHTEST] done")
            }
            #endif
            // ROUND 47 autonomous-probe hook: `-AMR-cycle` runs a full
            // open→dismiss→open→dismiss→open cycle (muted) so the transition
            // driver's trace can be verified END-TO-END without hands on the
            // phone. Skipped if a track is already loaded.
            if ProcessInfo.processInfo.arguments.contains("-AMR-cycle") {
                if player.currentTrack == nil {
                    await MediaLibrary.shared.refresh()
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    await MainActor.run {
                        player.setVolume(0)
                        if let t = MediaLibrary.shared.albums.first?.tracks.first {
                            Task { try? await player.play(t) }
                        }
                    }
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                }
                NSLog("[AMR-CYCLE] begin")
                let stops: [(open: Bool, delay: Double)] = [
                    (true, 3.0), (false, 2.5), (true, 3.0), (false, 2.5), (true, 3.0)
                ]
                for stop in stops {
                    await MainActor.run { isPopupOpen = stop.open }
                    try? await Task.sleep(nanoseconds: UInt64(stop.delay * 1_000_000_000))
                }
                NSLog("[AMR-CYCLE] done")
                return
            }
        }
        // Scrobbles send automatically while listening AND when the app goes
        // to the background — anything still cached goes out right away.
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                // Two things must not wait for the ticker:
                // 1. the scrobbles still cached
                // 2. the playback session — the ticker only writes every 5s,
                //    and a swipe-up kill is the most common way to lose a
                //    position.
                MusicBackend.shared.player.persistSession()
                Task { await MusicBackend.shared.scrobbleService.flushCache() }
            }
        }
        .task(id: player.currentTrack?.id) {
            // Cover art for the popup bar items (real artwork from the file's
            // own tags or the catalog — no more stock glyph). Baked with the
            // traced border: the bar image view is framework-rendered.
            // Retries while missing (bounded ~30s; the task cancels on track
            // change anyway): a transient remote blip must not blank the bar
            // for the whole song — the views keep retrying too. The URL is
            // re-read per attempt so a mid-flight repair still lands.
            var loaded: UIImage? = nil
            var attempt = 0
            while loaded == nil, attempt < 20, !Task.isCancelled {
                let url = player.currentTrack?.artworkURL
                loaded = await ArtworkLoader.barImage(from: url)
                if loaded == nil, let url {
                    // The bar's own load failed while fullscreen shows art:
                    // reuse whatever the grid/fullscreen pipeline already
                    // decoded (its pre-warm runs in the task below), baked to
                    // the bar treatment synchronously.
                    await ArtworkCache.shared.remember(url, pixels: ArtworkCache.pixels(for: 90))
                    if let img = ArtworkCache.shared.image(for: url) {
                        loaded = ArtworkLoader.bakedBar(src: img, key: url.absoluteString + ".bar90")
                    }
                }
                if loaded != nil || url == nil { break }
                attempt += 1
                try? await Task.sleep(nanoseconds: 1_500_000_000)
            }
            guard !Task.isCancelled else { return }
            barArt = loaded
            if loaded == nil, let url = player.currentTrack?.artworkURL {
                NSLog("[AMR] bar art missing for %@", url.lastPathComponent)
            }
        }
        // Download success haptic — ONLY when the Library tab is actually
        // visible. Now Playing open with Library behind it doesn't count
        // (isPopupOpen), and neither do other tabs.
        .onReceive(NotificationCenter.default.publisher(for: .AMRDownloadBatchCompleted)) { _ in
            guard selection == .library, !isPopupOpen else { return }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        // Onboarding: on the TAB view, outside the popup. Inside the popup content
        // this overlay's empty popup-items preference overwrote the real ones and
        // the music bar went blank.
        .overlay { MiniBarTipAnchor(enabled: player.currentTrack != nil && !isPopupOpen) }
        .tipViewStyle(CenteredIconTipStyle())
        .tipBackground(Color.clear)   // tips are glass only, no dark fill (owner)
        .popup(
            // LNPopup bar restored: the real bar presents while a track is
            // loaded; MiniBar/SheetContainer are out.
            isBarPresented: Binding(
                get: { player.currentTrack != nil },
                set: { if !$0 && player.currentTrack == nil { isPopupOpen = false } }
            ),
            isPopupOpen: $isPopupOpen
        ) {
            popupContent
        }
        // Environment for the popup machinery is read from context.environment
        // of the wrapper INSIDE .popup() — SwiftUI environment only flows
        // downward, so these must be applied AFTER .popup(), never before.
        // Apple-like dismiss: the whole player follows the finger down 1:1 and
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
        // minimizationWatch.minimized (toolbar above). Customizers are
        // environment, read from the wrapper's context — so they live here,
        // AFTER .popup(), never inside popupContent (modifiers there never
        // reach the proxy).
        .popupBarCustomizer { [minimizationWatch] bar in
            minimizationWatch.watch(bar)
            MiniBarFrame.shared.bar = bar
        }
        // Solid popup backing: kills LNPopupContentView's internal glass so
        // there's no blur lagging behind the pull-to-dismiss drag.
        .popupContentViewCustomizer { contentView in
            contentView.isTranslucent = false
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
                    return (frame, barArt)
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
                await ArtworkCache.shared.remember(url, pixels: ArtworkCache.pixels(for: 249.33))
            }
        }
        // Before Now Playing is mounted nothing publishes the morph's end size,
        // so the FIRST open flew to the traced paused box (249pt) even while the
        // art is zoomed to 342pt. Publish it from here until the view exists and
        // takes over (portrait only; landscape keeps the view's own correction).
        .onChange(of: player.currentTrack?.id, initial: true) { _, _ in
            // Have the animated cover's player ready before the bar is tapped.
            if let t = player.currentTrack, let album = t.albumTitle {
                FlightVideoPrewarm.shared.prepare(AnimatedArtworkService.shared.cachedAlbumMotionVideo(
                    albumTitle: album, artist: t.albumArtistName ?? t.artistName))
            } else {
                FlightVideoPrewarm.shared.prepare(nil)
            }
        }
        .onChange(of: player.isPlaying, initial: true) { _, playing in
            guard !nowPlayingMounted,
                  UIScreen.main.bounds.height > UIScreen.main.bounds.width else { return }
            PopupTransitionProgress.shared.npArtSide = playing ? 342.0 : 249.33
        }
        .onChange(of: transition.transitioning) { _, t in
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
                    NSLog("[AMR] settle cap=\(cap)")
                }
                // Settle: the first tap after returning from Now Playing is
                // the one that used to die, so heal before the user can make
                // it (wedged pans are left behind by the transition itself).
                MenuHealth.healIfStuck()
            }
        }
        .onChange(of: isPopupOpen) { _, open in
            if open {
                // Belt to the transitioning edge's braces: a tap-open can
                // commit `isPopupOpen` without a transition pass having run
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
                        if !isPopupOpen {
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
                guard player.queue.indices.contains(player.queuePosition) else { return "" }
                return player.queue[player.queuePosition].id
            },
            // Bar-driven pages land here (swiping the mini bar pages the item
            // list, then LNPopup writes the new id): that IS the skip. It was a
            // no-op, so the bar paged to the next song's title while the audio
            // stayed put. Duplicates of one track share an id, so prefer the
            // queue neighbour the user actually swiped to over the first copy.
            set: { id in
                MiniBarTip().invalidate(reason: .actionPerformed)   // swiped the bar
                let queue = player.queue
                let position = player.queuePosition
                guard queue.indices.contains(position), queue[position].id != id else { return }
                let target = [position + 1, position - 1].first { queue.indices.contains($0) && queue[$0].id == id }
                    ?? queue.firstIndex { $0.id == id }
                if let target { player.playAtQueueIndex(target) }
            }
        )
    }

    private func popupItem(at index: Int) -> PopupItem<String> {
        let track = player.queue[index]
        // ANIMATION SPEC (now-playing-animation.md Q5/Q15/Q16): the bar's
        // text/buttons vanish almost immediately on open; on dismissal the
        // whole bar UI (text included) reappears IMMEDIATELY, no fade, at ¼
        // of the way down — the chrome driver owns that timing, so here the
        // text just blanks for the whole open-transition window.
        let blank = transition.transitioning && !transition.isDismissing
        // Missing audio: placeholder art, no artist, title "Now Playing".
        let missing = player.isTrackMissing(track)
        return PopupItem(
            id: track.id,
            title: blank ? "" : (missing ? "Now Playing" : track.title),
            subtitle: blank ? "" : (missing ? "" : subtitle(for: track)),
            image: Image(uiImage: missing ? ArtworkLoader.barPlaceholder : (barArt ?? ArtworkLoader.barPlaceholder)),
            progress: player.duration > 0 ? Float(player.clock.time / player.duration) : 0
        ) {
            PopupBarTransport(minimized: minimizationWatch, player: player)
        }
    }

    private func subtitle(for track: MediaItem) -> String {
        if !track.artistName.isEmpty { return track.artistName }
        if let albumArtist = track.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return track.albumTitle ?? ""
    }

}

/// The mini player's transport buttons (play/pause, and skip-forward when the
/// bar is floating).
///
/// Extracted for one reason: `minimized` used to be read inside
/// `ContentView.body` (via `popupItem(at:)`), so every flip of the docking
/// state re-evaluated the ENTIRE app body — including the Library album grid.
/// That flip is driven by a 0.15s poll and happens exactly at the scroll
/// threshold where the bar docks, which is why the FPS drop showed up as a
/// "scroll threshold" hitch and not as a general scroll cost. Observing the
/// watch here keeps the invalidation in the bar, where the state is used.
private struct PopupBarTransport: ToolbarContent {
    let minimized: PopupBarMinimizationWatch
    @ObservedObject var player: PlaybackCoordinator

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .popupBar) {
            PopupBarButtons(watch: minimized, player: player)
        }
    }
}

/// Play + forward. Minimized (inline, docked in the tab bar) collapses the
/// forward button. It reads the bar's placement from the ENVIRONMENT, which
/// updates in the same layout pass as the system's minimize animation. The
/// old 0.15s poll changed the layout after that animation finished, so the
/// title faded out (no room) and then back in once the button collapsed —
/// the blink. Floating: adjacent 44pt buttons, glyph centers 43.67 apart
/// (trace ink: play 276->289.67, FF 314->339), trailing pad 2.
private struct PopupBarButtons: View {
    /// Trait-driven (see PopupBarMinimizationWatch.watch): flips in the same
    /// pass as the system's minimize. The environment value is also read in
    /// case it does reach this view.
    @ObservedObject var watch: PopupBarMinimizationWatch
    @ObservedObject var player: PlaybackCoordinator
    @Environment(\.popupBarPlacement) private var placement

    var body: some View {
        let minimized = watch.minimized || placement == .inline
        HStack(spacing: 0) {
            Button { player.togglePlayPause() } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            // Mini-bar skip: enabled exactly when an up-next song exists.
            Button { player.skipToNext() } label: {
                Image(systemName: "forward.fill")
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            .disabled(!player.canSkipNext() || minimized)
            .opacity(minimized ? 0 : (player.canSkipNext() ? 1 : 0.35))
            .frame(width: minimized ? 0 : 44)
            .clipped()
        }
        .padding(.trailing, 2)
    }
}


#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}

/// Watches the popup bar's minimization state for the toolbar (tight
/// layout + no fast-forward while docked into the tab bar). Reads the
/// framework's own signal: the `popupBarEnvironment` trait override the
/// controller sets on the bar itself (regular = floating above the tab
/// bar, inline = docked into the collapsed tab bar).
///
/// Why polling, not KVO: UIView exposes no trait-change callback (that's
/// a UIViewController API) and UIView.frame is not KVO-compliant — both
/// earlier detectors sat silent forever. A 0.15s main-runloop poll in
/// .common modes fires even mid-scroll, which is when docking happens.
///
/// Concurrency: UIKit layout always runs on main; every touch of state
/// goes through MainActor.assumeIsolated (traps loudly if that ever stops
/// being true). @unchecked Sendable is sound for the same reason — main-only.
private final class PopupBarMinimizationWatch: ObservableObject, @unchecked Sendable {
    @Published var minimized = false
    private weak var bar: LNPopupBar?
    private var timer: Timer?

    /// Live bar reference for the transition choreography (art-thumb capture).
    var currentBar: LNPopupBar? { bar }

    /// Called on the main thread (UIKit apply path).
    func watch(_ bar: LNPopupBar) {
        MainActor.assumeIsolated {
            if let current = self.bar, current === bar { return }
            self.timer?.invalidate()
            self.bar = bar
            self.check(bar)
            // Immediate: the bar calls back the moment its minimized trait
            // flips, inside the system's own layout pass. The poll below
            // stays only as a fallback — on its own it collapsed the skip
            // button ~0.15s late, so the title faded out (no room) and back
            // in (the blink).
            bar.registerForTraitChanges([LNPopupBar.EnvironmentTrait.self]) { [weak self] (bar: LNPopupBar, _: UITraitCollection) in
                self?.check(bar)
            }
            let timer = Timer(timeInterval: 0.15, repeats: true) { [weak self, weak bar] _ in
                MainActor.assumeIsolated {
                    guard let self, let bar else { return }
                    self.check(bar)
                }
            }
            // .common modes: the default mode stalls during scrolling, and
            // scroll-down is precisely the gesture that minimizes the bar.
            RunLoop.main.add(timer, forMode: .common)
            self.timer = timer
        }
    }

    private func check(_ bar: LNPopupBar) {
        MainActor.assumeIsolated {
            let isMin = bar.traitCollection.popupBarEnvironment == .inline
            if isMin != self.minimized { self.minimized = isMin }
            if MiniBarFrame.shared.minimized != isMin { MiniBarFrame.shared.minimized = isMin }
        }
    }
}

///
/// It sits inside the popup content (so it descends from the bar's hosting
/// controller) and emits LNPopupUI's progress preference each tick, which the
/// hosting controller applies to the bar's current item in place. That keeps
/// the mini-player's progress moving without ContentView rebuilding the popup
/// content — and its one-item-per-queue-entry array — 5×/second.
private struct PopupBarProgressSink: View {
    @ObservedObject var clock: PlaybackClock
    let duration: TimeInterval

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .popupProgress(duration > 0
                ? Float(min(max(clock.time / duration, 0), 1))
                : 0)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
