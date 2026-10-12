import SwiftUI

/// An online album, opened from a Search result.
///
/// The traced `AlbumDetailView` is reused exactly as the local library uses it:
/// the fetched tracks go through the same `AlbumPresentation.makeAlbum`, so the
/// layout, numbering and metadata line are identical to a local album's. Only
/// the source of the tracks differs — these are catalog rows, so playback goes
/// through the full-length resolver the same way a search hit does.
struct OnlineAlbumView: View {
    let album: OnlineAlbum

    @ObservedObject private var player = MusicBackend.shared.player
    @State private var tracks: [MediaItem] = []
    @State private var isLoading = true
    @State private var failure: String?
    @State private var pendingAdd: PendingPlaylistAdd?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let failure {
                ContentUnavailableView("Album unavailable",
                                       systemImage: "exclamationmark.triangle",
                                       description: Text(failure))
            } else {
                AlbumDetailView(
                    album: AlbumPresentation.makeAlbum(
                        title: album.title,
                        // Prefer the album row's own artist: the fetched tracks
                        // may credit a per-track featured artist, and the album
                        // header should name the album's artist.
                        artists: album.artistName,
                        artworkURL: album.artworkURL ?? tracks.first?.artworkURL,
                        tracks: tracks
                    ),
                    onPlay: { start(shuffled: false) },
                    onShuffle: { start(shuffled: true) },
                    onSelectSong: { index in play(at: index) },
                    menuActions: [
                        // MENU OVERHAUL: an album opened from search that
                        // isn't in the library gets Add to Library (the whole
                        // track list persists as catalog rows) and Share —
                        // then the playlist action.
                        AlbumMenuAction(title: "Add to Library",
                                        systemImage: "plus.square") {
                            DatabaseStore.addToLibrary(tracks)
                        },
                        AlbumMenuAction(title: "Share",
                                        systemImage: "square.and.arrow.up") {
                            // Instance member, not Self.: sharePayload is a
                            // computed instance property (vendor URL or text
                            // card); Self. names the type and is a hard error.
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
                    }
                )
            }
        }
        // No title in the toolbar: the album name is already the header, and
        // a second copy in the bar is not what Apple Music shows. The
        // inline mode stays, so the back chevron keeps its bar.
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
    }

    private func load() async {
        guard tracks.isEmpty else { return }
        isLoading = true
        failure = nil
        do {
            let fetched = try await SearchService.shared.tracks(for: album)
            // ONE canonical order everywhere (disc → track# → title,
            // unnumbered last): this array feeds both makeAlbum's display AND
            // play(at:)'s index, so the two can never disagree. The old
            // inline sort differed on unnumbered rows (it put them FIRST),
            // which would have desynced row taps from the displayed order.
            tracks = AlbumPresentation.canonicalOrder(fetched)
            if tracks.isEmpty { failure = "This album has no playable tracks." }
        } catch {
            failure = error.localizedDescription
        }
        isLoading = false
    }

    private func start(shuffled: Bool) {
        guard !tracks.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<tracks.count) : 0
        Task { try? await player.play(tracks[first], queue: tracks) }
    }

    private func play(at index: Int) {
        guard tracks.indices.contains(index) else { return }
        Task { try? await player.play(tracks[index], queue: tracks) }
    }

    /// Share payload: the vendor's own album URL when the provider maps to
    /// one, else a "Title — Artist" text card. `any Sendable` (not `Any`) so
    /// handing it to ShareKit's activity sheet survives Swift 6's data-race
    /// check — both shapes are URL/String underneath.
    private var sharePayload: any Sendable {
        switch album.provider {
        case .itunes:
            if let url = URL(string: "https://music.apple.com/us/album/\(album.albumID)") {
                return url
            }
        case .deezer:
            if let url = URL(string: "https://www.deezer.com/album/\(album.albumID)") {
                return url
            }
        default:
            break
        }
        return "\(album.title) — \(album.artistName)"
    }
}
