#if DEBUG
import SwiftUI

struct InboxItem: Identifiable {
    let person: SocialPerson
    let headline: String
    let detail: String
    let colors: [Color]
    var id: String { person.id + headline }
}

extension SocialSample {
    static let earlier: [InboxItem] = [
        InboxItem(person: jordan, headline: "Jordan sent an album", detail: "Florida Static · Coastline Club · 2 h", colors: floridaStatic.colors),
        InboxItem(person: rico, headline: "Rico sent a playlist", detail: "Night Shift · 18 songs · You reacted 🔥", colors: ladder.colors),
    ]
    static let reactions = ["🔥", "❤️", "😮", "😭"]
    static let chat: [(fromMe: Bool, text: String)] = [
        (false, "this is the one from the car"),
        (true, "NO WAY you found it"),
        (false, "deluxe has a longer outro too"),
        (true, "sending you the live one"),
    ]
}

struct SocialInbox: View {
    @State private var reaction: String?
    @State private var chatOpen = false

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            dayHeader("New")
            InboxRow(item: InboxItem(person: SocialSample.lena, headline: "Lena sent a song",
                                     detail: "Neon Exit · Lumen · 12 min", colors: SocialSample.neonExit.colors))
            VStack(alignment: .leading, spacing: 10) {
                Text("“this is the one from the car”")
                    .font(.subheadline).foregroundStyle(.secondary)
                ScrollView(.horizontal) {
                    HStack(spacing: 6) {
                        ForEach(SocialSample.reactions, id: \.self) { emoji in
                            reactionButton(emoji)
                        }
                        Button("Message") { chatOpen = true }
                            .buttonStyle(.glassPillCompact)
                    }
                }
                .scrollIndicators(.hidden)
                SocialCommentThread(comments: [
                    SocialComment(person: SocialSample.rico, text: "the bridge on this one 😭"),
                    SocialComment(person: SocialSample.maya, text: "played it 3 times already"),
                ], placeholder: "Add a comment")
                .padding(10)
                .background(Palette.controlBackground, in: RoundedRectangle(cornerRadius: 14))
            }
            .padding(.leading, 74)
            .padding(.trailing)
            .padding(.bottom, 10)
            dayHeader("Earlier")
            ForEach(SocialSample.earlier) { InboxRow(item: $0) }
        }
        .navigationDestination(isPresented: $chatOpen) { SocialChat(person: SocialSample.lena) }
    }

    @ViewBuilder private func reactionButton(_ emoji: String) -> some View {
        let label = emoji == "🔥" ? "\(emoji) \(reaction == emoji ? 3 : 2)" : emoji
        if reaction == emoji {
            Button(label) { reaction = nil }.buttonStyle(.universalCompact)
        } else {
            Button(label) { reaction = emoji }.buttonStyle(.glassPillCompact)
        }
    }

    private func dayHeader(_ title: String) -> some View {
        Text(title)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal)
            .padding(.top, 12)
            .padding(.bottom, 2)
    }
}

struct InboxRow: View {
    let item: InboxItem

    var body: some View {
        HStack(spacing: 12) {
            SocialAvatar(person: item.person)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.headline).font(.body.weight(.semibold)).lineLimit(1)
                Text(item.detail).font(.footnote).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 0)
            SocialCover(colors: item.colors, size: 44)
        }
        .padding(.horizontal)
        .frame(minHeight: 62)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Palette.separator).frame(height: 1 / 3).padding(.leading, 74)
        }
    }
}

struct SocialChat: View {
    let person: SocialPerson
    @State private var mine: [String] = []
    @State private var draft = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                HStack(spacing: 10) {
                    SocialCover(colors: SocialSample.neonExit.colors, size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Neon Exit").font(.subheadline.weight(.semibold))
                        Text("Lumen · sent 12 min ago").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .padding(8)
                .background(Palette.controlBackground, in: RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 40)
                .padding(.bottom, 10)
                ForEach(Array((SocialSample.chat + mine.map { (true, $0) }).enumerated()), id: \.offset) { _, message in
                    bubble(message.text, fromMe: message.fromMe)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 8) {
                TextField("Message", text: $draft)
                    .submitLabel(.send)
                    .onSubmit(send)
                Button(action: send) { Image(systemName: "arrow.up") }
                    .buttonStyle(.universalCircle)
                    .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.leading, 14)
            .padding(3)
            .glassEffect(.regular, in: Capsule())
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
        }
        .background(Color.black)
        .navigationTitle(person.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func bubble(_ text: String, fromMe: Bool) -> some View {
        Text(text)
            .font(.subheadline)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(fromMe ? Color(.systemGray3) : Palette.controlBackground, in: RoundedRectangle(cornerRadius: 18))
            .frame(maxWidth: 280, alignment: fromMe ? .trailing : .leading)
            .frame(maxWidth: .infinity, alignment: fromMe ? .trailing : .leading)
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        mine.append(text)
        draft = ""
    }
}
#endif
