#if DEBUG
import SwiftUI

struct SocialPerson: Identifiable, Hashable {
    let name: String
    let handle: String
    let colors: [Color]
    var id: String { handle }
}

enum SongSource {
    case library, module(String), preview, none
}

struct SocialSong: Identifiable, Hashable {
    let title: String
    let artist: String
    let album: String
    let colors: [Color]
    var id: String { title }
}

enum SocialSample {
    static let maya = SocialPerson(name: "Maya", handle: "@maya", colors: [.orange, .yellow])
    static let jordan = SocialPerson(name: "Jordan", handle: "@jdn", colors: [.cyan, .blue])
    static let rico = SocialPerson(name: "Rico", handle: "@rico", colors: [.green, .mint])
    static let sam = SocialPerson(name: "Sam", handle: "@samk", colors: [.pink, .orange])
    static let lena = SocialPerson(name: "Lena", handle: "@lena", colors: [.purple, .indigo])

    static let neonExit = SocialSong(title: "Neon Exit", artist: "Lumen", album: "After Hours Club", colors: [.pink, .purple])
    static let floridaStatic = SocialSong(title: "Florida Static", artist: "Coastline Club", album: "Florida Static (Deluxe)", colors: [.blue, .cyan])
    static let ladder = SocialSong(title: "Ladder to the Sky", artist: "Nightline", album: "Upward", colors: [.gray, .secondary])
    static let goldenHour = SocialSong(title: "Golden Hour Drive (Live)", artist: "Sunday Static", album: "Live at the Pier", colors: [.red, .orange])
    static let paperPlanes = SocialSong(title: "Paper Planes at Dawn", artist: "Velvet Room", album: "Morning Tapes", colors: [.teal, .green])
}

struct SocialAvatar: View {
    let person: SocialPerson
    var size: CGFloat = 44

    var body: some View {
        Circle()
            .fill(LinearGradient(colors: person.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .overlay(Text(String(person.name.prefix(1))).font(initialStyle.weight(.semibold)).foregroundStyle(.white))
            .circleArtworkOutline()
    }

    private var initialStyle: Font {
        switch size {
        case ..<26: .caption2
        case ..<36: .footnote
        case ..<60: .title3
        default: .largeTitle
        }
    }
}

struct SocialCover: View {
    let colors: [Color]
    var size: CGFloat = 56

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.11)
            .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .artworkOutline(size: size, cornerRadius: size * 0.11)
    }
}

struct SocialDayHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal)
            .padding(.top, 12)
            .padding(.bottom, 2)
    }
}

struct SocialPersonRow<Trailing: View>: View {
    let person: SocialPerson
    let headline: String
    let detail: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            SocialAvatar(person: person)
            VStack(alignment: .leading, spacing: 2) {
                Text(headline).font(.body.weight(.semibold)).lineLimit(1)
                Text(detail).font(.footnote).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 0)
            trailing
        }
        .padding(.horizontal)
        .frame(minHeight: 62)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Palette.separator).frame(height: 1 / 3).padding(.leading, 74)
        }
    }
}

struct SocialComment: Identifiable, Hashable {
    let id = UUID()
    let person: SocialPerson?
    let text: String
}

struct SocialCommentThread: View {
    @State var comments: [SocialComment]
    let placeholder: String
    @State private var draft = ""
    static let limit = 100

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(comments) { comment in
                HStack(spacing: 7) {
                    if let person = comment.person {
                        SocialAvatar(person: person, size: 22)
                        Text(person.name).font(.footnote.weight(.semibold))
                    } else {
                        Circle().fill(Color(.systemGray4)).frame(width: 22, height: 22)
                            .overlay(Text("Y").font(.caption2.weight(.semibold)))
                        Text("You").font(.footnote.weight(.semibold))
                    }
                    Text(comment.text).font(.footnote).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            HStack {
                TextField(placeholder, text: $draft)
                    .font(.subheadline)
                    .submitLabel(.send)
                    .onChange(of: draft) { _, new in
                        if new.count > Self.limit { draft = String(new.prefix(Self.limit)) }
                    }
                    .onSubmit(send)
                Text("\(draft.count)/\(Self.limit)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 10))
        }
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        comments.append(SocialComment(person: nil, text: text))
        draft = ""
    }
}
#endif
