#if DEBUG
import SwiftUI

struct SocialView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SocialNotesRow(notes: SocialSample.notes)
                LazyVStack(spacing: 0) {
                    ForEach(SocialSample.chats) { chat in
                        NavigationLink { SocialChatPage(person: chat.person) } label: { SocialChatRow(chat: chat) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.top, 8)
            }
        }
        .background(Color.black)
    }
}

struct SocialNotesRow: View {
    let notes: [SocialNote]
    static let side: CGFloat = 84
    static let avatar: CGFloat = 32
    static let hang: CGFloat = 10

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: TileGrid.columnGap) {
                ForEach(notes) { note in
                    GridTile(title: note.song.title, subtitle: note.song.artist, side: Self.side) {
                        SocialCover(song: note.song, side: Self.side)
                            .overlay(alignment: .bottomLeading) {
                                SocialAvatar(person: note.person, side: Self.avatar)
                                    .padding(2)
                                    .background(Circle().fill(.black))
                                    .padding(.leading, 4)
                                    .alignmentGuide(.bottom) { $0[.bottom] - Self.hang }
                            }
                            .padding(.bottom, Self.hang)
                    }
                    .frame(width: Self.side, alignment: .leading)
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.vertical, 8)
        }
    }
}

struct SocialChatRow: View {
    let chat: SocialChatSummary

    var body: some View {
        HStack(spacing: 12) {
            SocialAvatar(person: chat.person, side: 52)
            VStack(alignment: .leading, spacing: 2) {
                Text(chat.person.name)
                    .font(.body)
                    .foregroundStyle(.white)
                Text(chat.preview)
                    .font(.subheadline)
                    .foregroundStyle(Palette.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text(chat.time)
                .font(.footnote)
                .foregroundStyle(Palette.secondaryText)
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, TileGrid.inset)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
#endif
