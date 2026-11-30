#if DEBUG
import SwiftUI

@MainActor
final class SocialInboxState: ObservableObject {
    static let shared = SocialInboxState()
    @Published private(set) var open = false

    func toggle() {
        withAnimation(.smooth(duration: 0.45)) { open.toggle() }
    }

    func close() {
        guard open else { return }
        withAnimation(.smooth(duration: 0.45)) { open = false }
    }
}

struct SocialView: View {
    @ObservedObject private var inbox = SocialInboxState.shared

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                SocialFeed()
                    .offset(y: inbox.open ? geo.size.height : 0)
                    .allowsHitTesting(!inbox.open)
                SocialInbox()
                    .offset(y: inbox.open ? 0 : -geo.size.height)
                    .allowsHitTesting(inbox.open)
            }
        }
        .clipped()
        .background(Color.black)
    }
}

struct SocialFeed: View {
    @State private var replying: SocialNote?
    @State private var soon: SocialSoon?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SocialNotesRow(notes: SocialSample.notes, onTap: { replying = $0 }, onSoon: { soon = $0 })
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
        .sheet(item: $replying) { SocialReplySheet(note: $0) }
        .socialSoonSheet($soon)
    }
}

struct SocialNotesRow: View {
    let notes: [SocialNote]
    let onTap: (SocialNote) -> Void
    let onSoon: (SocialSoon) -> Void
    static let side: CGFloat = 84
    static let avatar: CGFloat = 32
    static let hang: CGFloat = 10

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: TileGrid.columnGap) {
                ForEach(notes) { note in
                    Button { onTap(note) } label: {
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
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button("Add to Favorites", systemImage: FavoriteSymbol.action(false)) { onSoon(SocialSoon(title: "Add to Favorites")) }
                        Button("Go to Artist", systemImage: "music.microphone") { onSoon(SocialSoon(title: note.song.artist)) }
                        Button("Add to Playlist", systemImage: "text.badge.plus") { onSoon(SocialSoon(title: "Add to Playlist")) }
                        ShareLink(item: ShareText.card(note.song.title, note.song.artist)) {
                            Label("Share Song", systemImage: "square.and.arrow.up")
                        }
                        Button("Report", systemImage: "exclamationmark.bubble", role: .destructive) { onSoon(SocialSoon(title: "Report")) }
                    }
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
struct SocialSoon: Identifiable {
    let title: String
    var id: String { title }
}

extension View {
    func socialSoonSheet(_ soon: Binding<SocialSoon?>) -> some View {
        sheet(item: soon) { item in
            VStack(spacing: 8) {
                Text(item.title).font(.title2.weight(.bold)).foregroundStyle(.white)
                Text("Coming in a later build").font(.subheadline).foregroundStyle(Palette.secondaryText)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .sheetHeights([.medium])
            .preferredColorScheme(.dark)
        }
    }
}

struct SocialReplySheet: View {
    let person: SocialPerson
    let song: SocialSong
    @State private var draft = ""
    @Environment(\.dismiss) private var dismiss
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    let listened: String?

    init(note: SocialNote) {
        person = note.person
        song = note.song
        listened = note.time
    }

    init(person: SocialPerson, song: SocialSong) {
        self.person = person
        self.song = song
        listened = nil
    }

    var body: some View {
        SheetBottomStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 6) {
                        SocialAvatar(person: person, side: 52)
                        Text(person.name).font(.headline).foregroundStyle(.white)
                        Text("Only \(person.firstName) sees your reply")
                            .font(.footnote)
                            .foregroundStyle(Palette.secondaryText)
                    }
                    HStack(spacing: 12) {
                        SocialCover(song: song, side: 72)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(song.title).font(.headline).foregroundStyle(.white)
                            Text(song.artist).font(.subheadline).foregroundStyle(Palette.secondaryText)
                            if let listened {
                                Text(listened == "Now" ? "\(person.firstName) is playing this now" : "\(person.firstName) listened \(listened) ago")
                                    .font(.footnote)
                                    .foregroundStyle(Palette.secondaryText)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(SocialStamp.picks, id: \.self) { stamp in
                            Button { react(stamp) } label: {
                                SocialStampView(stamp: stamp, font: .largeTitle)
                                    .frame(maxWidth: .infinity)
                                    .aspectRatio(1, contentMode: .fit)
                                    .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .glassEffect(.regular.interactive(), in: .circle)
                        }
                    }
                }
                .padding(.horizontal, TileGrid.inset)
                .padding(.top, 24)
            }
        } footer: {
            SocialComposer(placeholder: "Reply to \(person.firstName)…", draft: $draft, send: send)
        }
        .sheetHeights([.medium, .large])
        .preferredColorScheme(.dark)
    }

    private func react(_ stamp: SocialStamp) {
        Haptics.success()
        dismiss()
    }

    private func send() {
        guard !draft.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        Haptics.success()
        dismiss()
    }
}
#endif
