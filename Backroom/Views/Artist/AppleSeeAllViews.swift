import SwiftUI

/// The chevron'd shelves' destinations.
///
/// Top Songs, Music Videos and Similar Artists each draw a chevron in the
/// artist trace, and a chevron promises a screen — until now those three were a
/// dead `Button {}` on the artist page. Each see-all is the rail's own content
/// unrolled, with the same cells and the same destinations, so a rail and its
/// see-all can never disagree about what a card does.
///
/// Every row here is the same row the rail draws, so the list is playable with
/// no album context: a tap plays the track the rail would have played, with the
/// same songs as its queue.

/// Top Songs, unrolled: the artist's ranked list, every row playable, with the
/// same long-press menu the rail's rows carry.
struct TopSongsSeeAllView: View {
    let artistName: String
    let songs: [MediaItem]
    let albumIndex: ArtistAlbumIndex

    @State private var openAlbum: OnlineAlbum?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(songs, id: \.id) { song in
                    Button { play(song) } label: {
                        row(song)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button { AddToPlaylist.present([song]) } label: {
                            Label("Add to Playlist…", icon: "text.badge.plus")
                        }
                        Button { ShareKit.song(song) } label: {
                            Label("Share…", icon: "square.and.arrow.up")
                        }
                    }
                    .plainMenuTint()
                    Divider().overlay(Color.white.opacity(0.08)).padding(.leading, Design.Artist.topSongsDividerInset)
                }
            }
            .padding(.top, Design.Space.m)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle(artistName)
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .navigationDestination(item: $openAlbum) { OnlineAlbumVersionsPage(album: $0) }
    }

    /// The rail's row, at the full width a list gives it: 48 art on a 56 pitch,
    /// title with inline E, 12 pt album subtitle, duration at the trailing edge
    /// — the rail has no room for the duration, a list has.
    private func row(_ song: MediaItem) -> some View {
        HStack(spacing: Design.Space.l) {
            ArtworkView(url: song.artworkURL, size: 48)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                HStack(spacing: Design.Artist.songBadgeGap) {
                    Text(song.title)
                        .font(.system(size: Design.TextSize.subheadline))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if song.isExplicit { ExplicitBadge.list(song.id) }
                }
                Text(song.displayAlbum)
                    .font(.system(size: Design.TextSize.caption))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            // Dots, not duration: the trace's full Top Songs list carries
            // the same row menu as the rail (see OnlineArtistView).
            NativeDotsMenu(
                hasAlbum: albumForSong(song) != nil,
                onPlay: { play(song) },
                onGoToAlbum: { if let album = albumForSong(song) { openAlbum = album } },
                onAddToPlaylist: { AddToPlaylist.present([song]) }
            )
            .frame(width: Design.Control.small, height: Design.Control.tap)
        }
        .padding(.horizontal, Design.Page.side)
        .padding(.vertical, Design.Space.m)
        .contentShape(Rectangle())
    }

    private func play(_ song: MediaItem) {
        Task { try? await MusicBackend.shared.player.play(song, queue: songs) }
    }

    private func albumForSong(_ song: MediaItem) -> OnlineAlbum? {
        albumIndex.album(of: song)
    }

    /// 12×12 rounded badge, fill #8E8E8E with knocked-out E (same as the rail).
}

/// Music Videos, unrolled: the rail's cards two across, each playing its video.
struct AppleCardsSeeAllView: View {
    let title: String
    let cards: [ApplePageCard]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, alignment: .leading, spacing: Design.Space.xxl) {
                ForEach(cards, id: \.self) { card in
                    destination(card)
                }
            }
            .padding(.horizontal, Design.Page.side)
            .padding(.vertical, Design.Space.l)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.fixed(155), spacing: Design.Space.l, alignment: .top), count: 2)
    }

    @ViewBuilder
    private func destination(_ card: ApplePageCard) -> some View {
        if let id = card.storeID {
            Button {
                Task { await MusicVideoPlayer.play(id: id) }
            } label: {
                cell(card)
            }
            .buttonStyle(.plain)
        } else if let url = card.url, AddressCheck.isAppleMusicPage(url) {
            Link(destination: url) { cell(card) }
                .buttonStyle(.plain)
        } else {
            cell(card)
        }
    }

    private func cell(_ card: ApplePageCard) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.xs) {
            ArtworkView(url: card.artworkURL, size: 155)
                .frame(width: Design.Artist.cardWidth, height: Design.Artist.videoArtHeight)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: Design.Artist.videoCorner))
            titled(card, width: 155)
            if let sub = card.subtitle {
                Text(sub)
                    .font(.system(size: Design.TextSize.caption2))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .frame(width: Design.Artist.cardWidth, alignment: .leading)
            }
        }
        .contentShape(Rectangle())
    }

    private func titled(_ card: ApplePageCard, width: CGFloat) -> some View {
        HStack(spacing: Design.Space.s) {
            Text(card.title)
                .font(.system(size: Design.TextSize.caption))
                .foregroundStyle(.white)
                .lineLimit(2)
            if card.isExplicit { ExplicitBadge.list() }
        }
        .frame(width: width, alignment: .leading)
    }
}
