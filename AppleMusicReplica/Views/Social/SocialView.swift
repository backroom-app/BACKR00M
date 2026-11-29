import SwiftUI

#if DEBUG
struct SocialView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SocialSection(title: "Listening Now", items: SocialSample.listening)
                SocialSection(title: "Inbox", items: SocialSample.inbox)
                SocialSection(title: "Activity", items: SocialSample.activity)
                SocialSection(title: "Communities", items: SocialSample.communities)
            }
        }
        .background(Color.black)
    }
}

struct SocialSection: View {
    let title: String
    let items: [SocialItem]

    var body: some View {
        LibrarySeeAllHeader(title: title) { SocialSeeAll(title: title, items: items) }
        SocialGrid(items: Array(items.prefix(LibraryHomeShelf.gridItems)))
    }
}

struct SocialSeeAll: View {
    let title: String
    let items: [SocialItem]

    var body: some View {
        ScrollView {
            SocialGrid(items: items)
                .padding(.top, TileGrid.rowGap)
        }
        .background(Color.black)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .preferredColorScheme(.dark)
    }
}

struct SocialGrid: View {
    let items: [SocialItem]

    var body: some View {
        let side = TileGrid.side()
        TileGridView {
            ForEach(items) { item in
                NavigationLink { SocialItemPage(item: item) } label: {
                    GridTile(title: item.title, subtitle: item.subtitle, side: side, round: item.art.isRound) {
                        SocialArtView(art: item.art, side: side)
                    }
                    .frame(width: side, alignment: .leading)
                }
                .buttonStyle(.plain)
                .contextMenu { SocialMenu(item: item) }
                .plainMenuTint()
            }
        }
    }
}

struct SocialMenu: View {
    let item: SocialItem

    var body: some View {
        if let song = item.song {
            Button {} label: { Label(item.playable ? "Play" : "Preview", systemImage: "play") }
            if item.playable {
                Button {} label: { Label("Play Next", systemImage: "text.line.first.and.arrowtriangle.forward") }
            }
            Button {} label: { Label("Go to Album", systemImage: "square.stack") }
            Button { ShareKit.present([ShareText.card(song.title, song.artist)]) } label: {
                Label("Share…", systemImage: "square.and.arrow.up")
            }
        }
        if let person = item.person {
            Button {} label: { Label("Message \(person.name)", systemImage: "message") }
        }
    }
}
#endif
