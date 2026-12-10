#if DEBUG
import SwiftUI

@MainActor
final class SocialInboxState: ObservableObject {
    static let shared = SocialInboxState()
    @Published private(set) var open = false
    @Published private(set) var unread = SocialSample.unread

    func toggle() {
        set(!open)
    }

    func set(_ shown: Bool) {
        guard open != shown else { return }
        withAnimation(.smooth(duration: 0.45)) { open = shown }
        if shown { unread = 0 }
    }

    func close() {
        set(false)
    }
}

struct SocialView: View {
    @ObservedObject private var inbox = SocialInboxState.shared

    var body: some View {
        GeometryReader { geo in
            let away = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            ZStack(alignment: .top) {
                SocialFeed()
                    .modifier(SocialEdgePull(fromTop: true) { inbox.set(true) })
                    .offset(y: inbox.open ? away : 0)
                    .allowsHitTesting(!inbox.open)
                SocialInbox()
                    .modifier(SocialEdgePull(fromTop: false) { inbox.set(false) })
                    .offset(y: inbox.open ? 0 : -away)
                    .allowsHitTesting(inbox.open)
            }
        }
        .background(Color.black)
    }
}

struct SocialEdgePull: ViewModifier {
    let fromTop: Bool
    let action: () -> Void
    @State private var pulled: CGFloat = 0
    static let distance: CGFloat = 70

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: CGFloat.self) { geo in
                if fromTop { return -(geo.contentOffset.y + geo.contentInsets.top) }
                let end = max(-geo.contentInsets.top, geo.contentSize.height + geo.contentInsets.bottom - geo.bounds.height)
                return geo.contentOffset.y - end
            } action: { _, value in
                pulled = value
            }
            .onScrollPhaseChange { old, new in
                if old == .interacting, new != .interacting, pulled > Self.distance { action() }
            }
    }
}

struct SocialProfileTap: ViewModifier {
    let person: SocialPerson
    var fromChat = false
    @State private var shown = false

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .highPriorityGesture(TapGesture().onEnded { shown = true })
            .sheet(isPresented: $shown) { SocialProfileSheet(person: person, fromChat: fromChat) }
    }
}

extension View {
    func opensProfile(_ person: SocialPerson, fromChat: Bool = false) -> some View {
        modifier(SocialProfileTap(person: person, fromChat: fromChat))
    }
}

struct SocialFeed: View {
    @ObservedObject private var account = CreateService.shared
    @State private var replying: SocialNote?
    @State private var soon: SocialSoon?
    @State private var live: [SocialNote] = []
    @State private var liveOwner: String?

    private var notes: [SocialNote] {
        guard let me = account.socialUserID else { return SocialSample.notes }
        return liveOwner == me ? live : []
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !notes.isEmpty {
                    SocialNotesRow(notes: notes, onTap: { replying = $0 }, onSoon: { soon = $0 })
                }
                LazyVStack(spacing: 0) {
                    ForEach(SocialSample.chats) { chat in
                        NavigationLink { SocialChatPage(person: chat.person) } label: { SocialChatRow(chat: chat) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.top, Design.Space.m)
            }
        }
        .background(Color.black)
        .sheet(item: $replying) { SocialReplySheet(note: $0) }
        .socialSoonSheet($soon)
        .task(id: account.socialUserID) { await loadLive() }
    }

    private func loadLive() async {
        guard let me = account.socialUserID,
              let listens = try? await account.friendsListening(),
              let people = try? await account.people(ids: listens.map(\.userID)),
              !Task.isCancelled else { return }
        let now = Date()
        live = listens.compactMap { listen in
            guard let person = people.first(where: { $0.id == listen.userID }) else { return nil }
            let started = SocialFriends.date(listen.startedAt) ?? now
            return SocialNote(person: SocialPerson(name: person.name, color: SocialSample.me.color, live: person, avatarPath: person.avatarPath),
                              song: SocialSong(SocialFriends.Song(title: listen.title, artist: listen.artist)),
                              time: SocialFriends.ago(started, now: now))
        }
        liveOwner = me
    }
}

