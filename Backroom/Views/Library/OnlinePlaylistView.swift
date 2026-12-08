import SwiftUI

/// A playlist, opened from a Search row or from an artist page's playlist card.
///
/// The same page an album gets: `AlbumDetailView` through
/// `AlbumPresentation.makePlaylistAlbum`, with the playlist's **curator** where
/// an album's artist goes — which is exactly the reference app's own playlist screen (art
/// header, track list, play, shuffle). Two things are deliberately *not* album
/// semantics, and `makePlaylistAlbum` is where they are enforced: rows are
/// numbered by their position, and the order stays the store page's own. A playlist is a
/// sequence — sorting it by disc/track number would reorder it into whatever
/// pressings the lookup happens to report, which is not the list anyone made.
///
/// Rows come from `AppleStoreLookup`, the same path a ranked search row takes,
/// so playback is the ordinary full-length resolve: nothing here is
/// playlist-specific.
struct OnlinePlaylistView: View {
    let playlist: OnlinePlaylist

    @State private var tracks: [MediaItem] = []
    @State private var page: ApplePlaylist?
    @State private var isLoading = true
    @State private var failure: String?
    @State private var pendingAdd: PendingPlaylistAdd?

    var body: some View {
        Group {
            if isLoading {
                // No spinner: the page fills in when the payload lands.
                Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let failure {
                ContentUnavailableView("Playlist unavailable",
                                       systemImage: "exclamationmark.triangle",
                                       description: Text(failure))
            } else {
                let display = AlbumPresentation.makePlaylistAlbum(
                    name: page?.title ?? playlist.title,
                    // The curator line. The row's own subtitle already
                    // carries it for search rows ("Playlist · Apple Music
                    // Hits"), but the page's `subtitleLinks` is the same
                    // string without the catalog's kind prefix.
                    curator: page?.curator ?? playlist.curator ?? "Apple Music",
                    artworkURL: page?.artworkURL ?? playlist.artworkURL
                        ?? tracks.first?.artworkURL,
                    tracks: tracks
                )
                PlayingMark { activeSourceID, activeIsPlaying in
                    AlbumDetailView(
                        album: display,
                        onPlay: { start(shuffled: false) },
                        onShuffle: { start(shuffled: true) },
                        onSelectSong: { index in play(at: index) },
                        menuActions: [
                            AlbumMenuAction(title: "Add to Library",
                                            systemImage: "plus.square") {
                                DatabaseStore.addToLibrary(tracks)
                            },
                            AlbumMenuAction(title: "Download Offline",
                                            systemImage: DownloadMenuSymbol.name) {
                                let items = tracks
                                let title = page?.title ?? playlist.title
                                Task {
                                    await OfflineDownloadManager.shared.downloadBatch(items, label: title)
                                }
                            },
                            AlbumMenuAction(title: "Share",
                                            systemImage: "square.and.arrow.up") {
                                ShareKit.present([sharePayload])
                            },
                            AlbumMenuAction(title: "Add to Playlist…",
                                            systemImage: "text.badge.plus") {
                                pendingAdd = PendingPlaylistAdd(items: tracks)
                            }
                        ],
                        onAddSongToPlaylist: { song in
                            guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                            pendingAdd = PendingPlaylistAdd(items: [track])
                        },
                        onDownloadSong: { song in
                            guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                            Task { await OfflineDownloadManager.shared.download(track) }
                        },
                        activeSourceID: activeSourceID,
                        activeIsPlaying: activeIsPlaying
                    )
                }
            }
        }
        // No title in the toolbar: the album name is already the header, and
        // a second copy in the bar is not what the reference app shows. The
        // inline mode stays, so the back chevron keeps its bar.
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .task { await load() }
        .onChange(of: tracks) { LibraryState.shared.apply(.remember(tracks)) }
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
    }

    private func load() async {
        guard tracks.isEmpty else { return }
        isLoading = true
        failure = nil
        let fetched = await ApplePlaylistStore.shared.playlist(id: playlist.id, url: playlist.url)
        page = fetched
        // No page means the scrape failed (offline, markup moved) — say so
        // rather than showing an empty album screen under the row's own title.
        guard let fetched else {
            failure = "Couldn't load this playlist."
            isLoading = false
            return
        }
        // The store page's order, exactly as scraped: `rows(for:)` keeps the ids in the
        // order given, and the ids are the track list.
        tracks = await ApplePlaylistStore.shared.tracks(for: fetched)
        if tracks.isEmpty {
            failure = "This playlist has no playable tracks."
        }
        isLoading = false
    }

    private func start(shuffled: Bool) {
        StartPlayback.album(tracks, shuffled: shuffled)
    }

    private func play(at index: Int) {
        guard tracks.indices.contains(index) else { return }
        Task { try? await MusicBackend.shared.player.play(tracks[index], queue: tracks) }
    }

    /// The playlist's own store-page URL when we have it, else the store-page URL for its
    /// store id — both beat a text card for a vendor list we did not make.
    /// `any Sendable` for the same reason `OnlineAlbumView` uses it: the share
    /// sheet is handed either shape.
    private var sharePayload: any Sendable {
        if let url = page?.url ?? playlist.url { return url }
        if let url = ApplePlaylistStore.pageURL(id: playlist.id) { return url }
        return ShareText.card(page?.title ?? playlist.title, page?.curator ?? playlist.curator ?? "Apple Music")
    }
}
