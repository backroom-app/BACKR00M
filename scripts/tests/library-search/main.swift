import Foundation

enum Old {
    static func hits(_ raw: String, songs: [MediaItem], albums: [LocalAlbum]) -> (songs: [MediaItem], albums: [LocalAlbum]) {
        let query = raw.searchFolded
        guard !query.isEmpty else { return raw.tagFolded.isEmpty ? (songs, albums) : ([], []) }
        func matches(_ value: String) -> Bool { value.searchFolded.contains(query) }
        let songHits = songs.filter {
            matches($0.title) || matches($0.artistName) || matches($0.albumTitle ?? "")
        }
        let albumHits = albums.filter {
            matches($0.title) || matches($0.artistName)
        }
        return (songHits, albumHits)
    }

    static func combined(_ raw: String, songs: [MediaItem], albums: [LocalAlbum]) -> [String] {
        let query = raw.searchFolded
        func score(title: String, others: [String]) -> Int {
            let folded = title.searchFolded
            if folded == query { return 0 }
            if folded.hasPrefix(query) { return 1 }
            if folded.contains(query) { return 2 }
            if others.contains(where: { $0.searchFolded.hasPrefix(query) }) { return 3 }
            return 4
        }
        let ranked = albums.map { (score(title: $0.title, others: [$0.artistName]) * 2, "album \($0.id)") }
            + songs.map { (score(title: $0.title, others: [$0.artistName, $0.albumTitle ?? ""]) * 2 + 1, "song \($0.id)") }
        return ranked.enumerated()
            .sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }
            .map(\.element.1)
    }
}

struct Dice {
    var state: UInt64

    mutating func next() -> Int {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int(truncatingIfNeeded: state >> 33)
    }

    mutating func pick<T>(_ list: [T]) -> T { list[next() % list.count] }
}

let words = ["Nights", "Ivy", "Don\u{2019}t Start Now", "Beyoncé", "Hold Up", "Blonde", "Lemonade", "  Night  ",
             "ni", "FRANK", "Frank Ocean", "Dua Lipa", "Future", "Nostalgia", "Él", "o'clock", ""]
let queries = ["", "  ", "'", "n", "ni", "night", "nights", "NIGHTS", "frank", "beyonce", "BEYONCÉ", "don\u{2019}t",
               "dont start", "blonde", "o", "el", "future nostalgia", "zzz", "hold"]

var failures = 0
@MainActor func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

var dice = Dice(state: 7)
var hitDiffs = 0
var orderDiffs = 0
for round in 0..<300 {
    var albums: [LocalAlbum] = []
    for a in 0..<(dice.next() % 6) {
        let tracks = (0..<(dice.next() % 6)).map { t in
            MediaItem(id: "\(round).\(a).\(t)", title: dice.pick(words) + " " + dice.pick(words),
                      artistName: dice.pick(words), albumTitle: dice.next() % 5 == 0 ? nil : dice.pick(words),
                      albumArtistName: nil, duration: 1, artworkURL: nil,
                      source: .localFile(fileURL: URL(fileURLWithPath: "/\(round)-\(a)-\(t).mp3")))
        }
        albums.append(LocalAlbum(id: "album.\(round).\(a)", title: dice.pick(words), artistName: dice.pick(words),
                                 artworkURL: nil, tracks: tracks))
    }
    let songs = albums.flatMap(\.tracks)
    let search = LibrarySearch(songs: songs, albums: albums)
    for query in queries {
        let old = Old.hits(query, songs: songs, albums: albums)
        let new = search.hits(query)
        if old.songs.map(\.id) != new.songs.map(\.id) || old.albums.map(\.id) != new.albums.map(\.id) { hitDiffs += 1 }
        if Old.combined(query, songs: old.songs, albums: old.albums) != search.ranked(query).map(\.id) { orderDiffs += 1 }
    }
}
check(hitDiffs == 0, "folded-once matching differs from folding every song per keystroke in \(hitDiffs) case(s)")
check(orderDiffs == 0, "the ranked library list differs from the old body-time ranking in \(orderDiffs) case(s)")

if failures > 0 { exit(1) }
print("library-search ok")
