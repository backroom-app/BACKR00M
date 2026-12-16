import SwiftUI

extension OnlineArtistView {
    // MARK: Music Videos

    /// Page video shelf first (true titles/art, `?/music-video/` links that
    /// open the store page — video playback is out of scope), iTunes lookup behind.
    /// One of only two chevron'd sections. Settles on the closest card.
    var videosSection: some View {
        Group {
            if !pageCards("Music Videos").isEmpty {
                sectionHeaderLink("Music Videos") {
                    AppleCardsSeeAllView(title: "Music Videos", artist: artist.name,
                                         cards: pageCards("Music Videos"))
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        ForEach(pageCards("Music Videos"), id: \.self) { card in
                            pageVideoCell(card)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            } else if !videos.isEmpty {
                sectionHeaderLink("Music Videos") {
                    AppleCardsSeeAllView(title: "Music Videos", artist: artist.name,
                                         cards: videos.map {
                                             ApplePageCard(title: $0.title,
                                                           subtitle: $0.year.map(String.init),
                                                           artworkURL: $0.artworkURL,
                                                           url: $0.url,
                                                           storeID: $0.videoID)
                                         })
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        ForEach(videos) { video in
                            videoCard(video)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    @ViewBuilder
    private func pageVideoCell(_ card: ApplePageCard) -> some View {
        let art = VStack(alignment: .leading, spacing: Design.Space.xs) {
            ArtworkView(url: card.artworkURL, size: Design.Artist.cardWidth, fit: .cell)
                .picture(width: Design.Artist.cardWidth, height: Design.Artist.videoArtHeight)
            Text(card.title)
                .font(.system(size: Design.TextSize.caption))
                .foregroundStyle(.white)
                .lineLimit(1)
                .frame(width: Design.Artist.cardWidth, alignment: .leading)
            if let sub = card.subtitle {
                Text(sub)
                    .font(.system(size: Design.TextSize.caption2))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(width: Design.Artist.cardWidth, alignment: .leading)
            }
        }
        .contentShape(Rectangle())
        // Playable now: the iTunes lookup hands out the whole video (see
        // `MusicVideoPlayer`), so the thumb plays it in the app's own player
        // instead of leaving for the store page. A card without an id still can't
        // be resolved, so it keeps the link.
        if let id = card.storeID {
            Button { Task { await MusicVideoPlayer.play(id: id) } } label: { art }
                .buttonStyle(.plain)
                .videoHoldMenu(id: id, title: card.title, artist: artist.name)
        } else {
            art
                .videoHoldMenu(id: nil, title: card.title, artist: artist.name)
        }
    }

    @ViewBuilder
    private func videoCard(_ video: OnlineVideo) -> some View {
        let card = VStack(alignment: .leading, spacing: Design.Space.xs) {
            ArtworkView(url: video.artworkURL, size: Design.Artist.cardWidth, fit: .cell)
                .picture(width: Design.Artist.cardWidth, height: Design.Artist.videoArtHeight)
            Text(video.title)
                .font(.system(size: Design.TextSize.caption))
                .foregroundStyle(.white)
                .lineLimit(1)
                .frame(width: Design.Artist.cardWidth, alignment: .leading)
            if let year = video.year {
                Text(String(year))
                    .font(.system(size: Design.TextSize.caption2))
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
        // Same as the page's own video cards: resolve and play in-app.
        Button { Task { await MusicVideoPlayer.play(id: video.videoID) } } label: { card }
            .buttonStyle(.plain)
            .videoHoldMenu(id: video.videoID, title: video.title, artist: artist.name)
    }
}
