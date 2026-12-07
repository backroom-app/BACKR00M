import Foundation

enum SearchProviderID: String, Hashable, Sendable, Codable {
    case itunes
    case deezer
}

struct OnlineAlbum: Identifiable, Hashable, Sendable {
    let provider: SearchProviderID
    let albumID: String
    let title: String
    let artistName: String
    let artworkURL: URL?
    let trackCount: Int?
    let year: Int?
    var isExplicit: Bool = false
    var collectionType: String? = nil
    var artistID: String? = nil
    var versions: [OnlineAlbum]? = nil

    var id: String { "album.\(provider.rawValue):\(albumID)" }
}

enum Old {
    static func loadedAlbum(of song: MediaItem, in albums: [OnlineAlbum]) -> OnlineAlbum? {
        guard let albumTitle = song.albumTitle, !albumTitle.isEmpty else { return nil }
        let key = CatalogMerge.matchKey(title: albumTitle, artist: song.artistName)
        return albums.first {
            CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key
        }
    }

    static func group(storeID id: String, title: String, in albums: [OnlineAlbum]) -> OnlineAlbum? {
        let edition = AlbumEditionKey.key(title)
        return albums.first { row in
            (row.versions ?? [row]).contains { $0.provider == .itunes && $0.albumID == id }
        } ?? albums.first { !edition.isEmpty && AlbumEditionKey.key($0.title) == edition }
    }

    static func isSingle(_ album: OnlineAlbum) -> Bool {
        album.collectionType?.lowercased() == "single"
    }

    static func drawn(_ albums: [OnlineAlbum], page: AppleArtistPage?) -> [OnlineAlbum] {
        let albumCards = page?.cards(for: "Albums") ?? []
        let singleCards = page?.cards(for: "Singles & EPs") ?? []
        let fullLengths = albums.filter { !isSingle($0) }
        let singlesEPs = albums.filter(isSingle)
        return (albumCards.isEmpty ? fullLengths : []) + (singleCards.isEmpty ? singlesEPs : [])
    }
}

struct Dice {
    var state: UInt64

    mutating func next() -> Int {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int(truncatingIfNeeded: state >> 33)
    }

    mutating func pick<T>(_ list: [T]) -> T { list[next() % list.count] }
    mutating func chance(_ percent: Int) -> Bool { next() % 100 < percent }
}

let titles = ["Views", "Views (Deluxe)", "VIEWS", "Scorpion", "Scorpion (Deluxe Edition)", "Take Care",
              "Take Care (Live)", "Nothing Was the Same - Deluxe", "Honestly, Nevermind", "Her Loss",
              "Café ☕️ Sessions", "Thank U, Next", "Positions (Expanded Edition)", "Positions", "Mixed (Part 2)",
              "eternal sunshine", "eternal sunshine (slightly deluxe)", "(Deluxe)", ""]
let artists = ["Drake", "drake", "Drake & 21 Savage", "Ariana Grande", "The Weeknd", "Drake, Future", ""]
let types: [String?] = [nil, "Album", "Single", "single", "Compilation", "SINGLE"]

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

func makeAlbum(_ dice: inout Dice) -> OnlineAlbum {
    var album = OnlineAlbum(provider: dice.chance(85) ? .itunes : .deezer, albumID: String(100 + dice.next() % 25),
                            title: dice.pick(titles), artistName: dice.pick(artists), artworkURL: nil,
                            trackCount: nil, year: nil, isExplicit: dice.chance(30), collectionType: dice.pick(types))
    if dice.chance(30) {
        var list = [album]
        for _ in 0..<(1 + dice.next() % 3) {
            list.append(OnlineAlbum(provider: dice.chance(80) ? .itunes : .deezer, albumID: String(100 + dice.next() % 25),
                                    title: dice.pick(titles), artistName: album.artistName, artworkURL: nil,
                                    trackCount: nil, year: nil))
        }
        album.versions = list
    }
    return album
}

func makeSong(_ dice: inout Dice, _ index: Int) -> MediaItem {
    let album: String? = dice.chance(80) ? dice.pick(titles) : nil
    return MediaItem(id: "song\(index)", title: "Song \(index)", artistName: dice.pick(artists), albumTitle: album,
                     albumArtistName: nil, duration: 180, artworkURL: nil,
                     source: .moduleTrack(moduleID: "m", trackID: String(index)))
}

func makePage(_ dice: inout Dice) -> AppleArtistPage? {
    guard dice.chance(80) else { return nil }
    var page = AppleArtistPage()
    let card = ApplePageCard(title: dice.pick(titles))
    for heading in ["Albums", "albums", "Singles & EPs", "SINGLES & EPS", "Top Songs", "Appears On"] where dice.chance(35) {
        page.shelves.append(ApplePageShelf(heading: heading, cards: dice.chance(85) ? [card] : []))
    }
    return page
}

var dice = Dice(state: 0x5eed)
var songHits = 0
var groupHits = 0
for round in 0..<400 {
    let albums = (0..<(dice.next() % 40)).map { _ in makeAlbum(&dice) }
    let index = ArtistAlbumIndex(albums)
    check(index.albums == albums, "round \(round): the index keeps the albums it was built from")
    for n in 0..<12 {
        let song = makeSong(&dice, n)
        let found = Old.loadedAlbum(of: song, in: albums)
        if found != nil { songHits += 1 }
        check(index.album(of: song) == found, "round \(round): song \(n) finds a different album")
    }
    for _ in 0..<12 {
        let id = String(100 + dice.next() % 30)
        let title = dice.pick(titles)
        let found = Old.group(storeID: id, title: title, in: albums)
        if found != nil { groupHits += 1 }
        check(index.group(storeID: id, title: title) == found, "round \(round): card \(id) \(title) finds a different group")
    }
    let page = makePage(&dice)
    check(Set(ArtistAlbumIndex.drawn(albums, page: page)) == Set(Old.drawn(albums, page: page)),
          "round \(round): the covers warmed differ from the rails drawn")
    for album in albums {
        check(ArtistAlbumIndex.isSingle(album) == Old.isSingle(album), "round \(round): single test differs")
    }
}

let shelf = ApplePageShelf(heading: "Albums", cards: [ApplePageCard(title: "Views")])
let singles = ApplePageShelf(heading: "Singles & EPs", cards: [ApplePageCard(title: "Hotline Bling")])
let full = OnlineAlbum(provider: .itunes, albumID: "1", title: "Views", artistName: "Drake", artworkURL: nil,
                       trackCount: nil, year: nil, collectionType: "Album")
let single = OnlineAlbum(provider: .itunes, albumID: "2", title: "Hotline Bling", artistName: "Drake", artworkURL: nil,
                         trackCount: nil, year: nil, collectionType: "Single")
check(ArtistAlbumIndex.drawn([full, single], page: nil) == [full, single], "with no page every iTunes cover is warmed")
check(ArtistAlbumIndex.drawn([full, single], page: AppleArtistPage(shelves: [shelf])) == [single],
      "the page's Albums shelf replaces the iTunes albums, singles still warmed")
check(ArtistAlbumIndex.drawn([full, single], page: AppleArtistPage(shelves: [shelf, singles])).isEmpty,
      "both page shelves replace every iTunes cover")
check(songHits > 500 && groupHits > 1000, "the varied inputs find albums often enough to mean something (\(songHits), \(groupHits))")
check(ArtistAlbumIndex([]).album(of: makeSong(&dice, 0)) == nil, "an empty list finds nothing")

if failures > 0 { exit(1) }
print("artist-albums ok")
