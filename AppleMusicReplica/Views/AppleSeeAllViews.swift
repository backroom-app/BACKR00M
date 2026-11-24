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

    @State private var pendingAdd: PendingPlaylistAdd?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(songs, id: \.id) { song in
                    Button { play(song) } label: {
                        row(song)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button { pendingAdd = PendingPlaylistAdd(items: [song]) } label: {
                            Label("Add to Playlist…", systemImage: "text.badge.plus")
                        }
                        Button { ShareKit.present([ShareText.card(song.title, song.artistName)]) } label: {
                            Label("Share…", systemImage: "square.and.arrow.up")
                        }
                    }
                    .plainMenuTint()
                    Divider().overlay(Color.white.opacity(0.08)).padding(.leading, 80)
                }
            }
            .padding(.top, 8)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle(artistName)
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
    }

    /// The rail's row, at the full width a list gives it: 48 art on a 56 pitch,
    /// title with inline E, 12 pt album subtitle, duration at the trailing edge
    /// — the rail has no room for the duration, a list has.
    private func row(_ song: MediaItem) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: song.artworkURL, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 7) {
                    Text(song.title)
                        .font(.system(size: 15))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if song.isExplicit { explicitBadge() }
                }
                Text(song.displayAlbum)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            // Dots, not duration: the trace's full Top Songs list carries
            // the same row menu as the rail (see OnlineArtistView).
            NativeDotsMenu(
                hasAlbum: false,
                onPlay: { play(song) },
                onGoToAlbum: {},
                onAddToPlaylist: { pendingAdd = PendingPlaylistAdd(items: [song]) }
            )
            .frame(width: 32, height: 44)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }

    private func play(_ song: MediaItem) {
        Task { try? await MusicBackend.shared.player.play(song, queue: songs) }
    }

    private func time(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    /// 12×12 rounded badge, fill #8E8E8E with knocked-out E (same as the rail).
    private func explicitBadge() -> some View {
        Text("E")
            .font(.system(size: 9.4, weight: .heavy))
            .foregroundStyle(.black)
            .frame(width: 12, height: 12)
            .background(Color(red: 142 / 255, green: 142 / 255, blue: 142 / 255),
                        in: RoundedRectangle(cornerRadius: 2))
    }
}

/// Music Videos and Similar Artists, unrolled. One screen for both because they
/// differ only in cell shape: Apple's pages present the same cards in a rail or
/// a grid depending on how many shelves they drew.
struct AppleCardsSeeAllView: View {
    enum Style {
        /// Circular artist avatars (Similar Artists) — 3 across.
        case circle
        /// 16:9 video thumbnails with a year line (Music Videos) — 2 across.
        case video
        /// Square album/playlist art — 2 across.
        case square
    }

