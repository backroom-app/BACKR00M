#if DEBUG
import SwiftUI

struct SocialPerson: Identifiable, Hashable {
    let name: String
    let colors: [Color]
    var id: String { name }
}

struct SocialSong: Hashable {
    let title: String
    let artist: String
    let album: String
    let colors: [Color]
}

enum SocialArt: Hashable {
    case person(SocialPerson)
    case cover([Color])
    case mosaic([[Color]])

    var isRound: Bool {
        if case .person = self { return true }
        return false
    }
}

struct SocialComment: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let text: String
}

struct SocialItem: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let art: SocialArt
    var person: SocialPerson?
    var song: SocialSong?
    var note: String?
    var playable = true
    var comments: [SocialComment] = []
}

enum SocialSample {
    static let maya = SocialPerson(name: "Maya", colors: [.orange, .yellow])
    static let jordan = SocialPerson(name: "Jordan", colors: [.cyan, .blue])
    static let rico = SocialPerson(name: "Rico", colors: [.green, .mint])
    static let sam = SocialPerson(name: "Sam", colors: [.pink, .orange])
    static let lena = SocialPerson(name: "Lena", colors: [.purple, .indigo])

    static let neonExit = SocialSong(title: "Neon Exit", artist: "Lumen", album: "After Hours Club", colors: [.pink, .purple])
    static let floridaStatic = SocialSong(title: "Florida Static", artist: "Coastline Club", album: "Florida Static (Deluxe)", colors: [.blue, .cyan])
    static let ladder = SocialSong(title: "Ladder to the Sky", artist: "Nightline", album: "Upward", colors: [.gray, .indigo])
    static let goldenHour = SocialSong(title: "Golden Hour Drive (Live)", artist: "Sunday Static", album: "Live at the Pier", colors: [.red, .orange])
    static let paperPlanes = SocialSong(title: "Paper Planes at Dawn", artist: "Velvet Room", album: "Morning Tapes", colors: [.teal, .green])

    static let listening: [SocialItem] = [
        SocialItem(id: "now.sam", title: "Sam", subtitle: goldenHour.title, art: .person(sam), person: sam, song: goldenHour,
                   playable: false, comments: [
                       SocialComment(name: "Jordan", text: "this live version > the album one"),
                       SocialComment(name: "Lena", text: "the crowd at 2:10 😭"),
                   ]),
        SocialItem(id: "now.maya", title: "Maya", subtitle: neonExit.title, art: .person(maya), person: maya, song: neonExit),
        SocialItem(id: "now.jordan", title: "Jordan", subtitle: floridaStatic.title, art: .person(jordan), person: jordan, song: floridaStatic),
        SocialItem(id: "now.lena", title: "Lena", subtitle: paperPlanes.title, art: .person(lena), person: lena, song: paperPlanes, playable: false),
    ]

    static let inbox: [SocialItem] = [
        SocialItem(id: "in.lena", title: neonExit.title, subtitle: "From Lena", art: .cover(neonExit.colors), person: lena, song: neonExit,
                   note: "this is the one from the car", comments: [
                       SocialComment(name: "Rico", text: "the bridge on this one 😭"),
                       SocialComment(name: "Maya", text: "played it 3 times already"),
                   ]),
        SocialItem(id: "in.jordan", title: floridaStatic.title, subtitle: "From Jordan", art: .cover(floridaStatic.colors), person: jordan, song: floridaStatic),
        SocialItem(id: "in.rico", title: "Night Shift", subtitle: "From Rico", art: .mosaic([ladder.colors, neonExit.colors, goldenHour.colors]), person: rico),
    ]

    static let activity: [SocialItem] = [
        SocialItem(id: "act.jordan", title: floridaStatic.album, subtitle: "Jordan added 6 songs", art: .cover(floridaStatic.colors), person: jordan, song: floridaStatic),
        SocialItem(id: "act.rico", title: "Night Shift", subtitle: "Rico made a playlist", art: .mosaic([ladder.colors, neonExit.colors, goldenHour.colors]), person: rico),
        SocialItem(id: "act.maya", title: neonExit.title, subtitle: "Maya's on repeat", art: .cover(neonExit.colors), person: maya, song: neonExit),
    ]

    static let communities: [SocialItem] = [
        SocialItem(id: "room.drives", title: "Late Night Drives", subtitle: "38 listening", art: .mosaic([ladder.colors, neonExit.colors, floridaStatic.colors])),
        SocialItem(id: "room.lumen", title: "Lumen", subtitle: "21 listening", art: .person(SocialPerson(name: "Lumen", colors: neonExit.colors))),
        SocialItem(id: "room.nightline", title: "Nightline", subtitle: "9 listening", art: .person(SocialPerson(name: "Nightline", colors: ladder.colors))),
    ]

    static let chat: [(fromMe: Bool, text: String)] = [
        (false, "this is the one from the car"),
        (true, "NO WAY you found it"),
        (false, "deluxe has a longer outro too"),
    ]
}

struct SocialArtView: View {
    let art: SocialArt
    let side: CGFloat

    var body: some View {
        switch art {
        case .person(let person):
            Circle()
                .fill(gradient(person.colors))
                .frame(width: side, height: side)
                .overlay(Text(String(person.name.prefix(1))).font(.title.weight(.semibold)).foregroundStyle(.white))
                .circleArtworkOutline()
        case .cover(let colors):
            RoundedRectangle(cornerRadius: TileGrid.corner(side))
                .fill(gradient(colors))
                .frame(width: side, height: side)
                .artworkOutline(size: side, cornerRadius: TileGrid.corner(side))
        case .mosaic(let covers):
            HStack(spacing: 0) {
                Rectangle().fill(gradient(covers[0]))
                VStack(spacing: 0) {
                    Rectangle().fill(gradient(covers[1 % covers.count]))
                    Rectangle().fill(gradient(covers[2 % covers.count]))
                }
            }
            .frame(width: side, height: side)
            .clipShape(RoundedRectangle(cornerRadius: TileGrid.corner(side)))
            .artworkOutline(size: side, cornerRadius: TileGrid.corner(side))
        }
    }

    private func gradient(_ colors: [Color]) -> LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
#endif
