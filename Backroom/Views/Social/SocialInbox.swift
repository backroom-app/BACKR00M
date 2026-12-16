#if DEBUG
import SwiftUI

struct SocialInbox: View {
    @State private var opened: SocialReply?
    @State private var recapShown = false
    @State private var recapSeen = false
    @Environment(\.socialZoom) private var zoom
    private static let recapAnchor = "social-recap"

    @State private var pastRecaps = WeeklyRecapNotifier.past

    private var focusingRecap: Bool { SocialSample.recap.card.isReady && !recapSeen }

    private func openRecap() {
        let recap = SocialSample.recap
        recapSeen = true
        if let zoom, zoom.canCover {
            zoom.open(id: Self.recapAnchor, title: "Weekly Recap", page: SocialRecapReveal(recap: recap))
        } else {
            recapShown = true
        }
        guard recap.card.isReady else { return }
        Task {
            guard let data = await PlayHistory.shared.weeklyRecap(recap.week) else { return }
            WeeklyRecapNotifier.remember(PastRecap(id: WeeklyRecapNotice.weekID(started: recap.weekStarted),
                                                   readyAt: recap.weekStarted, album: data.album.title, artist: data.album.artist,
                                                   plays: data.album.plays, time: HistoryText.duration(data.album.seconds)))
            pastRecaps = WeeklyRecapNotifier.past
        }
    }

    static func grouped(_ reactions: [SocialReaction]) -> [(reaction: SocialReaction, others: Int)] {
        let events = reactions.enumerated().map { index, reaction in
            InboxEvent(id: reaction.id, kind: .reaction, subject: reaction.song.id, person: reaction.person.id,
                       at: Date(timeIntervalSince1970: -Double(index)))
        }
        return InboxGroups.grouped(events).compactMap { group in
            reactions.first { $0.id == group.events.first }.map { ($0, group.others) }
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                recapCard
                    .overlay {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture { if SocialSample.recap.card.isReady { openRecap() } }
                    }
                    .scaleEffect(focusingRecap ? 1.03 : 1)
                    .shadow(color: .black.opacity(focusingRecap ? 0.6 : 0), radius: 20)
                    .animation(.easeOut(duration: 0.6), value: focusingRecap)
                    .accessibilityAddTraits(SocialSample.recap.card.isReady ? .isButton : [])
                if !pastRecaps.isEmpty {
                    Text("Past Recaps")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.secondaryText)
                        .padding(.horizontal, TileGrid.inset)
                        .padding(.top, Design.Space.xl)
                        .padding(.bottom, Design.Space.xs)
                    ForEach(pastRecaps) { past in
                        VStack(alignment: .leading, spacing: Design.Space.xxs) {
                            Text("\(past.album) · \(past.artist)")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text("Week of \(HistoryText.shortDay(past.readyAt)) · \(past.plays) plays · \(past.time)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, TileGrid.inset)
                        .padding(.vertical, Design.Space.s)
                        .opacity(focusingRecap ? 0.25 : 1)
                    }
                }
                CommentNoticeRows()
                    .opacity(focusingRecap ? 0.25 : 1)
                InboxNoticeRows { day in
                    ForEach(Self.grouped(day.reactions), id: \.reaction.id) { row in
                        let reaction = row.reaction
                        Button { opened = .reaction(reaction) } label: { SocialReactionRow(reaction: reaction, others: row.others) }
                            .buttonStyle(.plain)
                    }
                }
                .opacity(focusingRecap ? 0.25 : 1)
                .animation(.easeOut(duration: 0.6), value: focusingRecap)
            }
        }
        .background(Color.black)
        .socialReply($opened)
        .onReceive(AppRouter.shared.$recapPending) { pending in
            guard pending, AppRouter.shared.takeRecap() else { return }
            SocialInboxState.shared.set(true)
            openRecap()
        }
        .task { await WeeklyRecapNotifier.schedule(started: SocialSample.recap.weekStarted) }
        .pageDestination(isPresented: $recapShown) {
            SocialRecapReveal(recap: SocialSample.recap)
        }
    }

    @ViewBuilder private var recapCard: some View {
        if let zoom {
            SocialRecapCard(recap: SocialSample.recap).albumZoomAnchor(id: Self.recapAnchor, in: zoom)
        } else {
            SocialRecapCard(recap: SocialSample.recap)
        }
    }
}

enum SocialReply: Identifiable {
    case note(SocialNote)
    case reaction(SocialReaction)

    var id: String {
        switch self {
        case .note(let note): "note " + note.id
        case .reaction(let reaction): "reaction " + reaction.id
        }
    }
}

extension View {
    func socialReply(_ reply: Binding<SocialReply?>) -> some View {
        self.sheet(item: reply) { SocialReplySheet($0) }
    }
}

