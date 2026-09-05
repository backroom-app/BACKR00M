import SwiftUI

enum AppTab: Hashable {
    case home
    case radio
    case library
    case search
}

struct ContentView: View {
    @State private var selection: AppTab = .library
    @State private var currentSongIndex = 0
    @State private var showNowPlaying = false

    private let album = Album.sample

    private var currentSong: Song {
        album.songs[currentSongIndex]
    }

    var body: some View {
        ZStack {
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
            .tabViewBottomAccessory {
                MiniPlayerView(
                    song: currentSong,
                    album: album,
                    onSelectSong: { index in
                        currentSongIndex = index
                    },
                    onPresentNowPlaying: {
                        withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
                            showNowPlaying = true
                        }
                    }
                )
            }
            .tabBarMinimizeBehavior(.onScrollDown)

            if showNowPlaying {
                NowPlayingView(
                    song: currentSong,
                    artists: album.artists,
                    onDismiss: {
                        withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
                            showNowPlaying = false
                        }
                    }
                )
                .zIndex(10)
                .transition(.asymmetric(
                    insertion: .scale(
                        scale: 0.04,
                        anchor: UnitPoint(x: 0.5, y: 0.88)
                    ).combined(with: .opacity),
                    removal: .scale(
                        scale: 0.04,
                        anchor: UnitPoint(x: 0.5, y: 0.88)
                    ).combined(with: .opacity)
                ))
            }
        }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
