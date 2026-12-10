import SwiftUI

// MARK: - Favorites (favorited SONGS — the star is per-track, like the reference app)

/// The Favorites screen IS the full album-detail view, built from the
/// favorited songs: album-style header (Favorites/Mixed, first cover), play +
/// shuffle pills, tap-to-play rows, per-track Add to Playlist…, and
/// swipe-to-Remove (deletes the favorite, same as unstarring). Empty state
/// keeps the old illustration.
struct FavoritesView: View {
    private let state = LibraryState.shared
    @State private var pendingAdd: PendingPlaylistAdd?

    /// The favorites list rendered as an ordered playlist-style album: rows
    /// numbered 1…n, flat (no disc headers), swipe-to-remove.
    private func favoritesAlbum(_ items: [MediaItem]) -> Album {
        let songs = items.enumerated().map { index, track in
            Song(number: index + 1,
                 title: track.title,
                 durationSeconds: SongLength.whole(track.duration),
                 backendIndex: index,
                 sourceID: track.id,
                 discNumber: nil)
        }
        let totalMinutes = Int(items.map(\.duration).compactMap(SongLength.usable).reduce(0, +) / 60)
        let label = songs.count == 1 ? "song" : "songs"
        return Album(title: "Favorites",
                     artists: "Mixed",
                     metadata: "\(songs.count) \(label), \(totalMinutes) minutes",
                     songs: songs,
                     artworkURL: items.first?.artworkURL)
    }

    var body: some View {
        let items = state.favoriteSongs
        Group {
            if items.isEmpty {
                emptyList
            } else {
                let album = favoritesAlbum(items)
                PlayingMark { activeSourceID, activeIsPlaying in
                    AlbumDetailView(
                        album: album,
                        onPlay: { start(items, shuffled: false) },
                        onShuffle: { start(items, shuffled: true) },
                        onSelectSong: { index in playAt(items, index) },
                        onAddSongToPlaylist: { song in
                            guard let track = items.first(where: { $0.id == song.sourceID }) else { return }
                            pendingAdd = PendingPlaylistAdd(items: [track])
                        },
                        onDeleteSong: { song in
                            // Swipe-to-remove = unfavorite the song.
                            if let id = song.sourceID, let item = items.first(where: { $0.id == id }) { state.apply(.favorite(item, false)) }
                        },
                        activeSourceID: activeSourceID,
                        activeIsPlaying: activeIsPlaying
                    )
                }
                .sheet(item: $pendingAdd) { add in
                    AddToPlaylistSheet(items: add.items)
                }
            }
        }
    }

    private var emptyList: some View {
        VStack(spacing: Design.Space.ml) {
            Image(icon: "star")
                .font(.system(size: Design.Library.favoritesEmptyIcon))
                .foregroundStyle(.white.opacity(0.4))
            Text("No favorites yet")
                .font(.system(size: Design.TextSize.subheadline, weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
            Text("Star a song from its album or the Now Playing screen and it lands here.")
                .font(.system(size: Design.TextSize.footnote))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, Design.Library.favoritesEmptyInset)
    }

    private func start(_ items: [MediaItem], shuffled: Bool) {
        StartPlayback.album(items, shuffled: shuffled)
    }

    private func playAt(_ items: [MediaItem], _ index: Int) {
        guard items.indices.contains(index) else { return }
        Task { try? await MusicBackend.shared.player.play(items[index], queue: items) }
    }
}
