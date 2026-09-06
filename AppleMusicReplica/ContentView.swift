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

    // LNPopupUI state: bar visibility and popup open/close are driven by
    // bindings, so the framework owns all presentation + transition
    // animations (the framework's open/close, not a hand-rolled fade).
    @State private var isPopupBarPresented = true
    @State private var isPopupOpen = false

    @StateObject private var playback = PlaybackState()
    private let album = Album.sample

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
        .popup(
            isBarPresented: $isPopupBarPresented,
            isPopupOpen: $isPopupOpen
        ) {
            NowPlayingPopupContent(
                song: album.songs[playback.currentSongIndex],
                album: album,
                playback: playback,
                currentSongIndex: $playback.currentSongIndex,
                isPopupOpen: isPopupOpen
            )
        }
        // Environment for the popup machinery is read from context.environment
        // of the wrapper INSIDE .popup() — SwiftUI environment only flows
        // downward, so these must be applied AFTER .popup(), never before.
        .popupCloseButtonStyle(.none) // no red X in Now Playing
        // framework haptics: fires once at the start of open (soft) — left/right
        // item paging keeps its own haptic via allowHapticFeedbackGenerationOnItemPaging
        .popupHapticFeedbackEnabled(true)
    }
}

// Extracted from ContentView: the popup item builder (map + PopupItem +
// ToolbarItemGroup) is far too complex for the Swift type-checker to handle
// inline inside the TabView expression.
private struct NowPlayingPopupContent: View {
    let song: Song
    let album: Album
    @ObservedObject var playback: PlaybackState
    @Binding var currentSongIndex: Int
    let isPopupOpen: Bool

    var body: some View {
        NowPlayingView(song: song, artists: album.artists, playback: playback, isOpen: isPopupOpen)
            .popupItems(selection: $currentSongIndex) {
                album.songs.indices.map { index in
                    popupItem(for: album.songs[index], at: index)
                }
            }
    }

    private func popupItem(for song: Song, at index: Int) -> PopupItem<Int> {
        PopupItem(
            id: index,
            title: song.title,
            subtitle: album.artists,
            image: Image("CoverArt"),
            progress: 0.2
        ) {
            ToolbarItemGroup(placement: .popupBar) {
                // skip-backward removed by design — forward + play only
                Button {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                        currentSongIndex = (index + 1) % album.songs.count
                    }
                } label: {
                    Image(systemName: "forward.fill")
                        .foregroundStyle(.white)
                }
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        playback.isPlaying.toggle()
                    }
                } label: {
                    // forward before play in the bar (design), white glyphs
                    Image(systemName: playback.isPlaying ? "pause.fill" : "play.fill")
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
