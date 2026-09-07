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
    @ObservedObject private var player = MusicBackend.shared.player
    @ObservedObject private var library = MediaLibrary.shared
    @Environment(\.scenePhase) private var scenePhase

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
            // Launch: show the cached library instantly, run the incremental
            // background scan, and flush any Last.fm scrobbles cached while
            // the app was closed.
            await MusicBackend.shared.warmUp()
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
            if let track = player.currentTrack {
                // The traced Now Playing screen, fed with the real backend
                // track + controls.
                let index = player.queuePosition
                let song = AlbumPresentation.makeSong(from: track, index: index)
                NowPlayingView(
                    song: song,
                    artists: subtitle(for: track),
                    artworkURL: track.artworkURL,
                    isPlaying: player.isPlaying,
                    onTogglePlay: { player.togglePlayPause() },
                    onNext: { player.skipToNext() },
                    onPrevious: { player.skipToPrevious() },
                    onDismiss: { isPopupOpen = false },
                    songID: track.id,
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
                    isOpen: isPopupOpen
                )
                .popupItems(selection: queueIndex) {
                    player.queue.indices.map { popupItem(at: $0) }
                }
            } else {
                Color.black
            }
        }
        // Environment for the popup machinery is read from context.environment
        // of the wrapper INSIDE .popup() — SwiftUI environment only flows
        // downward, so these must be applied AFTER .popup(), never before.
        // Apple-like dismiss: the whole player follows the finger down 1:1 and
        // closes on release (a real pull or a downward fling); art-swipes
        // never trigger it since they're horizontal and owned by the artwork's
        // high-priority gesture. (.snap rubberbanded the pull and only closed
        // past a huge snap-percent — that's why dismissal felt like it needed
        // force and sprang back.)
        .popupInteractionStyle(.drag)
        .popupCloseButtonStyle(.none) // no red X in Now Playing
        // framework haptics: fires once at the start of open (soft) — left/right
        // item paging keeps its own haptic via allowHapticFeedbackGenerationOnItemPaging
        .popupHapticFeedbackEnabled(true)
        // A background scan found new/edited songs in the Music folder: the
        // database on disk is already refreshed, but this session keeps showing
        // its launch snapshot — ask for a restart to see the changes.
        .alert("Library Updated", isPresented: updateNoticeBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(updateNoticeText)
        }
    }

    // MARK: - Restart notice (new / re-tagged songs found by background scan)

    private var updateNoticeBinding: Binding<Bool> {
        Binding(
            get: { library.updateNotice != nil },
            set: { if !$0 { library.updateNotice = nil } }
        )
    }

    private var updateNoticeText: String {
        guard let notice = library.updateNotice else { return "" }
        var parts: [String] = []
        if notice.added > 0 {
            parts.append("\(notice.added) new \(notice.added == 1 ? "song" : "songs")")
        }
        if notice.updated > 0 {
            parts.append("\(notice.updated) \(notice.updated == 1 ? "song" : "songs") with changed tags")
        }
        return "Found \(parts.joined(separator: " and ")) in your Music folder. Restart the app to see \(notice.added > 0 ? "them" : "the updates")."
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
