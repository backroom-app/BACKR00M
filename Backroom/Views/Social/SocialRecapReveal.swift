#if DEBUG
import SwiftUI

enum SocialMedal {
    static let colors: [Color] = [Color(hex: 0xE7B93B), Color(hex: 0xC9CCD1), Color(hex: 0xC27B43)]
    static let stage = Color(hex: 0x120F16)
}

extension SocialRecap {
    var week: DateInterval {
        let end = WeeklyRecapCard.readyAt(started: weekStarted) ?? weekStarted.addingTimeInterval(7 * 86_400)
        return DateInterval(start: weekStarted, end: max(end, weekStarted))
    }
}

enum SocialRecapPage: Int, CaseIterable {
    case album, tracks, artists
}

struct SocialRecapReveal: View {
    let recap: SocialRecap
    @State private var data: WeeklyRecapData?
    @State private var loaded = false
    @State private var revealed = false
    @State private var page = 0

    var body: some View {
        ZStack {
            AlbumBackdrop(url: revealed ? data?.album.artworkURL : nil)
                .ignoresSafeArea()
            if let data {
                SwipePager(count: SocialRecapPage.allCases.count, page: $page, axis: .vertical, enabled: revealed) { index in
                    switch SocialRecapPage(rawValue: index) ?? .album {
                    case .album:
                        SocialRecapAlbum(album: data.album, landed: revealed)
                            .contentShape(Rectangle())
                            .onTapGesture { reveal() }
                    case .tracks: SocialRecapTracks(tracks: data.tracks)
                    case .artists: SocialRecapPodium(artists: data.artists.map { ($0.name, $0.plays) }, sign: data.sign)
                    }
                }
            } else if loaded {
                ContentUnavailableView("No Recap This Week", icon: "music.note",
                                       description: Text("Songs you play this week make next week's recap."))
            }
        }
        .hidesToolbarBackground()
        .overlay(alignment: .bottom) { footer }
        .preferredColorScheme(.dark)
        .task(id: recap.week) {
            data = await PlayHistory.shared.weeklyRecap(recap.week)
            loaded = true
        }
    }

    private func reveal() {
        guard !revealed else { return }
        Haptics.success()
        withAnimation(.spring(response: 0.7, dampingFraction: 0.55)) { revealed = true }
    }

