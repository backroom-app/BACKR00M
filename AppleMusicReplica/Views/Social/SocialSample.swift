#if DEBUG
import SwiftUI

enum SocialReference {
    static let stills = URL(string: "https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z")
    static let decisions = "docs/social-decisions.md"
}

struct SocialPerson: Identifiable, Hashable {
    let name: String
    let color: Color
    var id: String { name }
    var firstName: String { name.components(separatedBy: " ").first ?? name }
}

struct SocialSong: Identifiable, Hashable {
    let title: String
    let artist: String
    let colors: [Color]
    var id: String { title }
}

struct SocialNote: Identifiable, Hashable {
    let person: SocialPerson
    let song: SocialSong
    let time: String
    var id: String { person.id }
}

struct SocialChatSummary: Identifiable, Hashable {
    let person: SocialPerson
    let preview: String
    let time: String
    var id: String { person.id }
}

enum SocialStamp: Hashable {
    case no
    case emoji(String)

    static let picks: [SocialStamp] = [.no, .emoji("🧠⚡"), .emoji("🍔"), .emoji("🔥"), .emoji("😭"), .emoji("🫡"), .emoji("💀"), .emoji("🤝")]
}

struct SocialReaction: Identifiable, Hashable {
    let person: SocialPerson
    let song: SocialSong
    let stamp: SocialStamp
    let time: String
    var id: String { person.id + song.id }
}

struct SocialReactionDay: Identifiable {
    let title: String
    let reactions: [SocialReaction]
    var id: String { title }
}

struct SocialRecap {
    let days: String
    let song: SocialSong
}

@MainActor
enum SocialPlay {
    static func play(_ song: SocialSong) {
        Task {
            let key = CatalogMerge.matchKey(title: song.title, artist: song.artist)
            let item: MediaItem?
            if let local = LocalSearchIndex.shared.songs.first(where: { CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key }) {
                item = local
            } else {
                item = try? await ITunesProvider().search("\(song.artist) \(song.title)", limit: 1).first
            }
            guard let item else { return }
            try? await MusicBackend.shared.player.play(item, queue: [item])
        }
    }
}

enum SocialSample {
    static let maya = SocialPerson(name: "Maya Chen", color: Color(hex: 0x5E7CE2))
    static let jordan = SocialPerson(name: "Jordan Reyes", color: Color(hex: 0xD9822B))
    static let priya = SocialPerson(name: "Priya Patel", color: Color(hex: 0x2E9E6B))
    static let sam = SocialPerson(name: "Sam Okafor", color: Color(hex: 0x8E5BD6))
    static let leo = SocialPerson(name: "Leo Martins", color: Color(hex: 0xC94F6D))
    static let ava = SocialPerson(name: "Ava Kim", color: Color(hex: 0x3A9BB5))

    static let birds = SocialSong(title: "Birds of a Feather", artist: "Billie Eilish", colors: [Color(hex: 0x1D4E89), Color(hex: 0x9CC3E6)])
    static let notLikeUs = SocialSong(title: "Not Like Us", artist: "Kendrick Lamar", colors: [Color(hex: 0xECECEC), Color(hex: 0x111111)])
    static let saturn = SocialSong(title: "Saturn", artist: "SZA", colors: [Color(hex: 0x20223A), Color(hex: 0xD9A441)])
    static let tooSweet = SocialSong(title: "Too Sweet", artist: "Hozier", colors: [Color(hex: 0x4F7434), Color(hex: 0xE9E2C9)])
    static let goodLuck = SocialSong(title: "Good Luck, Babe!", artist: "Chappell Roan", colors: [Color(hex: 0xE86A92), Color(hex: 0xFFF3D6)])
    static let espresso = SocialSong(title: "Espresso", artist: "Sabrina Carpenter", colors: [Color(hex: 0xC58F5B), Color(hex: 0x3B2414)])
    static let sos = SocialSong(title: "SOS Deluxe: Lana", artist: "SZA", colors: [Color(hex: 0x20223A), Color(hex: 0xD9A441)])

    static let notes = [
        SocialNote(person: priya, song: goodLuck, time: "Now"),
        SocialNote(person: maya, song: birds, time: "2m"),
        SocialNote(person: jordan, song: notLikeUs, time: "14m"),
        SocialNote(person: sam, song: saturn, time: "1h"),
        SocialNote(person: leo, song: espresso, time: "2h"),
        SocialNote(person: ava, song: tooSweet, time: "3h"),
    ]

    static let chats = [
        SocialChatSummary(person: priya, preview: "told you", time: "now"),
        SocialChatSummary(person: maya, preview: "the bridge on this one", time: "2m"),
        SocialChatSummary(person: leo, preview: "You: that chorus though", time: "1h"),
        SocialChatSummary(person: ava, preview: "see you Friday", time: "3h"),
        SocialChatSummary(person: sam, preview: "You: Saturn on repeat", time: "Sun"),
        SocialChatSummary(person: jordan, preview: "no skips on this album", time: "Sat"),
    ]

    static var unread: Int { reactionDays.reduce(1) { $0 + $1.reactions.count } }

    static let recap = SocialRecap(days: "Sunday · Nov 23–29", song: sos)

    static let reactionDays = [
        SocialReactionDay(title: "Today", reactions: [
            SocialReaction(person: jordan, song: notLikeUs, stamp: .no, time: "now"),
            SocialReaction(person: maya, song: birds, stamp: .emoji("🧠⚡"), time: "1h"),
            SocialReaction(person: sam, song: saturn, stamp: .emoji("🔥"), time: "3h"),
        ]),
        SocialReactionDay(title: "This week", reactions: [
            SocialReaction(person: priya, song: goodLuck, stamp: .emoji("😭"), time: "Sun"),
            SocialReaction(person: leo, song: espresso, stamp: .emoji("💀"), time: "Sat"),
        ]),
    ]
}

struct SocialAvatar: View {
    let person: SocialPerson
    let side: CGFloat

    var body: some View {
        Circle()
            .fill(person.color.gradient)
            .frame(width: side, height: side)
            .overlay(
                Text(String(person.name.prefix(1)))
                    .font((side > 40 ? Font.title2 : Font.footnote).weight(.semibold))
                    .foregroundStyle(.white)
            )
            .circleArtworkOutline()
    }
}

struct SocialCover: View {
    let song: SocialSong
    let side: CGFloat

    var body: some View {
        let corner = TileGrid.corner(side)
        RoundedRectangle(cornerRadius: corner)
            .fill(LinearGradient(colors: song.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: side, height: side)
            .artworkOutline(size: side, cornerRadius: corner)
    }
}

struct SocialStampView: View {
    let stamp: SocialStamp
    let font: Font

    var body: some View {
        switch stamp {
        case .no:
            Text("NO")
                .font(font.weight(.black))
                .foregroundStyle(.white)
                .shadow(color: .red, radius: 0, y: 2)
                .rotationEffect(.degrees(-8))
        case .emoji(let text):
            Text(text)
                .font(font)
                .shadow(color: .black.opacity(0.5), radius: 3, y: 2)
        }
    }
}
#endif
