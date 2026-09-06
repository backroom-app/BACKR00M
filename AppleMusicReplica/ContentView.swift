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
    // loaded on the backend player — the old placeholder/sample song is gone.
    // Bar presence and contents are driven entirely by PlaybackCoordinator.
    @State private var isPopupOpen = false
    @ObservedObject private var player = MusicBackend.shared.player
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
            // One Apple Music auth prompt at launch + flush any Last.fm
            // scrobbles cached while the app was closed.
            await MusicBackend.shared.warmUp()
        }
        // Scrobbles send automatically while listening AND when the app goes
        // to the background — anything still cached goes out right away.
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                Task { await MusicBackend.shared.scrobbleService.flushCache() }
            }
        }
        .popup(
            isBarPresented: Binding(
                get: { player.currentTrack != nil },
                set: { if !$0 && player.currentTrack == nil { isPopupOpen = false } }
            ),
            isPopupOpen: $isPopupOpen
        ) {
            if let track = player.currentTrack {
                BackendPlayerView(track: track)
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
        .popupCloseButtonStyle(.none) // no red X in Now Playing
        // framework haptics: fires once at the start of open (soft) — left/right
        // item paging keeps its own haptic via allowHapticFeedbackGenerationOnItemPaging
        .popupHapticFeedbackEnabled(true)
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
            subtitle: track.artistName,
            image: Image(systemName: "music.note"),
            progress: player.duration > 0 ? Float(player.currentTime / player.duration) : 0
        ) {
            ToolbarItemGroup(placement: .popupBar) {
                // skip-backward removed by design — forward + play only
                Button { player.skipToNext() } label: {
                    Image(systemName: "forward.fill")
                        .foregroundStyle(.white)
                }
                Button { player.togglePlayPause() } label: {
                    Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

// MARK: - Minimal full-screen player over the backend player
//
// Functional stand-in (replaces the old sample-album Now Playing view): real
// artwork/title/artist from the playing MediaItem, a seek bar, and transport
// controls bound to PlaybackCoordinator. The traced design can be dropped in
// here later without touching the backend.
private struct BackendPlayerView: View {
    let track: MediaItem
    @ObservedObject private var player = MusicBackend.shared.player

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            ArtworkView(url: track.artworkURL, size: 320)
                .shadow(color: .black.opacity(0.6), radius: 18, y: 6)
            Text(track.title)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .padding(.top, 30)
            Text(track.artistName.isEmpty ? "—" : track.artistName)
                .font(.title3)
                .foregroundStyle(.secondary)
                .padding(.top, 6)
            Spacer()
            progressControls
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
        .padding(.horizontal, 24)
    }

    private var progressControls: some View {
        VStack(spacing: 10) {
            Slider(
                value: Binding(
                    get: { player.duration > 0 ? player.currentTime : 0 },
                    set: { player.seek(to: $0) }
                ),
                in: 0...max(player.duration, 0.01)
            )
            .tint(Palette.pillIcon)

            HStack {
                Text(clock(player.currentTime))
                Spacer()
                Text(clock(player.duration))
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)

            HStack(spacing: 44) {
                Button { player.toggleRepeat() } label: {
                    Image(systemName: player.repeatMode == .one ? "repeat.1" : "repeat")
                        .foregroundStyle(player.repeatMode != .off ? Palette.pillIcon : .secondary)
                }
                .frame(width: 44, height: 44)

                Button { player.skipToPrevious() } label: {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(.white)
                }
                .frame(width: 60, height: 60)

                Button { player.togglePlayPause() } label: {
                    Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(.white)
                }

                Button { player.skipToNext() } label: {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(.white)
                }
                .frame(width: 60, height: 60)

                Button { player.toggleShuffle() } label: {
                    Image(systemName: "shuffle")
                        .foregroundStyle(player.isShuffled ? Palette.pillIcon : .secondary)
                }
                .frame(width: 44, height: 44)
            }
            .padding(.top, 10)
        }
    }

    private func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