struct SocialNotesRow: View {
    let notes: [SocialNote]
    let onTap: (SocialNote) -> Void
    let onSoon: (SocialSoon) -> Void
    static let side: CGFloat = Design.Social.noteSide
    static let avatar: CGFloat = Design.Social.noteAvatar
    static let hang: CGFloat = Design.Social.noteHang

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: TileGrid.columnGap) {
                ForEach(notes) { note in
                    Button { onTap(note) } label: {
                    GridTile(title: note.song.title, subtitle: note.song.artist, side: Self.side) {
                        SocialCover(song: note.song, side: Self.side)
                            .overlay(alignment: .bottomLeading) {
                                SocialAvatar(person: note.person, side: Self.avatar)
                                    .padding(Design.Space.xxs)
                                    .background(Circle().fill(.black))
                                    .opensProfile(note.person)
                                    .padding(.leading, Design.Space.xs)
                                    .alignmentGuide(.bottom) { $0[.bottom] - Self.hang }
                            }
                            .padding(.bottom, Self.hang)
                    }
                    .frame(width: Self.side, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button("Add to Favorites", icon: FavoriteSymbol.action(false)) { onSoon(SocialSoon(title: "Add to Favorites")) }
                        Button("Go to Artist", icon: "music.microphone") { onSoon(SocialSoon(title: note.song.artist)) }
                        Button("Add to Playlist", icon: "text.badge.plus") {
                            Task { if let item = await SocialPlay.item(for: note.song) { AddToPlaylist.present([item]) } }
                        }
                        ShareLink(item: ShareText.card(note.song.title, note.song.artist)) {
                            Label("Share Song", icon: "square.and.arrow.up")
                        }
                        Button("Report", icon: "exclamationmark.bubble", role: .destructive) { onSoon(SocialSoon(title: "Report")) }
                    }
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.vertical, Design.Space.m)
        }
    }
}

struct SocialChatRow: View {
    let chat: SocialChatSummary

    var body: some View {
        HStack(spacing: Design.Space.l) {
            SocialAvatar(person: chat.person, side: 52)
                .opensProfile(chat.person)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(chat.person.name)
                    .font(.body)
                    .foregroundStyle(.white)
                    .opensProfile(chat.person)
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
        .padding(.vertical, Design.Space.m)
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
            VStack(spacing: Design.Space.m) {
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
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Design.Space.xl), count: 3)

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
                VStack(spacing: Design.Social.sectionGap) {
                    VStack(spacing: Design.Space.s) {
                        SocialAvatar(person: person, side: 52)
                        Text(person.name).font(.headline).foregroundStyle(.white)
                    }
                    .opensProfile(person)
                    Button { SocialPlay.play(song) } label: {
                    HStack(spacing: Design.Space.l) {
                        SocialCover(song: song, side: 72)
                        VStack(alignment: .leading, spacing: Design.Space.xxs) {
                            Text(song.title).font(.headline).foregroundStyle(.white)
                            Text(song.artist).font(.subheadline).foregroundStyle(Palette.secondaryText)
                            if let listened {
                                Text(listened == "Now" ? "\(person.firstName) is playing this now" : "\(person.firstName) listened \(listened) ago")
                                    .font(.footnote)
                                    .foregroundStyle(Palette.secondaryText)
                            }
                        }
                        Spacer(minLength: 0)
                        Image(icon: "play.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                    }
                    .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    LazyVGrid(columns: columns, spacing: Design.Space.xl) {
                        ForEach(SocialStamp.picks, id: \.self) { stamp in
                            Button { react(stamp) } label: {
                                SocialStampView(stamp: stamp, font: .system(.largeTitle).width(.expanded))
                                    .scaleEffect(1.4)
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
                .padding(.top, Design.Space.xxxl)
            }
        } footer: {
            SocialComposer(placeholder: "Reply to \(person.firstName)…", draft: $draft, send: send)
                .padding(Design.Space.ml)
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
