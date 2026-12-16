import SwiftUI

extension OnlineArtistView {
    // MARK: Latest Release

    /// The page's Latest Release shelf, if present: art + title + tap.
    @ViewBuilder
    var latestReleaseBlock: some View {
        if let card = pageCards("Latest Release").first {
            let row = HStack(spacing: Design.Space.l) {
                ArtworkView(url: card.artworkURL, size: 56)
                VStack(alignment: .leading, spacing: Design.Space.xxs) {
                    Text("Latest Release")
                        .font(.system(size: Design.TextSize.caption))
                        .foregroundStyle(.secondary)
                    Text(card.title)
                        .font(.system(size: Design.TextSize.subheadline, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                Spacer(minLength: 8)
            }
            .padding(.horizontal, Design.Page.side)
            .padding(.top, Design.Artist.latestReleaseTop)
            .contentShape(Rectangle())
            // Closure links, NOT `NavigationLink(value:)`. A value link needs a
            // `navigationDestination(for: OnlineAlbum.self)` registered
            // upstream — and registering that on this screen (which is itself
            // pushed) makes iOS 18+ push this screen again a beat after the
            // album, so the stack read [artist, album, artist]. The playlist
            // cards on this page are closure links and have always navigated
            // correctly; the album cards now do the same.
            if let a = album(for: card) {
                PageLink { OnlineAlbumVersionsPage(album: a) } label: { row }.buttonStyle(.plain)
                    .albumHoldMenu(a)
            } else if let url = card.url, AddressCheck.isAppleMusicPage(url) {
                Link(destination: url) { row }.buttonStyle(.plain)
            }
        }
    }

    // MARK: Top Songs

    /// 4 rows per page, swipe left for the next 4 — matches the app. Art 48
    /// on a 56 pitch, title with inline E, fixed 12pt album subtitle, dots.
    var topSongsSection: some View {
        Group {
            if !songs.isEmpty {
                sectionHeaderLink("Top Songs") {
                    TopSongsSeeAllView(artistName: artist.name, songs: songs, albumIndex: albumIndex)
                }
                let top = Array(songs.prefix(10))
                let shown = Dictionary(LibraryState.shared.shown(top).map { ($0.id, $0) },
                                       uniquingKeysWith: { first, _ in first })
                SongPages(items: top) { song in
                    Button { play(song) } label: {
                        topSongRow(song, shown: shown[song.id] ?? LibraryState.shared.shown(song))
                    }
                    .buttonStyle(.plain)
                    .songMenu(song)
                }
            }
        }
    }

    private func topSongRow(_ song: MediaItem, shown: SongShown) -> some View {
        HStack(spacing: Design.Space.l) {
            ArtworkView(url: song.artworkURL, size: 48)
                .songLoading(song.id)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                HStack(spacing: Design.Artist.songBadgeGap) {
                    Text(song.title).foregroundStyle(.white).lineLimit(1)
                    if shown.rating != .plain { ExplicitBadge.list(shown: shown) }
                }
                Text(song.displayAlbum)
                    .font(.system(size: Design.TextSize.caption))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            NativeDotsMenu(
                hasAlbum: albumForSong(song) != nil,
                onPlay: { play(song) },
                onGoToAlbum: { if let album = albumForSong(song) { openAlbum = album } },
                onAddToPlaylist: { AddToPlaylist.present([song]) }
            )
            .frame(width: Design.Control.small, height: Design.Control.tap)
        }
        .padding(.vertical, Design.List.rowVertical)
        .contentShape(Rectangle())
    }

    /// 12×12 rounded badge, fill #8E8E8E with knocked-out E.

    /// The album in the loaded releases this song belongs to, if any.
    private func albumForSong(_ song: MediaItem) -> OnlineAlbum? {
        albumIndex.album(of: song)
    }
}
