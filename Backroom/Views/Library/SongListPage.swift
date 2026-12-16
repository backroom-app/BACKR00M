import SwiftUI

struct SongListPage: View {
    let name: String
    let listKey: String
    var curator: String = "By You"
    let items: [MediaItem]
    var menuActions: [AlbumMenuAction] = []
    var marksFavorites = true
    var onMoveSong: ((MediaItem) -> Void)? = nil
    let onRemoveSong: (MediaItem) -> Void
    var onReorder: (([String]) -> Void)? = nil
    var libraryPin: LibraryPin? = nil

    @State private var infoTrack: MediaItem?

    var body: some View {
        let display = AlbumPresentation.makePlaylistAlbum(name: name, curator: curator,
                                                          artworkURL: Covers.listCover(items), tracks: items)
        PlayingMark { activeSourceID, activeIsPlaying in
            AlbumDetailView(
                album: display,
                onPlay: { StartPlayback.album(items, shuffled: false, from: listKey) },
                onShuffle: { StartPlayback.album(items, shuffled: true, from: listKey) },
                onSelectSong: { index in
                    guard items.indices.contains(index) else { return }
                    StartPlayback.song(items[index], in: items, from: listKey)
                },
                menuActions: listActions + menuActions,
                onAddSongToPlaylist: { song in
                    if let track = track(for: song) { AddToPlaylist.present([track]) }
                },
                onMoveSongToPlaylist: onMoveSong.map { move in
                    { song in if let track = track(for: song) { move(track) } }
                },
                onShowSongInfo: { song in infoTrack = track(for: song) },
                onDeleteSong: { song in
                    if let track = track(for: song) { onRemoveSong(track) }
                },
                onReorderSongs: onReorder,
                activeSourceID: activeSourceID,
                activeIsPlaying: activeIsPlaying,
                onDownloadAlbum: {
                    let songs = items
                    let label = name
                    Task { await AlbumDownloads.download(songs, label: label) }
                },
                onCancelAlbumDownload: { AlbumDownloads.cancel(items) },
                onShareAlbum: {
                    ShareKit.present([ShareText.album(display.title, display.artists, trackTitles: display.songs.map(\.title))])
                },
                libraryPin: libraryPin,
                coverItems: items,
                marksFavorites: marksFavorites,
                playingBackdrop: playingBackdrop(activeSourceID)
            )
        }
        .sheet(item: $infoTrack) { track in
            TrackInfoPopoverView(track: track, in: items)
                .fittedSheetHeights()
        }
    }

    private var listActions: [AlbumMenuAction] {
        [AlbumMenuAction(title: "Add to Playlist", icon: "text.badge.plus") { AddToPlaylist.present(items) }]
    }

    private func playingBackdrop(_ playingID: String?) -> URL? {
        guard ListBackdrop.showsPlaying(list: listKey, listIDs: items.map(\.id),
                                        origin: PlayOrigin.shared.current, playingID: playingID) else { return nil }
        return items.first { $0.id == playingID }?.artworkURL
    }

    private func track(for song: Song) -> MediaItem? {
        guard let id = song.sourceID else { return nil }
        return items.first { $0.id == id } ?? LibraryState.shared.song(id)
    }
}
