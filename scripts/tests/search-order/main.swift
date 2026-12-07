import Foundation

enum SearchProviderID: String, Hashable, Sendable, Codable {
    case itunes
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

    var id: String { "album.\(provider.rawValue):\(albumID)" }
}

extension MediaItem {
    var appleStoreID: String? {
        guard case .catalogTrack(let provider, let trackID, _) = source,
              provider == SearchProviderID.itunes.rawValue else { return nil }
        return trackID
    }
}

extension CatalogMerge {
    static func matchKey(_ item: MediaItem) -> String {
        matchKey(title: item.title, artist: item.artistName)
    }

    static func matchKey(_ album: OnlineAlbum) -> String {
        matchKey(title: album.title, artist: album.artistName)
    }
}

extension SearchService {
    static func rankedAlbum(_ item: AppleSearchRanking.CatalogItem) -> OnlineAlbum {
        OnlineAlbum(provider: .itunes, albumID: item.id, title: item.title, artistName: item.subtitle,
                    artworkURL: item.artworkURL, trackCount: nil, year: nil, isExplicit: item.isExplicit)
    }
}

enum Old {
    static func position(_ order: AppleSearchRanking.Order, appleID: String?, key: String) -> Int? {
        let byID = appleID.flatMap { order.appleIDs.firstIndex(of: $0) }
        let byKey = order.keys.firstIndex(of: key)
        switch (byID, byKey) {
        case let (id?, key?): return min(id, key)
        case let (id?, nil): return id
        case let (nil, key?): return key
        case (nil, nil): return nil
        }
    }

