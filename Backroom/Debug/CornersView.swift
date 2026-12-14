#if DEBUG
import SwiftUI
import UIKit

struct CornersView: View {
    @State private var art: URL?
    @State private var search = ""
    @State private var tab = "Songs"

    private var item: MediaItem {
        MediaItem(id: "corners.song", title: "Good Luck, Babe!", artistName: "Chappell Roan", albumTitle: "Good Luck, Babe!",
                  albumArtistName: nil, duration: 218, artworkURL: art, source: .createTrack(trackID: "corners.song"))
    }

    private var album: LocalAlbum {
        LocalAlbum(id: "album.corners", title: "Good Luck, Babe!", artistName: "Chappell Roan", artworkURL: art, tracks: [item])
    }

    var body: some View {
        Form {
            Section {
            } footer: {
                Text("A small picture's corner is 22.37% of its side and its box's corner is that plus the padding, never rounder than Apple's 26. Big art keeps the Library album art corner. Padding is 8 at a 44 pt picture and grows with the square root of its size. All corners are continuous, like Apple's.")
            }
            social
            library
            history
            nowPlaying
            settings
            shared
        }
        .listBoxGap()
        .navigationTitle("Corners")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .task { art = await Self.sampleArt() }
    }

    private var social: some View {
        Group {
            Section("Social · chat cards") {
                piece("Replied card") { SocialRepliedCard(song: SocialSample.goodLuck, person: SocialSample.priya) }
                piece("Sent song card") { SocialSentSongCard(item: item) }
                piece("Chat bubble") {
                    SocialMessageRow(message: SocialMessage(fromMe: true, text: "the bridge is SO good", time: "2:14 PM"),
                                     person: SocialSample.priya, reveal: 0, onTap: {}, onPlay: { _ in })
                }
            }
            Section("Social · rings and faces") {
                piece("Friend note ring") { SocialNotesRow(notes: Array(SocialSample.notes.prefix(3)), onTap: { _ in }, onSoon: { _ in }) }
                piece("Mutual friends' faces") { SocialFaces(people: [SocialSample.maya, SocialSample.jordan, SocialSample.priya], side: TopBarSize.glass / 2) }
                piece("Top-bar picture glass") { SocialAvatar(person: SocialSample.me, side: TopBarSize.glass, fit: .topBar).topBarPictureGlass() }
                piece("Song chips") { SocialChips(songs: [SocialSample.saturn, SocialSample.birds]) }
            }
            Section("Social · recap") {
                piece("Recap card") { SocialRecapCard(recap: SocialSample.recap) }
                piece("Top artists podium") { SocialRecapPodium(recap: SocialSample.recap) }
            }
            Section("Social · codes and sharing") {
                if let link = BackroomLink.song("1694344477") {
                    piece("Song code card") { SongCodeCard(link: link, item: item, cover: nil) }
                    piece("Link bar") { SocialLinkBar(link: link, label: BackroomLink.text(link), copy: {}) }
                }
                piece("Share tile") { BackroomShareTile(title: "Copy Link", icon: "link", run: {}) }
                piece("Chat row") { SocialChatRow(chat: SocialSample.chats[0]) }
            }
        }
    }

    private var library: some View {
        Group {
            Section("Library · tiles") {
                HStack(alignment: .top, spacing: TileGrid.columnGap) {
                    LibraryAlbumTile(album: album, side: TileGrid.side(columns: 3), zoom: nil, opensOnTap: false)
                    LibraryArtistTile(name: "Chappell Roan", side: TileGrid.side(columns: 3))
                    ArtworkGridTile(url: art, title: "Grid tile", subtitle: "Stats", side: TileGrid.side(columns: 3))
                }
            }
            Section("Library · song row") {
                LibrarySongRow(song: item, shown: LibraryState.shared.shown(item))
            }
        }
    }

    private var history: some View {
        Section("History · song rows (list box)") {
            HistorySongRow(item: item, fallbackTitle: item.title)
                .pictureBoxRow(.historyRow, .first)
            HistorySongRow(item: item, fallbackTitle: item.title, detail: "Added")
                .pictureBoxRow(.historyRow, .last)
        }
    }

    private var nowPlaying: some View {
        Section("Now Playing · queue row") {
            UpNextRow(item: item, artists: item.artistName)
        }
    }

    private var settings: some View {
        Group {
            Section("Settings · song rows (list box)") {
                SettingsSongRow(artwork: art, title: item.title, subtitle: item.artistName)
                SettingsSongRow(artwork: nil, title: "No cover", subtitle: item.artistName)
            }
            Section {
                Text("The account card is the first box at the top of Settings.")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var shared: some View {
        Group {
            ListActionSection(header: "Buttons") {
                VStack(spacing: Design.Space.l) {
                    Button("Universal") {}.buttonStyle(.universal)
                    Button("Compact") {}.buttonStyle(.universalCompact)
                    Button("Glass pill") {}.buttonStyle(.glassPill)
                    DestructiveButton("Delete") {}
                    ArtistPlayButton {}
                }
            }
            Section("Switchers and fields") {
                GlassSwitcher(options: CornersTab.all, selection: CornersTab(id: tab), title: \.id) { tab = $0.id }
                GlassSearchField(prompt: "Search", text: $search)
            }
            Section("Badges and bars") {
                HStack(spacing: Design.Space.l) {
                    ExplicitBadge.list()
                    ExplicitBadge.song(nil)
                    ExplicitBadge.nowPlaying(letter: "C")
                    StatsShareBar(share: 0.6)
                }
            }
            Section("Pictures alone") {
                HStack(alignment: .bottom, spacing: Design.Space.l) {
                    ForEach(CornersTab.sides, id: \.self) { side in
                        ArtworkView(url: art, size: side)
                    }
                }
            }
            Section("Profile pictures") {
                HStack(alignment: .bottom, spacing: Design.Space.l) {
                    ForEach(CornersTab.sides, id: \.self) { side in
                        SocialAvatar(person: SocialSample.nora, side: side)
                    }
                }
            }
        }
    }

    private func piece<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.m) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
            content()
        }
        .padding(.vertical, Design.Space.xs)
    }

    private static func sampleArt() async -> URL? {
        let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("corners-sample.png")
        if FileManager.default.fileExists(atPath: url.path) { return url }
        let side = CGFloat(CornersTab.artPixels)
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { context in
            let colors = SocialSample.pinkPony.colors.map { UIColor($0).cgColor }
            guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: nil) else { return }
            context.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: side, y: side), options: [])
        }
        guard let data = image.pngData() else { return nil }
        return await Work.background(.utility) {
            (try? data.write(to: url, options: .atomic)) == nil ? nil : url
        }
    }
}

private struct CornersTab: Hashable, Identifiable {
    let id: String
    static let all = [CornersTab(id: "Songs"), CornersTab(id: "Albums"), CornersTab(id: "Artists")]
    static let sides: [CGFloat] = [22, 44, 56, 84]
    static let artPixels = 600
}
#endif