    let title: String
    /// The page artist, credited on album cards opened from here — the same
    /// value the rail's album cards carry.
    let artistName: String
    let cards: [ApplePageCard]
    let style: Style

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, alignment: .leading, spacing: 20) {
                ForEach(cards, id: \.self) { card in
                    destination(card)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
    }

    private var columns: [GridItem] {
        switch style {
        case .circle:
            // Circles are 99 pt like the rail's; the column is flexible because
            // the cell's own frame is what fixes the size.
            return Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: 3)
        case .video, .square:
            // Fixed 155 — the rail's card width, so a see-all card and a rail
            // card are the same size and the same picture.
            return Array(repeating: GridItem(.fixed(155), spacing: 12, alignment: .top), count: 2)
        }
    }

    /// Where a card goes — the same decision the rail makes, in the same order:
    /// playlist → the in-app playlist screen, album → the in-app album screen,
    /// artist → the artist screen, and only what we cannot act on leaves for
    /// Apple Music.
    @ViewBuilder
    private func destination(_ card: ApplePageCard) -> some View {
        if style == .video, let id = card.storeID {
            // A music video plays here, in the app's own player — the art slot
            // draws the frames letterboxed on black. (Apple's lookup returns the
            // whole video; see `MusicVideoPlayer`.)
            Button {
                Task { await MusicVideoPlayer.play(id: id) }
            } label: {
                cell(card)
            }
            .buttonStyle(.plain)
        } else if isPlaylist(card), let id = card.storeID, let url = card.url {
            NavigationLink {
                OnlinePlaylistView(playlist: OnlinePlaylist(id: id,
                                                            title: card.title,
                                                            curator: card.subtitle,
                                                            subtitle: card.subtitle,
                                                            artworkURL: card.artworkURL,
                                                            url: url))
            } label: {
                cell(card)
            }
            .buttonStyle(.plain)
        } else if let album = album(for: card) {
            NavigationLink {
                OnlineAlbumView(album: album)
            } label: {
                cell(card)
            }
            .buttonStyle(.plain)
        } else if card.url?.absoluteString.contains("/artist/") == true {
            NavigationLink {
                OnlineArtistView(artist: OnlineArtist(provider: .itunes,
                                                      artistID: card.storeID ?? card.title,
                                                      name: card.title,
                                                      artworkURL: card.artworkURL,
                                                      subtitle: "Artist"))
            } label: {
                cell(card)
            }
            .buttonStyle(.plain)
        } else if let url = card.url {
            Link(destination: url) { cell(card) }
                .buttonStyle(.plain)
        } else {
            cell(card)
        }
    }

    @ViewBuilder
    private func cell(_ card: ApplePageCard) -> some View {
        switch style {
        case .circle:
            VStack(spacing: 8) {
                ArtworkView(url: card.artworkURL, size: 99)
                    .clipShape(Circle())
                Text(card.title)
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .frame(width: 99)
            }
            .contentShape(Rectangle())
        case .video:
            VStack(alignment: .leading, spacing: 4) {
                ArtworkView(url: card.artworkURL, size: 155)
                    .frame(width: 155, height: 87)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                titled(card, width: 155)
                if let sub = card.subtitle {
                    Text(sub)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .frame(width: 155, alignment: .leading)
                }
            }
            .contentShape(Rectangle())
        case .square:
            VStack(alignment: .leading, spacing: 4) {
                ArtworkView(url: card.artworkURL, size: 155)
                titled(card, width: 155)
                if let sub = card.subtitle {
                    Text(sub)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .frame(width: 155, alignment: .leading)
                }
            }
            .contentShape(Rectangle())
        }
    }

    /// Title + inline E, the rail's own line.
    private func titled(_ card: ApplePageCard, width: CGFloat) -> some View {
        HStack(spacing: 6) {
            Text(card.title)
                .font(.system(size: 12))
                .foregroundStyle(.white)
                .lineLimit(2)
            if card.isExplicit { explicitBadge() }
        }
        .frame(width: width, alignment: .leading)
    }

    private func isPlaylist(_ card: ApplePageCard) -> Bool {
        card.url?.absoluteString.contains("/playlist/") == true
    }

    /// An album card becomes a real album row only when its URL carries a
    /// numeric store id — the same rule the rail applies, so Essential, Albums
    /// and Singles & EPs open in-app here too.
    private func album(for card: ApplePageCard) -> OnlineAlbum? {
        guard card.url?.absoluteString.contains("/album/") == true,
              let id = card.storeID, id.allSatisfy({ $0.isNumber }) else { return nil }
        return OnlineAlbum(provider: .itunes,
                           albumID: id,
                           title: card.title,
                           artistName: artistName,
                           artworkURL: card.artworkURL,
                           trackCount: nil,
                           year: year(from: card.subtitle),
                           isExplicit: card.isExplicit)
    }

    private func year(from subtitle: String?) -> Int? {
        guard let subtitle else { return nil }
        for token in subtitle.split(separator: " ") {
            if token.count == 4, let y = Int(token), (1900..<2100).contains(y) { return y }
        }
        return nil
    }

    private func explicitBadge() -> some View {
        Text("E")
            .font(.system(size: 9.4, weight: .heavy))
            .foregroundStyle(.black)
            .frame(width: 12, height: 12)
            .background(Color(red: 142 / 255, green: 142 / 255, blue: 142 / 255),
                        in: RoundedRectangle(cornerRadius: 2))
    }
}
