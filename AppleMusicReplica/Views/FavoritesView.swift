import SwiftUI

// MARK: - Favorites (favorited SONGS — the star is per-track, like Apple Music)

/// The Favorites screen IS the full album-detail view, built from the
/// favorited songs: album-style header (Favorites/Mixed, first cover), play +
/// shuffle pills, tap-to-play rows, per-track Add to Playlist…, and
/// swipe-to-Remove (deletes the favorite, same as unstarring). Empty state
/// keeps the old illustration.
struct FavoritesView: View {
    @ObservedObject private var favorites = FavoritesStore.shared
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var pendingAdd: PendingPlaylistAdd?

    private var items: [MediaItem] {
        let libraryByID = Dictionary(index.songs.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var listed = Set<String>()
        var result: [MediaItem] = []
        for stored in favorites.storedItems where favorites.isFavorite(songID: stored.id) {
            listed.insert(stored.id)
            result.append(libraryByID[stored.id] ?? stored)
        }
        for song in index.songs where favorites.isFavorite(songID: song.id) && !listed.contains(song.id) {
            result.append(song)
        }
        return result
    }

    /// The favorites list rendered as an ordered playlist-style album: rows
    /// numbered 1…n, flat (no disc headers), swipe-to-remove.
    private var favoritesAlbum: Album {
        let songs = items.enumerated().map { index, track in
            Song(number: index + 1,
                 title: track.title,
                 durationSeconds: Int((track.duration ?? 0).rounded()),
                 backendIndex: index,
                 sourceID: track.id,
                 discNumber: nil)
        }
        let totalMinutes = Int(items.compactMap(\.duration).reduce(0, +) / 60)
        let label = songs.count == 1 ? "song" : "songs"
        return Album(title: "Favorites",
                     artists: "Mixed",
                     metadata: "\(songs.count) \(label), \(totalMinutes) minutes",
                     songs: songs,
                     artworkURL: items.first?.artworkURL)
    }

    var body: some View {
        Group {
            if items.isEmpty {
                emptyList
            } else {
                AlbumDetailView(
                    album: favoritesAlbum,
                    onPlay: { start(shuffled: false) },
                    onShuffle: { start(shuffled: true) },
                    onSelectSong: { index in playAt(index) },
                    onAddSongToPlaylist: { song in
                        guard let track = items.first(where: { $0.id == song.sourceID }) else { return }
                        pendingAdd = PendingPlaylistAdd(items: [track])
                    },
                    onDeleteSong: { song in
                        // Swipe-to-remove = unfavorite the song.
                        if let id = song.sourceID, let item = favorites.item(forSourceID: id) { favorites.toggle(item) }
                    },
                    activeSourceID: player.currentTrack?.id,
                    activeIsPlaying: player.isPlaying
                )
                .sheet(item: $pendingAdd) { add in
                    AddToPlaylistSheet(items: add.items)
                }
            }
        }
    }

    private var emptyList: some View {
        VStack(spacing: 10) {
            Image(systemName: "star")
                .font(.system(size: 34))
                .foregroundStyle(.white.opacity(0.4))
            Text("No favorites yet")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
            Text("Star a song from its album or the Now Playing screen and it lands here.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 40)
    }

    private func start(shuffled: Bool) {
        guard !items.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<items.count) : 0
        Task { try? await player.play(items[first], queue: items) }
    }

    private func playAt(_ index: Int) {
        guard items.indices.contains(index) else { return }
        Task { try? await player.play(items[index], queue: items) }
    }
}
