#if DEBUG
import SwiftUI

struct SocialMessage: Identifiable, Hashable {
    let id = UUID()
    let fromMe: Bool
    let text: String
    let time: String
    var day: String?
    var repliedTo: SocialSong?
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

struct SocialChatPage: View {
    let person: SocialPerson
    @State private var messages: [SocialMessage]
    @State private var draft = ""
    @State private var reveal: CGFloat = 0
    static let timesWidth: CGFloat = 72

    init(person: SocialPerson) {
        self.person = person
        _messages = State(initialValue: SocialSample.messages(with: person))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 6) {
                ForEach(messages) { message in
                    if let day = message.day {
                        Text(day)
                            .font(.caption)
                            .foregroundStyle(Palette.secondaryText)
                            .padding(.top, 12)
                    }
                    SocialMessageRow(message: message, person: person, reveal: reveal)
                }
            }
            .padding(.horizontal, TileGrid.inset)
            .padding(.vertical, 12)
        }
        .defaultScrollAnchor(.bottom)
        .simultaneousGesture(timesDrag)
        .background(Color.black)
        .safeAreaInset(edge: .bottom) { composer }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 2) {
                    SocialAvatar(person: person, side: 30)
                    Text(person.name).font(.caption2.weight(.semibold)).foregroundStyle(.white)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var timesDrag: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { drag in
                guard abs(drag.translation.width) > abs(drag.translation.height) else { return }
                reveal = min(Self.timesWidth, max(0, -drag.translation.width))
            }
            .onEnded { _ in
                withAnimation(.spring(duration: 0.3)) { reveal = 0 }
            }
    }

    private var composer: some View {
        HStack(spacing: 10) {
            TextField("Message", text: $draft)
                .submitLabel(.send)
                .onSubmit(send)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .glassEffect(.regular, in: .capsule)
            Button(action: send) {
                Image(systemName: "message.fill")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .contentShape(Circle())
            }
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel("Send")
            .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.bottom, 8)
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        messages.append(SocialMessage(fromMe: true, text: text, time: "now"))
        draft = ""
    }
}

struct SocialMessageRow: View {
    let message: SocialMessage
    let person: SocialPerson
    let reveal: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            if message.fromMe { Spacer(minLength: 60) }
            VStack(alignment: message.fromMe ? .trailing : .leading, spacing: 6) {
                if let song = message.repliedTo {
                    SocialRepliedCard(song: song, person: person)
                }
                Text(message.text)
                    .font(.body)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .glassEffect(message.fromMe ? .regular.tint(.white.opacity(0.18)) : .regular,
                                 in: .rect(cornerRadius: 19, style: .continuous))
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
                .padding(.trailing, reveal - SocialChatPage.timesWidth + 4)
        }
    }
}

struct SocialRepliedCard: View {
    let song: SocialSong
    let person: SocialPerson

    var body: some View {
        HStack(spacing: 10) {
            SocialCover(song: song, side: 40)
            VStack(alignment: .leading, spacing: 1) {
                Text(song.title).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                Text("Replied to \(person.firstName)’s listen").font(.caption).foregroundStyle(.white.opacity(0.75))
            }
        }
        .padding(8)
        .glassEffect(.regular.tint(.white.opacity(0.18)), in: .rect(cornerRadius: 19, style: .continuous))
    }
}
#endif
