#if DEBUG
import SwiftUI

struct SocialMessage: Identifiable, Hashable {
    let id = UUID()
    let fromMe: Bool
    let text: String
    let time: String
    var day: String?
    var repliedTo: SocialSong?
    var song: MediaItem?
}

extension SocialSample {
    static func messages(with person: SocialPerson) -> [SocialMessage] {
        [
            SocialMessage(fromMe: false, text: "are you going to the show in March?", time: "10:04 PM", day: "Yesterday 10:04 PM"),
            SocialMessage(fromMe: true, text: "yes!! got floor tickets", time: "10:06 PM"),
            SocialMessage(fromMe: false, text: "ok we’re going together then", time: "10:07 PM"),
            SocialMessage(fromMe: true, text: "the bridge is SO good", time: "2:14 PM", day: "Today 2:14 PM", repliedTo: goodLuck),
            SocialMessage(fromMe: false, text: "told you", time: "2:16 PM"),
        ]
    }
}

struct SocialPersonTitle: View {
    let person: SocialPerson
    var anchored = false

    var body: some View {
        HStack(spacing: Design.Space.m) {
            if anchored {
                SocialAvatar(person: person, side: TopBarSize.glass, fit: .topBar)
                    .socialZoomAnchor(person, side: TopBarSize.glass)
            } else {
                SocialAvatar(person: person, side: TopBarSize.glass, fit: .topBar)
            }
            Text(person.name).font(.headline).foregroundStyle(.white)
        }
    }
}

struct SocialChatPage: View {
    let person: SocialPerson
    var fromProfile = false
    @Environment(\.dismiss) private var dismiss
    @State private var messages: [SocialMessage]
    @State private var draft = ""
    @State private var reveal: CGFloat = 0
    @State private var timesDrag = PageSwipeDrag()
    static let timesWidth: CGFloat = Design.Social.chatTimesWidth

    init(person: SocialPerson, fromProfile: Bool = false) {
        self.person = person
        self.fromProfile = fromProfile
        _messages = State(initialValue: SocialSample.messages(with: person) + SongOutbox.shared.messages(for: person))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(messages.enumerated()), id: \.element.id) { index, message in
                    VStack(spacing: Design.Space.s) {
                        if let day = message.day {
                            Text(day)
                                .font(.caption)
                                .foregroundStyle(Palette.secondaryText)
                                .padding(.top, Design.Space.l)
                        }
                        SocialMessageRow(message: message, person: person, reveal: reveal,
                                         onTap: toggleTimes, onPlay: { SocialPlay.play($0) })
                    }
                    .padding(.top, ChatGap.above(fromMe: message.fromMe, after: sender(before: index), gap: Design.Space.s))
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.vertical, Design.Space.l)
        }
        .defaultScrollAnchor(.bottom)
        .tabBarFollowsShownPage(0)
        .pageSwipe(pageCount: 2, onChanged: { dx in
            _ = timesDrag.changed(dx, index: 0, count: 2)
            reveal = min(Self.timesWidth, -timesDrag.dragX)
        }, onEnded: { velocity in
            _ = timesDrag.ended(velocity: velocity, index: 0, count: 2)
            timesDrag = PageSwipeDrag()
            withAnimation(.spring(PageSwipeLanding.settleSpring)) { reveal = 0 }
        })
        .floatingRowBelowContent { composer }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                header
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private var header: some View {
        if fromProfile {
            SocialPersonTitle(person: person)
                .contentShape(Rectangle())
                .highPriorityGesture(TapGesture().onEnded { dismiss() })
        } else {
            SocialPersonTitle(person: person, anchored: true).opensProfileWithZoom(person, page: .person(person, fromChat: true))
        }
    }

    private func sender(before index: Int) -> Bool? {
        messages.indices.contains(index - 1) ? messages[index - 1].fromMe : nil
    }

    private func toggleTimes() {
        withAnimation(.spring(duration: 0.3)) { reveal = reveal > 0 ? 0 : Self.timesWidth }
    }

    private var composer: some View {
        SocialComposer(placeholder: "Message", draft: $draft, send: send)
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        messages.append(SocialMessage(fromMe: true, text: text, time: "now"))
        draft = ""
    }
}

struct SocialComposer: View {
    let placeholder: String
    @Binding var draft: String
    let send: () -> Void

    var body: some View {
        TextField(placeholder, text: $draft)
            .submitLabel(.send)
            .onSubmit(send)
            .padding(.horizontal, Design.Space.xl)
            .frame(minHeight: Design.Control.tap)
            .glassEffect(.regular.interactive(), in: .capsule)
    }
}

struct SocialMessageRow: View {
    let message: SocialMessage
    let person: SocialPerson
    let reveal: CGFloat
    let onTap: () -> Void
    let onPlay: (SocialSong) -> Void
    static let bubble = RoundedRectangle(cornerRadius: Design.Social.chatBubbleCorner, style: .continuous)

    var body: some View {
        HStack(spacing: 0) {
            if message.fromMe { Spacer(minLength: 60) }
            VStack(alignment: message.fromMe ? .trailing : .leading, spacing: Design.Space.s) {
                if let song = message.repliedTo {
                    Button { onPlay(song) } label: { SocialRepliedCard(song: song, person: person) }
                        .buttonStyle(.plain)
                        .songMenu(finding: { await SocialPlay.item(for: song) })
                }
                if let song = message.song {
                    Button { SocialPlay.play(song) } label: { SocialSentSongCard(item: song) }
                        .buttonStyle(.plain)
                        .songMenu(song)
                }
                if !message.text.isEmpty {
                    Text(message.text)
                        .font(.body)
                        .foregroundStyle(.white)
                        .padding(.horizontal, Design.Social.chatBubbleSide)
                        .padding(.vertical, Design.Social.chatBubbleVertical)
                        .background(message.fromMe ? ModSettings.accent : Color.clear, in: SocialMessageRow.bubble)
                        .glassEffect(.regular, in: SocialMessageRow.bubble)
                        .contentShape(.interaction, SocialMessageRow.bubble)
                        .contentShape(.contextMenuPreview, SocialMessageRow.bubble)
                        .onTapGesture(perform: onTap)
                        .accessibilityAddTraits(.isButton)
                        .contextMenu {
                            Button("Copy", icon: "doc.on.doc") { UIPasteboard.general.string = message.text }
                            Button("Show Time", icon: "clock", action: onTap)
                        }
                }
            }
            if !message.fromMe { Spacer(minLength: 60) }
        }
        .padding(.trailing, message.fromMe ? reveal : 0)
        .overlay(alignment: .trailing) {
            Text(message.time)
                .font(.caption2)
                .foregroundStyle(Palette.secondaryText)
                .fixedSize()
                .opacity(reveal / SocialChatPage.timesWidth)
                .padding(.trailing, reveal - SocialChatPage.timesWidth + Design.Social.socialMessageRowTrailingPadding)
        }
    }
}

struct SocialRepliedCard: View {
    let song: SocialSong
    let person: SocialPerson

    var body: some View {
        PictureCard(look: .replied, fill: .tintedGlass(.white.opacity(0.18))) {
            SocialCover(song: song, side: PictureCardLook.replied.side, fit: .card)
        } content: {
            VStack(alignment: .leading, spacing: PictureCardLook.replied.textGap) {
                Text(song.title).font(PictureCardLook.replied.title).foregroundStyle(.white)
                Text("Replied to \(person.firstName)’s listen").font(PictureCardLook.replied.subtitle).foregroundStyle(.white.opacity(0.75))
            }
        }
    }
}
#endif
