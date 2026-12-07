import Foundation

struct Album {
    let id: String
    let title: String
    let artist: String
    let tracks: Int
}

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

func groups(_ albums: [Album]) -> [[Album]] {
    AlbumEditions.group(albums, title: \.title, artists: { [$0.artist.tagFolded] },
                        trackCount: { $0.tracks }, id: \.id, editionKey: AlbumEditionKey.key)
}

func scanned(_ id: String, in albums: [Album]) -> [String] {
    groups(albums).first { $0.contains { $0.id == id } }?.map(\.id) ?? [id]
}

func looked(_ id: String, in map: [String: [String]]) -> [String] {
    map[id] ?? [id]
}

var seed: UInt64 = 0x9E3779B97F4A7C15
@MainActor func next(_ bound: Int) -> Int {
    seed = seed &* 6364136223846793005 &+ 1442695040888963407
    return Int((seed >> 33) % UInt64(bound))
}

let titles = ["BULLY", "BULLY (Deluxe)", "Bully - Deluxe Edition", "Donda", "Donda 2", "Donda (Deluxe)",
              "eternal sunshine", "eternal sunshine (slightly deluxe)", "Live (Live)", "Volume 1", "Volume 2",
              "Intro", "", "Thriller (25th Anniversary Edition)", "Thriller", "Mixed (Mixed)"]
let artists = ["Kanye West", "kanye west", "Ariana Grande", "Michael Jackson", "", "Various Artists", "Drake"]

let fixed = [
    Album(id: "a", title: "BULLY", artist: "Kanye West", tracks: 18),
    Album(id: "b", title: "BULLY (Deluxe)", artist: "Kanye West", tracks: 20),
    Album(id: "c", title: "Donda", artist: "Kanye West", tracks: 27),
]
let fixedMap = AlbumEditions.members(of: groups(fixed), id: \.id)
check(looked("a", in: fixedMap) == ["a", "b"], "the regular finds its deluxe")
check(looked("b", in: fixedMap) == ["a", "b"], "the deluxe finds its regular, regular first")
check(looked("c", in: fixedMap) == ["c"], "an album with one version stands alone")
check(fixedMap["c"] == nil, "one-version albums are not stored")
check(looked("missing", in: fixedMap) == ["missing"], "an album outside the library stands alone")

for round in 0..<400 {
    let count = next(14)
    var albums: [Album] = []
    for index in 0..<count {
        let id = next(5) == 0 && !albums.isEmpty ? albums[next(albums.count)].id : "id\(round)-\(index)"
        albums.append(Album(id: id, title: titles[next(titles.count)], artist: artists[next(artists.count)],
                            tracks: next(4) == 0 ? 0 : next(25)))
    }
    let map = AlbumEditions.members(of: groups(albums), id: \.id)
    for id in albums.map(\.id) + ["absent"] {
        let old = scanned(id, in: albums)
        let new = looked(id, in: map)
        if old != new {
            check(false, "round \(round) id \(id): scan \(old) lookup \(new)")
        }
    }
}

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: album versions index")
