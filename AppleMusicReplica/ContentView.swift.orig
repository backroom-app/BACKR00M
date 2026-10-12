import SwiftUI
import LNPopupUI

enum AppTab: Hashable {
    case home
    case radio
    case library
    case search
}

struct ContentView: View {
    @State private var selection: AppTab = .library

    // LNPopupUI state: the mini-player bar only exists while a REAL track is
    // loaded on the backend player. Bar presence and contents are driven
    // entirely by PlaybackCoordinator.
    @State private var isPopupOpen = false
    @State private var barArt: UIImage?
    @State private var skipGate = LNPopupSkipGate()
    @ObservedObject private var player = MusicBackend.shared.player
    @Environment(\.scenePhase) private var scenePhase

    // FIX(build): extracted from body — the compiler cannot type-check
    // the full TabView + .task + .popup expression as one unit in Release
    // ("unable to type-check this expression in reasonable time").
    private var popupContent: some View {
        Group {
            if let track = player.currentTrack {
                // The traced Now Playing screen, fed with the real backend
                // track + controls.
                let index = player.queuePosition
                let song = AlbumPresentation.makeSong(from: track, index: index)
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
                    song: song,
                    artists: subtitle(for: track),
                    artworkURL: track.artworkURL,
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
                    songID: track.id,
                    currentTrack: track,
                    // Live time feed for the play bar + labels.
                    currentTime: player.currentTime,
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
                // The popup content's backing gets the app's normal solid
                // gray, and the popup's OWN glass layer (LNPopupContentView's
                // internal UIVisualEffectView — the "liquid glass") is killed
                // via popupContentViewCustomizer: non-translucent + no effect
                // makes the framework swap the live blur for solid paint, so
                // there's no glass to lag behind the pull-to-dismiss drag.
                .popupContentBackgroundColor(Palette.controlBackground)
                .popupContentViewCustomizer { contentView in
                    contentView.isTranslucent = false
                    contentView.backgroundEffect = nil
                }
                .popupItems(selection: queueIndex) {
                    player.queue.indices.map { popupItem(at: $0) }
                }
            } else {
                Color.black
            }
        }
    }

    var body: some View {
        TabView(selection: $selection) {
            Tab("Home", systemImage: "house", value: AppTab.home) {
                HomeView()
            }

            Tab("Radio", systemImage: "dot.radiowaves.left.and.right", value: AppTab.radio) {
                RadioView()
            }

            Tab("Library", systemImage: "square.stack", value: AppTab.library) {
                LibraryView()
            }

            Tab("Search", systemImage: "magnifyingglass", value: AppTab.search, role: .search) {
                SearchView()
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .task {
            // One Apple Music auth prompt at launch + flush any Last.fm
            // scrobbles cached while the app was closed.
            await MusicBackend.shared.warmUp()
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
                        amrPublish("auto-open siteA track=\(player.currentTrack?.title ?? "nil") at \(Date())\n", name: "event-\(Int(Date().timeIntervalSince1970))-siteA.txt")
                        isPopupOpen = true
                        return
                    }
                    NSLog("[AMR-VERIFY] album=\(pick?.title ?? "?") track=\(t.title) needle=\(needle ?? "<first>")")
                    player.setVolume(0)
                    Task { try? await player.play(t) }
                }
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                await MainActor.run {
                    if player.currentTrack != nil {
                        amrPublish("auto-open siteB track=\(player.currentTrack?.title ?? "nil") at \(Date())\n", name: "event-\(Int(Date().timeIntervalSince1970))-siteB.txt")
                        isPopupOpen = true
                    }
                }
            }
        }
        // Scrobbles send automatically while listening AND when the app goes
        // to the background — anything still cached goes out right away.
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                Task { await MusicBackend.shared.scrobbleService.flushCache() }
            }
        }
        .task(id: player.currentTrack?.id) {
            // Cover art for the popup bar items (real artwork from the file's
            // own tags or the catalog — no more stock glyph).
            barArt = await ArtworkLoader.uiImage(from: player.currentTrack?.artworkURL)
        }
        .popup(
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
        .popupHapticFeedbackEnabled(true)
        // Build-91 telemetry: every popup open/close with track + timestamp.
        .onChange(of: isPopupOpen) { _, open in
            amrPublish("popup \(open ? "OPEN" : "CLOSED") track=\(player.currentTrack?.title ?? "nil") at \(Date())\n",
                       name: "event-\(Int(Date().timeIntervalSince1970))-\(open ? "open" : "closed").txt")
        }
    }

    // Paging the popup bar left/right jumps to that queue entry.
    private var queueIndex: Binding<Int> {
        Binding(
            get: { player.queuePosition },
            set: { player.playAtQueueIndex($0) }
        )
    }

    private func popupItem(at index: Int) -> PopupItem<Int> {
        let track = player.queue[index]
        return PopupItem(
            id: index,
            title: track.title,
            subtitle: subtitle(for: track),
            image: Image(uiImage: barArt ?? ArtworkLoader.notePlaceholder),
            progress: player.duration > 0 ? Float(player.currentTime / player.duration) : 0
        ) {
            ToolbarItemGroup(placement: .popupBar) {
                // play/pause first, then skip-forward (Apple Music order)
                Button { player.togglePlayPause() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .foregroundStyle(.white)
                }
                Button { player.skipToNext() } label: {
                    Image(systemName: "forward.fill")
                        .foregroundStyle(.white)
                }
            }
        }
    }

    private func subtitle(for track: MediaItem) -> String {
        if !track.artistName.isEmpty { return track.artistName }
        if let albumArtist = track.albumArtistName, !albumArtist.isEmpty { return albumArtist }
        return track.albumTitle ?? ""
    }

}


#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
