#if DEBUG
import SwiftUI

enum SocialReference {
    static let stills = URL(string: "https://claude.ai/artifact/BsuAzWLUJMfyzjkcfpo29Z")
    static let decisions = "docs/social-decisions.md"
}

extension ProfileColor {
    var color: Color {
        switch self {
        case .red: .red
        case .orange: .orange
        case .yellow: .yellow
        case .green: .green
        case .mint: .mint
        case .teal: .teal
        case .cyan: .cyan
        case .blue: .blue
        case .indigo: .indigo
        case .purple: .purple
        case .pink: .pink
        case .gray: .gray
        }
    }
}

struct SocialPerson: Identifiable, Hashable {
    let name: String
    let color: Color
    var live: SocialFriends.Person? = nil
    var avatarPath: String? = nil
    var id: String { live?.id ?? name }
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

enum SocialStamp {
    static let picks: [String] = ["🚫", "🤯", "🍔", "🔥", "😭", "🫡", "💀", "🤝"]
}

struct SocialReaction: Identifiable, Hashable {
    let person: SocialPerson
    let song: SocialSong
    let stamp: String
    let time: String
    var id: String { person.id + song.id }
}

struct SocialReactionDay: Identifiable {
    let title: String
    let reactions: [SocialReaction]
    var id: String { title }
}

struct SocialRecapTrack {
    let song: SocialSong
    let plays: Int
}

struct SocialRecapArtist {
    let name: String
    let tracks: Int
}

struct SocialSign {
    let emoji: String
    let title: String
    let detail: String
}

struct SocialRecap {
    let days: String
    let song: SocialSong
    var plays = 41
    var time = "2 h 18 min"
    var tracks: [SocialRecapTrack] = []
    var artists: [SocialRecapArtist] = []
    var sign = SocialSign(emoji: "🦉", title: "Night Owl", detail: "62% of your listening was after 11 PM")
    var weekStarted = Calendar.current.date(byAdding: .day, value: -7,
                                            to: Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()) ?? Date()

    var card: WeeklyRecapCard { WeeklyRecapCard.of(started: weekStarted, now: Date()) }
}

@MainActor
enum SocialPlay {
    static func play(_ song: SocialSong) {
        if let item = SocialSongFinder.ready(song.asked) {
            StartPlayback.song(item)
            return
        }
        StartPlayback.found(title: song.title, artist: song.artist) { await SocialSongFinder.item(for: song.asked) }
    }

    static func warm(_ songs: [SocialSong]) async {
        await SocialSongFinder.warm(songs.map(\.asked))
    }

    static func item(for song: SocialSong) async -> MediaItem? {
        await SocialSongFinder.item(for: song.asked)
    }

    static func play(_ item: MediaItem) {
        StartPlayback.song(item)
    }
}

extension SocialSong {
    var asked: ImportedSong { ImportedSong(title: title, artist: artist) }
}

struct SocialProfile {
    let person: SocialPerson
    let knownFor: String
    let shared: [SocialPerson]
    let sharedMore: Int
    let favorites: [SocialSong]
    let isFriend: Bool
    var liveID: String? = nil
    var opensSchool = true
}

extension SocialSong {
    init(_ song: SocialFriends.Song) {
        let palette = SocialSample.pickable
        let index = song.title.unicodeScalars.reduce(0) { $0 + Int($1.value) } % max(palette.count, 1)
        self.init(title: song.title, artist: song.artist, colors: palette.isEmpty ? [.gray] : palette[index].colors)
    }

    var backend: SocialFriends.Song { SocialFriends.Song(title: title, artist: artist) }
}

extension SocialProfile {
    init(live person: SocialFriends.Person) {
        self.init(person: SocialPerson(name: person.name, color: ProfileColor.of(person.id).color, avatarPath: person.avatarPath),
                  knownFor: person.displayName != nil ? person.handle.map { "@\($0)" } ?? "" : "",
                  shared: [], sharedMore: 0,
                  favorites: (person.favorites ?? []).map(SocialSong.init),
                  isFriend: false, liveID: person.id, opensSchool: false)
    }
}

struct SocialChartSong: Identifiable {
    let song: SocialSong
    let move: Int?
    let listeners: [SocialPerson]
    let plays: Int
    var id: String { song.id }
}

struct SocialListener: Identifiable {
    let person: SocialPerson
    let plays: Int
    let time: String
    let songs: [SocialSong]
    var id: String { person.id }
}

struct SocialSchoolArtist: Identifiable {
    let name: String
    let listeners: [SocialListener]
    var id: String { name }
}

enum SocialSample {
    static let me = SocialPerson(name: "Alex Rivera", color: ProfileColor.of("Alex Rivera").color)
    static let myFriends = 48
    static let nora = SocialPerson(name: "Nora Diaz", color: ProfileColor.of("Nora Diaz").color)
    static let eli = SocialPerson(name: "Eli Brooks", color: ProfileColor.of("Eli Brooks").color)
    static let friends: Set<SocialPerson> = [maya, jordan, priya, sam, leo, ava]
    static let school = "Westview High"
    static let schools = ["Westview High", "Lincoln High", "Oak Park High"]
    static let defaultFavorites = [espresso, saturn, tooSweet, birds]
    static var pickable: [SocialSong] { [espresso, saturn, tooSweet, birds, goodLuck, notLikeUs, sos, hotToGo, pinkPony, femininomenon] }
    static let schoolSize = 212
    static let week = "Nov 23"
    static let hotToGo = SocialSong(title: "HOT TO GO!", artist: "Chappell Roan", colors: [Color(hex: 0xC2272D), Color(hex: 0xFFD23F)])
    static let pinkPony = SocialSong(title: "Pink Pony Club", artist: "Chappell Roan", colors: [Color(hex: 0xE86A92), Color(hex: 0x2A1530)])
    static let femininomenon = SocialSong(title: "Femininomenon", artist: "Chappell Roan", colors: [Color(hex: 0x6B2A7A), Color(hex: 0xE8B6E0)])

