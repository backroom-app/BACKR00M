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
check(found(old, [song("love of my life", by: "QUEEN", on: "Greatest Hits", file: "moved.m4a")]) == ["moved.m4a"],
      "a moved file on another album is found, whatever the capitals")
check(found(old, [song("Love of My Life", on: "Greatest Hits", file: "hits.m4a"),
                  song("Love of My Life", file: "opera.m4a")]) == ["opera.m4a", "hits.m4a"],
      "the copy on the same album comes first")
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
check(found(old, [song("Bohemian Rhapsody", file: "old.m4a")]) == ["old.m4a"],
      "the same file name is still found")
check(found(old, [song("Bohemian Rhapsody", file: "old.m4a"),
                  song("Love of My Life", file: "new.m4a")]) == ["new.m4a", "old.m4a"],
      "the same song comes before another song that reuses the old file name")

if failures > 0 { exit(1) }
print("library-twin: ok")