    static func variantKey(_ song: MediaItem) -> String {
        var t = song.title.lowercased()
        t = t.replacingOccurrences(of: #"\s*[\(\[][^\)\]]*[\)\]]"#, with: "", options: .regularExpression)
        if let dash = t.range(of: " - ") { t = String(t[..<dash.lowerBound]) }
        return t.trimmingCharacters(in: .whitespaces) + "|" + song.artistName.lowercased()
    }

    static let variantWords = CatalogMerge.otherVersionWords.union(["edit"]).sorted()

    static func isVariant(_ song: MediaItem) -> Bool {
        song.title.range(of: #"(?i)[\(\[\-][^\)\]]*\b("# + variantWords.joined(separator: "|") + #")\b"#,
                         options: .regularExpression) != nil
    }

    static func versionWords(in text: String) -> Set<String> {
        Set(variantWords.filter {
            text.range(of: #"(?i)\b"# + $0 + #"\b"#, options: .regularExpression) != nil
        })
    }

    static func demoteVariants(_ songs: [MediaItem], query: String = "", spotifyOrdered: Bool = false) -> [MediaItem] {
        guard !spotifyOrdered else { return songs }
        let asked = versionWords(in: query)
        if !asked.isEmpty {
            let wanted = { (s: MediaItem) in isVariant(s) && !versionWords(in: s.title).isDisjoint(with: asked) }
            return songs.filter(wanted) + songs.filter { !wanted($0) }
        }
        let plain = Set(songs.filter { !isVariant($0) }.map(variantKey))
        let demote = { (s: MediaItem) in isVariant(s) && plain.contains(variantKey(s)) }
        return songs.filter { !demote($0) } + songs.filter(demote)
    }

    static func buildRows(ranked: [AppleSearchRanking.CatalogItem], songs: [MediaItem], albums: [OnlineAlbum],
                          query: String = "") -> [SearchService.SearchRow] {
        var songsByStore: [String: MediaItem] = [:]
        var songsByKey: [String: MediaItem] = [:]
        for song in songs {
            if let store = song.appleStoreID { songsByStore[store] = song }
            songsByKey[CatalogMerge.matchKey(song)] = song
        }
        var albumsByID: [String: OnlineAlbum] = [:]
        var albumsByKey: [String: OnlineAlbum] = [:]
        for album in albums {
            albumsByID[album.albumID] = album
            albumsByKey[CatalogMerge.matchKey(album)] = album
        }
        var rows: [SearchService.SearchRow] = []
        var usedSongs = Set<String>()
        var usedAlbums = Set<String>()
        for item in ranked {
            switch item.kind {
            case "song":
                guard var song = songsByStore[item.id] ?? songsByKey[item.key] else { continue }
                if isVariant(song), versionWords(in: query).isEmpty, let twin = songs.first(where: {
                    !isVariant($0) && variantKey($0) == variantKey(song) && !usedSongs.contains($0.id)
                }) { song = twin }
                guard usedSongs.insert(song.id).inserted else { continue }
                rows.append(.song(song))
            case "album":
                let byKey = albumsByKey[item.key]
                let album: OnlineAlbum
                if let byID = albumsByID[item.id] {
                    album = byID
                } else if let byKey, byKey.isExplicit || !item.isExplicit {
                    album = byKey
                } else {
                    album = SearchService.rankedAlbum(item)
                    if let byKey { usedAlbums.insert(byKey.id) }
                }
                guard usedAlbums.insert(album.id).inserted else { continue }
                var resolved = album
                if item.isExplicit { resolved.isExplicit = true }
                rows.append(.album(resolved))
            default:
                rows.append(.ranked(item))
            }
        }
        for song in songs where !usedSongs.contains(song.id) { rows.append(.song(song)) }
        for album in albums where !usedAlbums.contains(album.id) { rows.append(.album(album)) }
        return rows
    }

    static func rank(_ rows: [MediaItem], query: String, ranking: AppleSearchRanking.Order) -> [MediaItem] {
        guard !ranking.isEmpty, rows.count > 1 else { return rows }
        return rows.enumerated().sorted { lhs, rhs in
            let left = position(ranking, appleID: lhs.element.appleStoreID, key: CatalogMerge.matchKey(lhs.element))
            let right = position(ranking, appleID: rhs.element.appleStoreID, key: CatalogMerge.matchKey(rhs.element))
            switch (left, right) {
            case let (l?, r?):
                if l != r { return l < r }
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                break
            }
            let leftScore = SearchRelevance.score(lhs.element, query: query)
            let rightScore = SearchRelevance.score(rhs.element, query: query)
            if leftScore != rightScore { return leftScore > rightScore }
            return lhs.offset < rhs.offset
        }.map(\.element)
    }

    static func albumForSong(_ song: MediaItem, albums: [OnlineAlbum]) -> OnlineAlbum? {
        guard let albumTitle = song.albumTitle, !albumTitle.isEmpty else { return nil }
        let key = CatalogMerge.matchKey(title: albumTitle, artist: song.artistName)
        return albums.first { CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key }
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

let bases = ["Nights", "Song", "Layla", "Live Forever", "Blue", "Edit Me", "Mixed Feelings"]
let endings = ["", "", "", " (Remix)", " (Live)", " - Live at Wembley", " (Part 2)", " (Sped Up)", " [Acoustic]",
               " (feat. X)", " (Remastered)", " - Edit", " (Unplugged)", " - 2011 Remaster"]
let artists = ["Frank Ocean", "Eric Clapton", "A & B", "Someone", "frank ocean"]
let albumNames = ["Blonde", "Unplugged", "Nights", "Layla", "Blue (Deluxe)"]
let queries = ["", "nights", "nights remix", "live", "layla unplugged", "song part", "blue", "edit", "frank"]

func makeSong(_ dice: inout Dice, _ index: Int) -> MediaItem {
    let title = dice.pick(bases) + dice.pick(endings)
    let artist = dice.pick(artists)
    let album: String? = dice.chance(70) ? dice.pick(albumNames) : nil
    let source: TrackSource = dice.chance(75)
        ? .catalogTrack(provider: "itunes", trackID: String(100 + dice.next() % 30), streamURL: URL(string: "https://x.example/a.m4a")!)
        : .moduleTrack(moduleID: "m", trackID: String(index))
    return MediaItem(id: "song\(index)", title: title, artistName: artist, albumTitle: album, albumArtistName: nil,
                     duration: 180, artworkURL: nil, source: source)
}

func makeAlbum(_ dice: inout Dice, _ index: Int) -> OnlineAlbum {
    OnlineAlbum(provider: .itunes, albumID: String(200 + dice.next() % 12), title: dice.pick(albumNames),
                artistName: dice.pick(artists), artworkURL: nil, trackCount: nil, year: nil, isExplicit: dice.chance(30))
}

func makeRanked(_ dice: inout Dice, songs: [MediaItem], albums: [OnlineAlbum]) -> [AppleSearchRanking.CatalogItem] {
    var out: [AppleSearchRanking.CatalogItem] = []
    for _ in 0..<(dice.next() % 14) {
        switch dice.next() % 4 {
        case 0, 1:
            let song = songs.isEmpty ? nil : dice.pick(songs)
            let title = song?.title ?? dice.pick(bases)
            let artist = song?.artistName ?? dice.pick(artists)
            out.append(AppleSearchRanking.CatalogItem(kind: "song", id: song?.appleStoreID ?? String(100 + dice.next() % 30),
                                                      title: title, subtitle: artist, artworkURL: nil, url: nil,
                                                      key: CatalogMerge.matchKey(title: title, artist: artist),
                                                      isExplicit: dice.chance(20)))
        case 2:
            let album = albums.isEmpty ? nil : dice.pick(albums)
            let title = album?.title ?? dice.pick(albumNames)
            let artist = album?.artistName ?? dice.pick(artists)
            let id = dice.chance(50) ? (album?.albumID ?? "999") : String(300 + dice.next() % 5)
            out.append(AppleSearchRanking.CatalogItem(kind: "album", id: id, title: title, subtitle: artist,
                                                      artworkURL: nil, url: nil,
                                                      key: CatalogMerge.matchKey(title: title, artist: artist),
                                                      isExplicit: dice.chance(40)))
        default:
            out.append(AppleSearchRanking.CatalogItem(kind: "artist", id: String(dice.next() % 5), title: dice.pick(artists),
                                                      subtitle: "Artist", artworkURL: nil, url: nil, key: "k",
                                                      isExplicit: false))
        }
    }
    return out
}

func makeOrder(_ dice: inout Dice, songs: [MediaItem]) -> AppleSearchRanking.Order {
    if dice.chance(10) { return AppleSearchRanking.Order() }
    var ids: [String] = []
    var keys: [String] = []
    for _ in 0..<(dice.next() % 12) {
        if let song = songs.isEmpty ? nil : dice.pick(songs) {
            if let id = song.appleStoreID, dice.chance(70) { ids.append(id) }
            keys.append(dice.chance(80) ? CatalogMerge.matchKey(song) : "x|\(dice.next() % 4)")
        }
    }
    var order = AppleSearchRanking.Order(appleIDs: ids, keys: keys)
    if dice.chance(20) { order = order.preferring(keys.reversed()) }
    return order
}

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

var dice = Dice(state: 42)
var mismatches: [String: Int] = [:]
for round in 0..<400 {
    let songs = (0..<(dice.next() % 40)).map { makeSong(&dice, round * 100 + $0) }
    let albums = (0..<(dice.next() % 10)).map { makeAlbum(&dice, $0) }
    let ranked = makeRanked(&dice, songs: songs, albums: albums)
    let order = makeOrder(&dice, songs: songs)
    let query = dice.pick(queries)
    let spotify = dice.chance(15)

    for song in songs {
        if SearchService.isVariant(song) != Old.isVariant(song) { mismatches["isVariant", default: 0] += 1 }
        if SearchService.variantKey(song) != Old.variantKey(song) { mismatches["variantKey", default: 0] += 1 }
        if order.positions.position(appleID: song.appleStoreID, key: CatalogMerge.matchKey(song))
            != Old.position(order, appleID: song.appleStoreID, key: CatalogMerge.matchKey(song)) {
            mismatches["position", default: 0] += 1
        }
    }
    if SearchService.rank(songs, query: query, ranking: order).map(\.id) != Old.rank(songs, query: query, ranking: order).map(\.id) {
        mismatches["rank", default: 0] += 1
    }
    if SearchService.demoteVariants(songs, query: query, spotifyOrdered: spotify).map(\.id)
        != Old.demoteVariants(songs, query: query, spotifyOrdered: spotify).map(\.id) {
        mismatches["demoteVariants", default: 0] += 1
    }
    let rows = SearchService.buildRows(ranked: ranked, songs: songs, albums: albums, query: query)
    if rows != Old.buildRows(ranked: ranked, songs: songs, albums: albums, query: query) {
        mismatches["buildRows", default: 0] += 1
    }
    let found = SearchService.songAlbums(in: rows, albums: albums)
    for row in rows {
        guard case .song(let song) = row else { continue }
        if found[song.id] != Old.albumForSong(song, albums: albums) { mismatches["songAlbums", default: 0] += 1 }
    }
}
for (name, count) in mismatches.sorted(by: { $0.key < $1.key }) {
    check(false, "\(name) differs from the old one-by-one rule in \(count) case(s)")
}

let twins = [
    MediaItem(id: "a", title: "Song (Part 2)", artistName: "X", albumTitle: nil, albumArtistName: nil, duration: nil,
              artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "a")),
    MediaItem(id: "b", title: "Song (Part 3)", artistName: "X", albumTitle: nil, albumArtistName: nil, duration: nil,
              artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "b")),
    MediaItem(id: "c", title: "Song (Remix)", artistName: "X", albumTitle: nil, albumArtistName: nil, duration: nil,
              artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "c")),
    MediaItem(id: "d", title: "Song (Live)", artistName: "X", albumTitle: nil, albumArtistName: nil, duration: nil,
              artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: "d")),
]
let twinRanked = ["Song (Remix)", "Song (Live)"].map {
    AppleSearchRanking.CatalogItem(kind: "song", id: "none", title: $0, subtitle: "X", artworkURL: nil, url: nil,
                                   key: CatalogMerge.matchKey(title: $0, artist: "X"), isExplicit: false)
}
let twinRows = SearchService.buildRows(ranked: twinRanked, songs: twins, albums: [])
check(twinRows.prefix(2).map(\.id) == ["row.song:a", "row.song:b"],
      "a second variant takes the next unused plain twin, not the one already shown")

if failures > 0 { exit(1) }
print("search-order ok")
