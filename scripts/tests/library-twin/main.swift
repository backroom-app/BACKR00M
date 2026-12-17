import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { failures += 1; print("FAIL: \(what)") }
}

func plain(_ title: String) -> String {
    title.replacingOccurrences(of: #"\s*\[V\d+\]"#, with: "", options: .regularExpression)
}

func number(_ title: String) -> Int {
    guard let found = title.range(of: #"\[V\d+\]"#, options: .regularExpression) else { return 0 }
    return Int(title[found].filter(\.isNumber)) ?? 0
}

func song(_ title: String, by artist: String = "Queen", on album: String? = "A Night at the Opera",
          file: String) -> LibraryTwin.Song {
    LibraryTwin.Song(title: title, artists: artist.isEmpty ? [] : [artist], album: album, fileName: file)
}

func found(_ wanted: LibraryTwin.Song, _ library: [LibraryTwin.Song]) -> [String] {
    LibraryTwin.matches(wanted, in: library, title: plain, version: number, editionKey: AlbumEditionKey.key)
        .map { library[$0].fileName ?? "" }
}

let old = song("Love of My Life", file: "old.m4a")

check(found(old, [song("Love of My Life", file: "09 - Love of My Life.m4a")]) == ["09 - Love of My Life.m4a"],
      "a renamed file is found by title and artist")
check(found(old, [song("love of my life", by: "QUEEN", on: "a night at the opera", file: "moved.m4a")]) == ["moved.m4a"],
      "a moved file is found, whatever the capitals")
check(found(old, [song("love of my life", by: "QUEEN", on: "Greatest Hits", file: "hits.m4a")]).isEmpty,
      "a song with no file left plays the same song from another release (Greatest Hits) instead")
check(found(old, [song("Love of My Life", on: "Greatest Hits", file: "hits.m4a"),
                  song("Love of My Life", file: "opera.m4a")]) == ["opera.m4a"],
      "only the copy on the same album is played, never another release")
check(found(song("Love of My Life", on: nil, file: "old.m4a"), [song("Love of My Life", on: "Live Killers", file: "live.m4a")]).isEmpty,
      "a song with no album plays a released version of it")
check(found(old, [song("Love of My Life", on: "Retagged", file: "old.m4a")]) == ["old.m4a"],
      "the same song in the same file name is found after its album tag changed")
check(found(old, [song("Love of My Life", by: "Someone Else", file: "cover.m4a")]).isEmpty,
      "another artist's song with the same title is not played")
check(found(old, [song("Bohemian Rhapsody", file: "other.m4a")]).isEmpty,
      "another song is not played")
check(found(song("Love of My Life", by: "", file: "old.m4a"), [song("Love of My Life", by: "", file: "new.m4a")]).isEmpty,
      "with no artist a title alone is not enough")
check(found(old, [song("Love of My Life", on: "A Night at the Opera - Deluxe", file: "deluxe.m4a")]).isEmpty,
      "another edition of the album is not played instead")
check(found(song("Song [V2]", file: "old.m4a"), [song("Song [V1]", file: "v1.m4a")]).isEmpty,
      "another numbered version is not played instead")
check(found(old, [song("Bohemian Rhapsody", file: "old.m4a")]).isEmpty,
      "another song that reuses the old file name is played as other audio")
check(found(old, [song("Bohemian Rhapsody", file: "old.m4a"),
                  song("Love of My Life", file: "new.m4a")]) == ["new.m4a"],
      "only the same song is played, not another song that reuses the old file name")

func oldSameSong(_ wanted: LibraryTwin.Song, in songs: [LibraryTwin.Song]) -> [Int] {
    func name(_ raw: String) -> String { CatalogMerge.folded(raw).trimmingCharacters(in: .whitespacesAndNewlines) }
    let artists = Set(wanted.artists.map(name).filter { !$0.isEmpty })
    let wantedTitle = name(plain(wanted.title))
    guard !artists.isEmpty, !wantedTitle.isEmpty else { return [] }
    let wantedVersion = number(wanted.title)
    let wantedAlbum = name(wanted.album ?? "")
    var sameAlbum: [Int] = []
    var elsewhere: [Int] = []
    for (index, song) in songs.enumerated() {
        guard song.artists.contains(where: { artists.contains(name($0)) }),
              name(plain(song.title)) == wantedTitle,
              !RecordingPick.otherEdition(wanted.album, song.album, editionKey: AlbumEditionKey.key) else { continue }
        let found = number(song.title)
        if wantedVersion > 0, found > 0, found != wantedVersion { continue }
        if name(song.album ?? "") == wantedAlbum { sameAlbum.append(index) } else { elsewhere.append(index) }
    }
    return sameAlbum + elsewhere
}

struct Dice {
    var state: UInt64
    mutating func roll(_ bound: Int) -> Int {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int((state >> 33) % UInt64(bound))
    }
}

let titles = ["Love of My Life", "love of my life ", "Don’t Stop Me Now", "Dont Stop Me Now", "Song [V1]", "Song [V2]", "Song", "Café", "Cafe"]
let artists = ["Queen", "QUEEN", "Queen ", "Beyoncé", "Beyonce", "Someone Else", "", "Guns N’ Roses", "Guns N' Roses"]
let albums: [String?] = [nil, "A Night at the Opera", "a night at the opera", "A Night at the Opera - Deluxe", "Greatest Hits", "Café Tacvba"]
var dice = Dice(state: 11)
func randomSong() -> LibraryTwin.Song {
    let count = dice.roll(3)
    return LibraryTwin.Song(title: titles[dice.roll(titles.count)],
                            artists: (0..<count).map { _ in artists[dice.roll(artists.count)] },
                            album: albums[dice.roll(albums.count)], fileName: "f\(dice.roll(5)).m4a")
}
var differ = 0
for _ in 0..<2000 {
    let wanted = randomSong()
    let library = (0..<dice.roll(25)).map { _ in randomSong() }
    let got = LibraryTwin.sameSong(wanted, in: library, title: plain, version: number, editionKey: AlbumEditionKey.key)
    if got != oldSameSong(wanted, in: library) { differ += 1 }
}
check(differ == 0, "remembering folded names changes which library songs match (\(differ) of 2000 lookups differ)")

var titleCalls = 0
let sameTitles = (0..<200).map { song("Intro", on: "Album \($0)", file: "intro\($0).m4a") }
_ = LibraryTwin.sameSong(song("Intro", file: "old.m4a"), in: sameTitles,
                         title: { titleCalls += 1; return plain($0) }, version: number, editionKey: AlbumEditionKey.key)
check(titleCalls == 1, "a lookup cleans the same title \(titleCalls) times instead of once")

if failures > 0 { exit(1) }
print("library-twin: ok")
