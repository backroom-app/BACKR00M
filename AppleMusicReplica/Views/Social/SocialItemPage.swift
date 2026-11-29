#if DEBUG
import SwiftUI

struct SocialItemPage: View {
    let item: SocialItem
    @State private var comments: [SocialComment]
    @State private var draft = ""
    @State private var reaction = ""
    static let commentLimit = 100
    static let reactions = ["🔥", "❤️", "😮", "😭"]

    init(item: SocialItem) {
        self.item = item
        _comments = State(initialValue: item.comments)
    }

    var body: some View {
        List {
            Section {
                SettingsArtRow(title: item.song?.title ?? item.title, subtitle: detailLine) {
                    SocialArtView(art: item.art, side: SettingsArtRow<EmptyView, EmptyView>.artSide)
                }
                if let note = item.note {
                    Text("“\(note)”").foregroundStyle(Palette.secondaryText)
                }
            }
            if item.song != nil {
                ListActionSection(footer: item.playable ? nil : "Not in your library. Plays a 30-second preview.") {
                    Button(item.playable ? "Play" : "Preview") {}
                        .buttonStyle(.universal)
                }
            }
            Section("Reaction") {
                Picker("Reaction", selection: $reaction) {
                    ForEach(Self.reactions, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.segmented)
            }
            Section {
                ForEach(comments) { comment in
                    SettingRow(title: comment.name) {
                        Text(comment.text).font(.footnote).foregroundStyle(Palette.secondaryText)
                    }
                }
                TextField("Add a comment", text: $draft)
                    .submitLabel(.send)
                    .onChange(of: draft) { _, new in
                        if new.count > Self.commentLimit { draft = String(new.prefix(Self.commentLimit)) }
                    }
                    .onSubmit(send)
            } header: {
                Text("Comments")
            } footer: {
                Text("\(draft.count)/\(Self.commentLimit)")
            }
            if let person = item.person {
                Section {
                    NavigationLink("Message \(person.name)") { SocialChat(person: person) }
                }
            }
        }
        .listBoxGap()
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .preferredColorScheme(.dark)
    }

    private var detailLine: String {
        guard let song = item.song else { return item.subtitle }
        return "\(song.artist) · \(song.album)"
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        comments.append(SocialComment(name: "You", text: text))
        draft = ""
    }
}

struct SocialChat: View {
    let person: SocialPerson
    @State private var mine: [String] = []
    @State private var draft = ""

    var body: some View {
        List {
            ForEach(Array((SocialSample.chat + mine.map { (true, $0) }).enumerated()), id: \.offset) { _, message in
                SettingRow(title: message.fromMe ? "You" : person.name) {
                    Text(message.text).font(.footnote).foregroundStyle(Palette.secondaryText)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            TextField("Message", text: $draft)
                .submitLabel(.send)
                .onSubmit(send)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .glassEffect(.regular, in: .capsule)
                .padding(.horizontal)
                .padding(.bottom, 8)
        }
        .navigationTitle(person.name)
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .preferredColorScheme(.dark)
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        mine.append(text)
        draft = ""
    }
}
#endif