private struct SocialStampGrid: View {
    let react: (String) -> Void
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Design.Space.l), count: SocialStamp.picks.count / 2)

    var body: some View {
        LazyVGrid(columns: columns, spacing: Design.Space.l) {
            ForEach(SocialStamp.picks, id: \.self) { stamp in
                Button { react(stamp) } label: {
                    SocialStampView(stamp: stamp, font: .system(size: Design.Social.replyStamp))
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("React \(stamp)")
            }
        }
    }
}

private struct SocialReplySheet: View {
    let person: SocialPerson
    let song: SocialSong
    let when: String
    let received: String?
    @State private var draft = ""
    @Environment(\.dismiss) private var dismiss

    init(_ reply: SocialReply) {
        switch reply {
        case .note(let note):
            person = note.person
            song = note.song
            when = note.time == "Now" ? "playing now" : "\(note.time) ago"
            received = nil
        case .reaction(let reaction):
            person = reaction.person
            song = reaction.song
            when = reaction.time
            received = reaction.stamp
        }
    }

    var body: some View {
        NavigationStack {
            SheetBottomStack {
                ScrollView {
                    VStack(spacing: Design.Social.sectionGap) {
                        Button { SocialPlay.play(song) } label: {
                            SocialCover(song: song, side: Design.Social.reactionSheetCover)
                                .overlay {
                                    if let received {
                                        SocialStampView(stamp: received, font: .system(size: Design.Social.reactionSheetStamp))
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        VStack(spacing: Design.Space.xxs) {
                            Text(song.title).font(.title3.weight(.bold)).foregroundStyle(.white)
                            Text("\(song.artist) · \(when)").font(.subheadline).foregroundStyle(Palette.secondaryText)
                        }
                    }
                    .padding(.horizontal, TileGrid.inset)
                    .padding(.vertical, Design.Space.l)
                }
                .scrollBounceBehavior(.basedOnSize)
            } footer: {
                VStack(spacing: Design.Space.l) {
                    SocialStampGrid(react: react)
                    MessageBar(placeholder: "Reply to \(person.firstName)…", draft: $draft, send: send)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .principal) {
                    SocialPersonTitle(person: person)
                        .opensProfile(person, zoomsFromHere: false)
                }
            }
        }
        .tint(nil)
        .fittedSheetHeights()
        .preferredColorScheme(.dark)
        .pushesSocialPagesFromSheet()
    }

    private func react(_ stamp: String) {
        if let live = person.live?.id {
            let outgoing = ChatSend.reaction(to: live, stamp: stamp, song: ChatSong(title: song.title, artist: song.artist, id: nil))
            Task { await SocialChats.send(outgoing) }
        }
        Haptics.success()
        dismiss()
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        if let live = person.live?.id {
            let outgoing = ChatSend.message(to: live, text: text, song: ChatSong(title: song.title, artist: song.artist, id: nil),
                                            key: UUID().uuidString)
            Task { await SocialChats.send(outgoing) }
        }
        Haptics.success()
        dismiss()
    }
}

struct SocialRecapCard: View {
    let recap: SocialRecap

    var body: some View {
        PictureCard(look: .recap, fill: .color(Palette.controlBackground)) {
            ArtworkView(url: nil, size: PictureCardLook.recap.side, fit: .card, blank: .question)
        } content: {
            VStack(alignment: .leading, spacing: PictureCardLook.recap.textGap) {
                Text(recap.card.title)
                    .font(PictureCardLook.recap.title)
                    .foregroundStyle(.white)
                Text(recap.card.isReady ? "See your album of the week" : "Come back when it's ready")
                    .font(PictureCardLook.recap.subtitle)
                    .foregroundStyle(.white.opacity(0.75))
            }
            Spacer(minLength: 8)
            if recap.card.isReady {
                Image(icon: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.top, Design.Space.s)
        .contentShape(Rectangle())
    }

}

struct SocialReactionRow: View {
    let reaction: SocialReaction
    var others = 0
    static let cover: CGFloat = Design.Social.reactionCover

    var body: some View {
        HStack(spacing: Design.Space.l) {
            SocialAvatar(person: reaction.person, side: 44)
                .opensProfile(reaction.person)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                (Text(InboxGroups.names(reaction.person.firstName, others: others)).bold() + Text(" reacted to your listen"))
                    .font(.body)
                    .foregroundStyle(.white)
                Text("\(reaction.song.title) · \(reaction.time)")
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            SocialCover(song: reaction.song, side: Self.cover)
                .overlay { SocialStampView(stamp: reaction.stamp, font: .title) }
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.vertical, Design.Space.m)
        .contentShape(Rectangle())
    }
}
#endif
