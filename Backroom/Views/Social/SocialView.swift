#if DEBUG
import SwiftUI

@MainActor
final class SocialInboxState: ObservableObject {
    static let shared = SocialInboxState()
    @Published private(set) var open = false
    @Published private(set) var unread = SocialSample.unread
    private var unseen: [Int] = []

    func toggle() {
        set(!open)
    }

    func set(_ shown: Bool, animated: Bool = true) {
        guard open != shown else { return }
        if animated {
            withAnimation(.spring(PageSwipeLanding.slideSpring)) { open = shown }
        } else {
            open = shown
        }
        if shown {
            unread = 0
            markSeen()
        }
    }

    func close() {
        set(false)
    }

    func refresh() async {
        guard CreateService.shared.socialUserID != nil else { return heard(nil) }
        guard let notices = try? await CreateService.shared.inboxNotices() else { return }
        heard(notices)
    }

    func heard(_ notices: [InboxNotice]?) {
        guard let notices else {
            unseen = []
            unread = open ? 0 : SocialSample.unread
            return
        }
        unseen = InboxNotices.unseen(notices)
        if open { markSeen() }
        unread = open ? 0 : unseen.count
    }

    private func markSeen() {
        let ids = unseen
        unseen = []
        guard !ids.isEmpty else { return }
        Task { try? await CreateService.shared.inboxSeen(ids) }
    }
}

struct SocialView: View {
    @ObservedObject private var inbox = SocialInboxState.shared

    var body: some View {
        SwipePager(count: 2, page: shownPage, axis: .vertical, onProgress: { progress in
            SocialSwipeMeter.shared.saw(progress.neighbor)
            PageTitleSwipe.library.crossfade(to: progress.neighbor.map { $0 == 0 ? "Inbox" : HomePage.social.title },
                                             progress.fraction)
        }) { index in
            if index == 0 {
                SocialInbox()
                    .modifier(HomeScrollFade(place: .inbox))
                    .screenMark(.inbox)
            } else {
                SocialFeed()
                    .modifier(HomeScrollFade(place: .social))
                    .screenMark(.social)
            }
        }
        .background(Color.black)
    }

    private var shownPage: Binding<Int> {
        Binding(get: { inbox.open ? 0 : 1 }, set: { inbox.set($0 == 0, animated: false) })
    }
}

@MainActor
private final class SocialSwipeMeter {
    static let shared = SocialSwipeMeter()
    private var neighbor: Int?

    func saw(_ now: Int?) {
        switch SwipeMeasure.step(was: neighbor, now: now) {
        case .start: FrameHitchMeter.shared.start(label: "social inbox swipe")
        case .finish: FrameHitchMeter.shared.finish()
        case .none: break
        }
        neighbor = now
    }
}

enum SocialPage: Hashable, Identifiable {
    case me
    case person(SocialPerson, fromChat: Bool = false)
    case live(SocialFriends.Person)
    case link(String)
    case chat(SocialPerson, fromProfile: Bool = false)
    case school
    case top50
    case topArtists
    case listeners(String)
    case taste(SocialPerson, id: String?)

    var id: Self { self }

    @MainActor @ViewBuilder var page: some View {
        switch self {
        case .me:
            SocialMyProfile()
        case .person(let person, let fromChat):
            if person == SocialSample.me {
                SocialMyProfile()
            } else if let live = person.live {
                SocialLiveProfile(person: live)
            } else {
                SocialProfilePage(profile: SocialSample.profile(person), fromChat: fromChat)
            }
        case .live(let person):
            SocialLiveProfile(person: person)
        case .link(let id):
            SocialLinkProfile(id: id)
        case .chat(let person, let fromProfile):
            SocialChatPage(person: person, fromProfile: fromProfile)
        case .school:
            SocialSchoolPage()
        case .top50:
            SocialTop50Page()
        case .topArtists:
            SocialTopArtistsPage()
        case .taste(let person, let id):
            SocialTastePage(person: person, id: id)
        case .listeners(let name):
            if let artist = SocialSample.artists.first(where: { $0.name == name }) {
                SocialListenersPage(artist: artist)
            }
        }
    }
}

struct SocialPush {
    let open: @MainActor (SocialPage) -> Void

    @MainActor func callAsFunction(_ page: SocialPage) {
        open(page)
    }

    static var root: SocialPush {
        SocialPush { SocialRoute.shared.open($0) }
    }
}

extension EnvironmentValues {
    @Entry var socialPush: SocialPush = .root
}

@MainActor
final class SocialRoute: ObservableObject {
    static let shared = SocialRoute()
    @Published var page: SocialPage?

    func open(_ page: SocialPage) {
        self.page = page
    }
}

struct SocialRouteDestination: ViewModifier {
    @ObservedObject private var route = SocialRoute.shared

    func body(content: Content) -> some View {
        content.pageDestination(item: $route.page) { SocialPageHost(page: $0) }
    }
}

struct SocialPageHost: View {
    let page: SocialPage
    @State private var next: SocialPage?

    var body: some View {
        page.page
            .steadyBottom(Design.Social.pageBottomRoom)
            .environment(\.socialPush, SocialPush { next = $0 })
            .albumPageDestination(item: $next) { SocialPageHost(page: $0) }
    }
}

struct SocialSheetPush: ViewModifier {
    @Environment(\.socialPush) private var push
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content.environment(\.socialPush, SocialPush { page in
            dismiss()
            push(page)
        })
    }
}

