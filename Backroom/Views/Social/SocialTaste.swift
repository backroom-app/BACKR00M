#if DEBUG
import SwiftUI

struct SocialGames: View {
    let profile: SocialProfile
    @ObservedObject private var account = CreateService.shared
    @State private var rows: [SocialFriends.Friendship] = []
    @Environment(\.socialPush) private var push

    private var friends: Bool {
        guard let live = profile.liveID else { return profile.isFriend }
        guard let me = account.socialUserID else { return false }
        return SocialFriends.state(of: live, me: me, in: rows) == .friends
    }

    var body: some View {
        Group {
            if friends {
                LibrarySectionHeader(title: "Games")
                Button("Compare Taste") { push(.taste(profile.person, id: profile.liveID)) }
                    .buttonStyle(.universal)
                    .padding(.horizontal, TileGrid.inset)
            }
        }
        .task(id: account.socialUserID) {
            guard profile.liveID != nil, let fresh = try? await account.friendships() else { return }
            rows = fresh
        }
    }
}

struct SocialTastePage: View {
    let person: SocialPerson
    let id: String?
    @State private var match: TasteMatch?
    @State private var failed: String?

    var body: some View {
        ScrollView {
            VStack(spacing: Design.Space.xl) {
                ring
                    .padding(.top, Design.Space.xl)
                if let match {
                    Text(match.words(friend: person.firstName))
                        .font(.headline)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, TileGrid.inset)
                } else if let failed {
                    Text(failed).foregroundStyle(Palette.secondaryText)
                }
                if let match, !match.artists.isEmpty {
                    section("Artists You Share") {
                        ForEach(match.artists, id: \.name) { artist in
                            TileLabel(text: artist.name, font: .body, color: .white)
                                .padding(.horizontal, TileGrid.inset)
                                .padding(.vertical, Design.Space.s)
                        }
                    }
                }
                if let match, !match.songs.isEmpty {
                    section("Songs You Share") {
                        ForEach(match.songs, id: \.title) { song in
                            SocialTasteSongRow(song: SocialSong(SocialFriends.Song(title: song.title, artist: song.artist)))
                        }
                    }
                }
            }
            .padding(.bottom, Design.Space.xxxl)
        }
        .socialPageTitle("Compare Taste", subtitle: "You and \(person.firstName) · last 90 days")
        .task(id: id) { await load() }
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(Palette.secondaryText.opacity(0.25), lineWidth: Design.Social.tasteRingLine)
            Circle()
                .trim(from: 0, to: match?.ring ?? 0)
                .stroke(.white, style: StrokeStyle(lineWidth: Design.Social.tasteRingLine, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.smooth, value: match?.ring ?? 0)
            Text(match?.percent ?? "–")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(.white)
        }
        .frame(width: Design.Social.tasteRing, height: Design.Social.tasteRing)
    }

    private func section<Rows: View>(_ title: String, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            LibrarySectionHeader(title: title)
            rows()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func load() async {
        guard let id, SocialFriends.checkedID(id) != nil else {
            match = SocialSample.taste
            return
        }
        do {
            match = try await CreateService.shared.compareTaste(id)
        } catch {
            failed = ErrorNotice.text(error)
        }
    }
}

private struct SocialTasteSongRow: View {
    let song: SocialSong

    var body: some View {
        Button { SocialPlay.play(song) } label: {
            HStack(spacing: Design.Space.l) {
                SocialCover(song: song, side: Design.Social.chartArt)
                VStack(alignment: .leading, spacing: Design.Space.xxs) {
                    TileLabel(text: song.title, font: .body, color: .white)
                    TileLabel(text: song.artist, font: .subheadline, color: Palette.secondaryText)
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.vertical, Design.Space.s)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .songMenu { await SocialPlay.item(for: song) }
    }
}

extension SocialSample {
    static let taste = TasteMatch(status: .ok, score: 72,
                                  artists: [.init(name: "SZA"), .init(name: "Sabrina Carpenter"), .init(name: "Frank Ocean")],
                                  songs: [.init(title: "Saturn", artist: "SZA"), .init(title: "Espresso", artist: "Sabrina Carpenter")])
}
#endif