    @ViewBuilder private var footer: some View {
        if let data {
            VStack(spacing: Design.Space.l) {
                if !revealed {
                    Text("Tap to reveal").font(.footnote).seeThrough(Palette.trackNumber)
                } else {
                    if page < SocialRecapPage.allCases.count - 1 {
                        Image(icon: "chevron.up")
                            .font(.body.weight(.semibold))
                            .seeThrough(Palette.trackNumber)
                            .accessibilityLabel("Swipe up for more")
                    }
                    ShareLink(item: ShareText.card(data.album.title, data.album.artist)) {
                        Label("Share", icon: "square.and.arrow.up").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.universal)
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.bottom, Design.Space.l)
        }
    }
}

struct SocialRecapAlbum: View {
    let album: WeeklyRecapData.Album
    let landed: Bool

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width - TileGrid.inset * 4, 300)
            VStack(spacing: Design.Space.xxxl) {
                Text("Your album of the week")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                cover(side)
                    .scaleEffect(landed ? 1 : 0.8)
                    .shadow(color: .black.opacity(0.6), radius: 30, y: 20)
                VStack(spacing: Design.Space.s) {
                    Text(landed ? album.title : "?")
                        .font(.largeTitle.weight(.heavy))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    if landed {
                        Text("\(album.artist) · \(album.plays) plays · \(HistoryText.duration(album.seconds))")
                            .font(.subheadline)
                            .seeThrough(Palette.trackNumber)
                            .multilineTextAlignment(.center)
                    }
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @ViewBuilder private func cover(_ side: CGFloat) -> some View {
        if landed {
            ArtworkView(url: album.artworkURL, size: side)
                .animatedCover(album: album.ownArt ? nil : album.title, artist: album.artist, side: side)
        } else {
            Rectangle()
                .fill(Palette.controlBackground)
                .overlay {
                    Text("?")
                        .font(.largeTitle.weight(.heavy))
                        .seeThrough(Palette.trackNumber)
                }
                .picture(side)
        }
    }
}

struct SocialRecapTracks: View {
    let tracks: [WeeklyRecapData.Track]

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Social.sectionGap) {
            Text("Your week").font(.headline).seeThrough(Palette.trackNumber)
            Text("Top tracks").font(.largeTitle.weight(.heavy)).foregroundStyle(.white)
            ForEach(Array(tracks.enumerated()), id: \.offset) { index, track in
                HStack(spacing: Design.Social.coverTextGap) {
                    Text("\(index + 1)").font(.title.weight(.heavy)).foregroundStyle(.white).frame(width: Design.Social.rankWidth)
                    ArtworkView(url: track.item.artworkURL, size: Design.Card.recapArt)
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        TileLabel(text: track.item.displayTitle, font: .headline, color: .white)
                        TileLabel(text: "\(track.item.displayArtist) · \(track.plays) plays", font: .subheadline, color: Palette.trackNumber)
                            .blendMode(.plusLighter)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { StartPlayback.song(track.item) }
            }
        }
        .padding(.horizontal, TileGrid.inset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct SocialRecapPodium: View {
    let artists: [(name: String, plays: Int)]
    let sign: WeeklyRecapData.Sign?

    init(artists: [(name: String, plays: Int)], sign: WeeklyRecapData.Sign?) {
        self.artists = artists
        self.sign = sign
    }

    init(recap: SocialRecap) {
        self.init(artists: recap.artists.map { ($0.name, $0.tracks) },
                  sign: WeeklyRecapData.Sign(emoji: recap.sign.emoji, title: recap.sign.title, detail: recap.sign.detail))
    }

    var body: some View {
        VStack(spacing: Design.Social.podiumGap) {
            VStack(spacing: Design.Space.xxs) {
                Text("Your week").font(.headline).seeThrough(Palette.trackNumber)
                Text("Top artists").font(.largeTitle.weight(.heavy)).foregroundStyle(.white)
            }
            HStack(alignment: .top, spacing: Design.Space.s) {
                ForEach([1, 0, 2], id: \.self) { rank in
                    if rank < artists.count { place(rank) }
                }
            }
            if artists.count > 3 {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(artists.enumerated()).dropFirst(3), id: \.offset) { index, artist in
                        Divider()
                        runnerUp(index + 1, artist)
                    }
                    Divider()
                }
                .padding(.horizontal, TileGrid.inset)
            }
            if let sign {
                HStack(spacing: Design.Social.podiumSignGap) {
                    Text(sign.emoji).font(.largeTitle)
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text("You're a \(sign.title)").font(.headline).foregroundStyle(.white)
                        Text(sign.detail).font(.footnote).seeThrough(Palette.trackNumber)
                    }
                    Spacer(minLength: 0)
                }
                .padding(Design.Social.podiumSignInset)
                .contentShape(.rect(cornerRadius: Design.Social.podiumSignCorner, style: .continuous))
                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: Design.Social.podiumSignCorner, style: .continuous))
                .padding(.horizontal, TileGrid.inset)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func runnerUp(_ rank: Int, _ artist: (name: String, plays: Int)) -> some View {
        HStack(spacing: Design.Album.dividerNumberGap) {
            Text("\(rank)")
                .font(.system(size: Design.Album.dividerNumberFontSize))
                .seeThrough(Palette.trackNumber)
                .frame(minWidth: Design.Album.dividerNumberWidth, alignment: .center)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                TileLabel(text: artist.name, font: .body, color: .white)
                Text("\(artist.plays) plays").font(.subheadline).seeThrough(Palette.trackNumber)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, Design.Space.ml)
    }

    private func place(_ rank: Int) -> some View {
        let artist = artists[rank]
        let first = rank == 0
        let side: CGFloat = first ? 136 : 80
        let medal = SocialMedal.colors[rank]
        return VStack(spacing: Design.Space.xs) {
            ArtistPhotoView(name: artist.name, size: side)
                .overlay(alignment: .bottom) {
                    Text("\(rank + 1)")
                        .font(.headline.weight(.black))
                        .foregroundStyle(.white)
                        .frame(width: Design.Social.podiumBadge, height: Design.Social.podiumBadge)
                        .background(Circle().fill(SocialMedal.stage))
                        .overlay(Circle().strokeBorder(medal, lineWidth: Design.Social.podiumBadgeBorder))
                        .alignmentGuide(.bottom) { $0[.bottom] - 14 }
                }
                .padding(.bottom, Design.Social.podiumMedalBottom)
            Text(artist.name)
                .font(first ? .headline : .subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text("\(artist.plays) plays").font(.footnote).seeThrough(Palette.trackNumber)
        }
        .frame(width: first ? 146 : 104)
        .padding(.top, first ? 0 : Design.Social.podiumDrop)
    }
}
#endif