struct SocialProfileTap: ViewModifier {
    let person: SocialPerson
    var fromChat = false
    var zoomsFromHere = true
    var anchorID: String?
    var marksAnchor = true
    @Environment(\.socialPush) private var pagePush
    @Environment(\.socialZoom) private var zoom
    @State private var ownAnchor = "social-tap-" + UUID().uuidString
    private var anchor: String { anchorID ?? ownAnchor }

    func body(content: Content) -> some View {
        anchored(content)
            .contentShape(Rectangle())
            .highPriorityGesture(TapGesture().onEnded { push(.person(person, fromChat: fromChat)) })
    }

    @ViewBuilder private func anchored(_ content: Content) -> some View {
        if zoomsFromHere, marksAnchor, let zoom {
            content.albumZoomAnchor(id: anchor, in: zoom)
        } else {
            content
        }
    }

    private var push: SocialPush {
        guard zoomsFromHere, let zoom, zoom.canCover else { return pagePush }
        return SocialPush { [anchor, person] page in
            zoom.open(id: anchor, title: person.name, page: SocialPageHost(page: page))
        }
    }
}

extension View {
    func opensProfile(_ person: SocialPerson, fromChat: Bool = false, zoomsFromHere: Bool = true,
                      anchor: String? = nil, marksAnchor: Bool = true) -> some View {
        modifier(SocialProfileTap(person: person, fromChat: fromChat, zoomsFromHere: zoomsFromHere,
                                  anchorID: anchor, marksAnchor: marksAnchor))
    }

    func pushesSocialPagesFromSheet() -> some View {
        modifier(SocialSheetPush())
    }
}

struct SocialFeed: View {
    @ObservedObject private var account = CreateService.shared
    @Environment(\.socialPush) private var push
    @State private var replying: SocialReply?
    @ObservedObject private var reports = SocialReportStore.shared
    @ObservedObject private var blocks = SocialBlockStore.shared
    @State private var live: [SocialNote] = []
    @State private var liveOwner: String?
    @State private var liveChats: [SocialChatSummary]?

    private var notes: [SocialNote] {
        let me = account.socialUserID
        return ListeningRow.notes(live: me != nil && liveOwner == me ? live : nil,
                                  signedIn: me != nil,
                                  samplesForSignedIn: ListeningRow.samplesForSignedIn,
                                  samples: SocialSample.notes)
            .filter { shown($0.person) }
    }

    private func shown(_ person: SocialPerson) -> Bool {
        !reports.hides(person) && !blocks.hides(person)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !notes.isEmpty {
                    SocialNotesRow(notes: notes, onTap: { replying = .note($0) })
                }
                LazyVStack(spacing: 0) {
                    ForEach(chats) { chat in
                        Button { push(.chat(chat.person)) } label: { SocialChatRow(chat: chat) }
                            .buttonStyle(.plain)
                    }
                }
                .padding(.top, Design.Space.m)
            }
        }
        .background(Color.black)
        .socialReply($replying)
        .task(id: account.socialUserID) { await loadLive() }
        .task(id: account.socialUserID) { await SocialReportStore.shared.send() }
        .task(id: account.socialUserID) { await SocialBlockStore.shared.load() }
        .task(id: account.socialUserID) { liveChats = await SocialChats.list() }
    }

    private var chats: [SocialChatSummary] {
        guard account.socialUserID != nil, let liveChats else { return SocialSample.chats.filter { shown($0.person) } }
        return liveChats.filter { shown($0.person) }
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
            return SocialNote(person: SocialPerson(name: person.name, color: ProfileColor.of(person.id).color, live: person, avatarPath: person.avatarPath),
                              song: SocialSong(SocialFriends.Song(title: listen.title, artist: listen.artist)),
                              time: SocialFriends.ago(started, now: now))
        }
        liveOwner = me
    }
}

struct SocialNotesRow: View {
    let notes: [SocialNote]
    let onTap: (SocialNote) -> Void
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
                                    .background(.black, in: RoundedRectangle(cornerRadius: Picture.ring(around: Self.avatar, padding: Design.Space.xxs, .person), style: .continuous))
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
                        Button("Favorite", icon: FavoriteSymbol.action(false)) {
                            SongMenu.run(.lookup { await SocialPlay.item(for: note.song) }) { LibraryState.shared.apply(.favoriteToggled($0)) }
                        }
                        Button("Add to Playlist", icon: "text.badge.plus") {
                            Task { if let item = await SocialPlay.item(for: note.song) { AddToPlaylist.present([item]) } }
                        }
                        ShareLink(item: ShareText.card(note.song.title, note.song.artist)) {
                            Label("Share Song", icon: "square.and.arrow.up")
                        }
                        SocialReportMenu(person: note.person, subject: "note:" + note.song.title + " - " + note.song.artist,
                                         title: note.song.title, artist: note.song.artist)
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
    @State private var anchor = "social-chat-" + UUID().uuidString

    var body: some View {
        HStack(spacing: Design.Space.l) {
            SocialAvatar(person: chat.person, side: 52)
                .opensProfile(chat.person, anchor: anchor)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(chat.person.name)
                    .font(.body)
                    .foregroundStyle(.white)
                    .opensProfile(chat.person, anchor: anchor, marksAnchor: false)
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
#endif