    static func profile(_ person: SocialPerson) -> SocialProfile {
        let listened = notes.first { $0.person == person }?.song ?? espresso
        let artist = artists.first { $0.listeners.first?.person == person }?.name ?? listened.artist
        return SocialProfile(person: person, knownFor: "\(school) · #1 \(artist) listener",
                             shared: [maya, priya].filter { $0 != person }, sharedMore: 2,
                             favorites: defaultFavorites,
                             isFriend: friends.contains(person))
    }

    static let top50 = [
        SocialChartSong(song: goodLuck, move: 2, listeners: [maya, priya, ava], plays: 61),
        SocialChartSong(song: notLikeUs, move: 0, listeners: [jordan, sam], plays: 48),
        SocialChartSong(song: espresso, move: 4, listeners: [leo, maya], plays: 40),
        SocialChartSong(song: birds, move: -1, listeners: [maya, ava], plays: 37),
        SocialChartSong(song: saturn, move: nil, listeners: [sam], plays: 29),
        SocialChartSong(song: tooSweet, move: -3, listeners: [ava, priya], plays: 24),
        SocialChartSong(song: hotToGo, move: 1, listeners: [priya], plays: 19),
    ]

    static let artists = [
        SocialSchoolArtist(name: "Chappell Roan", listeners: [
            SocialListener(person: maya, plays: 311, time: "14 h 02 min", songs: [goodLuck, hotToGo, pinkPony]),
            SocialListener(person: priya, plays: 208, time: "9 h 40 min", songs: [pinkPony, goodLuck]),
            SocialListener(person: ava, plays: 96, time: "4 h 15 min", songs: [femininomenon, hotToGo]),
            SocialListener(person: sam, plays: 41, time: "1 h 52 min", songs: [goodLuck]),
        ]),
        SocialSchoolArtist(name: "Kendrick Lamar", listeners: [
            SocialListener(person: jordan, plays: 244, time: "11 h 20 min", songs: [notLikeUs]),
        ]),
        SocialSchoolArtist(name: "Sabrina Carpenter", listeners: [
            SocialListener(person: nora, plays: 198, time: "8 h 05 min", songs: [espresso]),
        ]),
        SocialSchoolArtist(name: "SZA", listeners: [
            SocialListener(person: eli, plays: 120, time: "5 h 30 min", songs: [saturn, sos]),
        ]),
    ]

    static let maya = SocialPerson(name: "Maya Chen", color: ProfileColor.of("Maya Chen").color)
    static let jordan = SocialPerson(name: "Jordan Reyes", color: ProfileColor.of("Jordan Reyes").color)
    static let priya = SocialPerson(name: "Priya Patel", color: ProfileColor.of("Priya Patel").color)
    static let sam = SocialPerson(name: "Sam Okafor", color: ProfileColor.of("Sam Okafor").color)
    static let leo = SocialPerson(name: "Leo Martins", color: ProfileColor.of("Leo Martins").color)
    static let ava = SocialPerson(name: "Ava Kim", color: ProfileColor.of("Ava Kim").color)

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

    static let recap = SocialRecap(
        days: "Sunday · Nov 23–29", song: sos,
        tracks: [SocialRecapTrack(song: saturn, plays: 23), SocialRecapTrack(song: goodLuck, plays: 19), SocialRecapTrack(song: birds, plays: 14)],
        artists: [SocialRecapArtist(name: "Chappell Roan", tracks: 52), SocialRecapArtist(name: "SZA", tracks: 38),
                  SocialRecapArtist(name: "Kendrick Lamar", tracks: 27), SocialRecapArtist(name: "Billie Eilish", tracks: 19),
                  SocialRecapArtist(name: "Sabrina Carpenter", tracks: 12)])

    static let reactionDays = [
        SocialReactionDay(title: "Today", reactions: [
            SocialReaction(person: jordan, song: notLikeUs, stamp: "🚫", time: "now"),
            SocialReaction(person: maya, song: birds, stamp: "🤯", time: "1h"),
            SocialReaction(person: sam, song: saturn, stamp: "🔥", time: "3h"),
        ]),
        SocialReactionDay(title: "This week", reactions: [
            SocialReaction(person: priya, song: goodLuck, stamp: "😭", time: "Sun"),
            SocialReaction(person: leo, song: espresso, stamp: "💀", time: "Sat"),
        ]),
    ]
}

struct SocialAvatar: View {
    let person: SocialPerson
    let side: CGFloat
    var fit: PictureFit = .person

    var body: some View {
        AvatarImage(path: person.avatarPath, side: side, fit: fit) {
            InitialPicture(name: person.name, fill: person.color.gradient, side: side, fit: fit)
        }
    }
}

struct SocialCover: View {
    let song: SocialSong
    let side: CGFloat
    var fit: PictureFit = .alone

    var body: some View {
        Rectangle()
            .fill(LinearGradient(colors: song.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .picture(side, fit)
            .songLoading(title: song.title, artist: song.artist)
    }
}

struct SocialStampView: View {
    let stamp: String
    let font: Font

    var body: some View {
        Text(stamp)
            .font(font)
            .shadow(color: .black.opacity(0.5), radius: 3, y: 2)
    }
}
#endif
