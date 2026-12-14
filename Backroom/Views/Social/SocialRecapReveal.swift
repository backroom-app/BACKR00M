#if DEBUG
import SwiftUI

enum SocialMedal {
    static let colors: [Color] = [Color(hex: 0xE7B93B), Color(hex: 0xC9CCD1), Color(hex: 0xC27B43)]
    static let stage = Color(hex: 0x120F16)
}

enum SocialRecapPage: Int, CaseIterable {
    case album, tracks, artists
}

struct SocialRecapReveal: View {
    let recap: SocialRecap
    @State private var revealed = false
    @State private var page = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            background.ignoresSafeArea()
            SwipePager(count: SocialRecapPage.allCases.count, page: $page, axis: .vertical, enabled: revealed) { index in
                switch SocialRecapPage(rawValue: index) ?? .album {
                case .album:
                    SocialRecapAlbum(recap: recap, landed: revealed)
                        .contentShape(Rectangle())
                        .onTapGesture { reveal() }
                case .tracks: SocialRecapTracks(recap: recap)
                case .artists: SocialRecapPodium(recap: recap)
                }
            }
        }
        .overlay(alignment: .topLeading) {
            TopBarButton(systemName: "xmark", label: "Close", look: .clearGlass) { dismiss() }
                .padding(.horizontal, TileGrid.inset)
        }
        .overlay(alignment: .bottom) { footer }
        .preferredColorScheme(.dark)
    }

    private var background: some View {
        ZStack {
            AlbumBackdrop.base
            LinearGradient(colors: recap.song.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .blur(radius: 80)
                .saturation(2.2)
                .colorMultiply(Palette.albumArtworkMultiplier)
            AlbumBackdrop.shade
        }
    }

    private func reveal() {
        guard !revealed else { return }
        Haptics.success()
        withAnimation(.spring(response: 0.7, dampingFraction: 0.55)) { revealed = true }
    }

    @ViewBuilder private var footer: some View {
        VStack(spacing: Design.Space.l) {
            if revealed {
                ShareLink(item: ShareText.card(recap.song.title, recap.song.artist)) {
                    Label("Share", icon: "square.and.arrow.up").frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassPill)
            }
            if !revealed {
                Text("Tap to reveal").font(.footnote).foregroundStyle(.white.opacity(0.7))
            } else if page < SocialRecapPage.allCases.count - 1 {
                Image(icon: "chevron.up")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.7))
                    .accessibilityLabel("Swipe up for more")
            }
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.bottom, Design.Space.l)
    }
}

struct SocialRecapAlbum: View {
    let recap: SocialRecap
    let landed: Bool

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width - TileGrid.inset * 4, 300)
            ZStack {
                VStack(spacing: Design.Space.xxxl) {
                    Text("Your album of the week")
                        .font(.headline)
                        .foregroundStyle(Palette.secondaryText)
                    SocialCover(song: recap.song, side: side)
                        .blur(radius: landed ? 0 : 28)
                        .scaleEffect(landed ? 1 : 0.6)
                        .rotationEffect(.degrees(landed ? -3 : -10))
                        .shadow(color: .black.opacity(0.6), radius: 30, y: 20)
                    VStack(spacing: Design.Space.s) {
                        Text(landed ? recap.song.title : "?")
                            .font(.largeTitle.weight(.heavy))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                        Text(landed ? "\(recap.song.artist) · \(recap.plays) plays · \(recap.time)" : recap.days)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.75))
                    }
                    .opacity(landed ? 1 : 0.6)
                }
                .padding(.horizontal, TileGrid.inset)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

struct SocialRecapTracks: View {
    let recap: SocialRecap

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Social.sectionGap) {
            Text("Your week").font(.headline).foregroundStyle(Palette.secondaryText)
            Text("Top tracks").font(.largeTitle.weight(.heavy)).foregroundStyle(.white)
            ForEach(Array(recap.tracks.enumerated()), id: \.element.song.id) { index, track in
                HStack(spacing: Design.Social.coverTextGap) {
                    Text("\(index + 1)").font(.title.weight(.heavy)).foregroundStyle(.white).frame(width: Design.Social.rankWidth)
                    SocialCover(song: track.song, side: 72)
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text(track.song.title).font(.headline).foregroundStyle(.white).lineLimit(1)
                        Text("\(track.song.artist) · \(track.plays) plays").font(.subheadline).foregroundStyle(.white.opacity(0.75)).lineLimit(1)
                    }
                }
            }
        }
        .padding(.horizontal, TileGrid.inset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct SocialRecapPodium: View {
    let recap: SocialRecap

    var body: some View {
        VStack(spacing: Design.Social.podiumGap) {
            VStack(spacing: Design.Space.xxs) {
                Text("Your week").font(.headline).foregroundStyle(Palette.secondaryText)
                Text("Top artists").font(.largeTitle.weight(.heavy)).foregroundStyle(.white)
            }
            HStack(alignment: .top, spacing: Design.Space.s) {
                ForEach([1, 0, 2], id: \.self) { rank in
                    if rank < recap.artists.count { place(rank) }
                }
            }
            if recap.artists.count > 3 {
                HStack(spacing: Design.Space.xxxl) {
                    ForEach(Array(recap.artists.enumerated()).dropFirst(3), id: \.element.name) { index, artist in
                        HStack(spacing: Design.Space.m) {
                            Text("\(index + 1)").font(.subheadline.weight(.bold)).foregroundStyle(Palette.secondaryText)
                            ArtistPhotoView(name: artist.name, size: 32)
                            Text(artist.name).font(.subheadline).foregroundStyle(.white).lineLimit(1)
                        }
                    }
                }
            }
            HStack(spacing: Design.Social.podiumSignGap) {
                Text(recap.sign.emoji).font(.largeTitle)
                VStack(alignment: .leading, spacing: Design.Space.xxs) {
                    Text("You're a \(recap.sign.title)").font(.headline).foregroundStyle(.white)
                    Text(recap.sign.detail).font(.footnote).foregroundStyle(Palette.secondaryText)
                }
                Spacer(minLength: 0)
            }
            .padding(Design.Social.podiumSignInset)
            .glassEffect(.regular, in: .rect(cornerRadius: Design.Social.podiumSignCorner, style: .continuous))
            .padding(.horizontal, TileGrid.inset)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func place(_ rank: Int) -> some View {
        let artist = recap.artists[rank]
        let first = rank == 0
        let side: CGFloat = first ? 136 : 80
        let medal = SocialMedal.colors[rank]
        return VStack(spacing: Design.Space.xs) {
            ArtistPhotoView(name: artist.name, size: side)
                .padding(Design.Space.xs)
                .background(medal, in: RoundedRectangle(cornerRadius: Picture.ring(around: side, padding: Design.Space.xs, .person), style: .continuous))
                .overlay(alignment: .bottom) {
                    Text("\(rank + 1)")
                        .font(.headline.weight(.black))
                        .foregroundStyle(SocialMedal.stage)
                        .frame(width: Design.Social.podiumBadge, height: Design.Social.podiumBadge)
                        .background(Circle().fill(medal))
                        .alignmentGuide(.bottom) { $0[.bottom] - 14 }
                }
                .padding(.bottom, Design.Social.podiumMedalBottom)
            Text(artist.name)
                .font(first ? .headline : .subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text("\(artist.tracks) tracks").font(.footnote).foregroundStyle(Palette.secondaryText)
        }
        .frame(width: first ? 146 : 104)
        .padding(.top, first ? 0 : Design.Social.podiumDrop)
    }
}
#endif
