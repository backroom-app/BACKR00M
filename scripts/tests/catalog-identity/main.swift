import Foundation

var failures = 0
func same(_ a: (String, String), _ b: (String, String), _ name: String) {
    if CatalogMerge.matchKey(title: a.0, artist: a.1) != CatalogMerge.matchKey(title: b.0, artist: b.1) {
        print("FAIL \(name): \(a) and \(b) should be one recording"); failures += 1
    }
}
func apart(_ a: (String, String), _ b: (String, String), _ name: String) {
    if CatalogMerge.matchKey(title: a.0, artist: a.1) == CatalogMerge.matchKey(title: b.0, artist: b.1) {
        print("FAIL \(name): \(a) and \(b) should stay apart"); failures += 1
    }
}
func expect(_ actual: String, _ expected: String, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

same(("Nights (Remastered)", "Frank Ocean"), ("Nights", "Frank Ocean"), "a remaster is the same song")
same(("Beta (feat. Someone)", "Artist"), ("Beta", "Artist"), "a featured credit is the same song")
same(("Song - 2011 Remaster", "Artist"), ("Song", "Artist"), "a dash remaster suffix is the same song")
same(("Nights", "Frank Ocean & Someone"), ("Nights", "Frank Ocean"), "the lead artist decides")
apart(("Nights (Remix)", "Frank Ocean"), ("Nights", "Frank Ocean"), "a remix is another recording")
apart(("Song - Live", "Artist"), ("Song", "Artist"), "a live take is another recording")
apart(("Song (Part 1)", "Artist"), ("Song (Part 2)", "Artist"), "part 1 and part 2 are different songs")
apart(("Song (Mixed)", "Artist"), ("Song", "Artist"), "a mixed cut is another recording")
apart(("Nights", "Frank Ocean"), ("Nights", "Someone Else"), "another artist is another song")
expect(CatalogMerge.leadingArtist("Drake feat. Future"), "Drake", "feat. ends the lead artist")
expect(CatalogMerge.leadingArtist("Daft Punk"), "Daft Punk", "a name with ft inside is whole")
expect(CatalogMerge.leadingArtist("A FEAT. B"), "A", "markers ignore case")

func target(_ tapped: String, _ credits: [String], id: String?, library: Set<String> = []) -> AlbumArtistTarget {
    AlbumArtistTarget.resolve(tapped: tapped, credits: credits, artistID: id) { library.contains($0) }
}
func expectTarget(_ actual: AlbumArtistTarget, _ expected: AlbumArtistTarget, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
expectTarget(target("Drake", ["Drake"], id: "271256"), .online(id: "271256", name: "Drake"), "one credit with an id opens the catalog artist")
expectTarget(target("drake", ["Drake", "Future"], id: "271256"), .online(id: "271256", name: "drake"), "the first credit gets the album's artist id")
expectTarget(target("Future", ["Drake", "Future"], id: "271256", library: ["Future"]), .library("Future"), "another credit opens the library artist when saved")
expectTarget(target("Future", ["Drake", "Future"], id: "271256"), .none, "another credit with no library copy stays closed")
expectTarget(target("Drake", ["Drake"], id: nil, library: ["Drake"]), .library("Drake"), "no id falls back to the library artist")
expectTarget(target("Drake", ["Drake"], id: nil), .none, "no id and not in the library stays closed")
expectTarget(target("Drake", ["Drake"], id: ""), .none, "an empty id counts as no id")

func expectPairs(_ rows: [(String, Bool)], _ expected: [Int: Int], _ name: String) {
    let got = SongVideoPairs.partners(titles: rows.map(\.0), isVideo: rows.map(\.1))
    if got != expected { print("FAIL \(name): got \(got), expected \(expected)"); failures += 1 }
}
expectPairs([("Neon Exit", false), ("Neon Exit (Official Music Video)", true)], [0: 1], "a song and its video pair up")
expectPairs([("Neon Exit (Official Video)", true), ("Neon Exit", false)], [1: 0], "the video may come first")
expectPairs([("Neon Exit", false), ("Neon Exit (Live)", true)], [:], "a live video is another recording")
expectPairs([("Neon Exit", false), ("Golden Hour", true)], [:], "a video of another song stays alone")
expectPairs([("Neon Exit", false), ("Neon Exit", false)], [:], "two songs never pair")
expectPairs([("A", false), ("A (Music Video)", true), ("A (Official Video)", true)], [0: 1], "one song takes one video")
expectPairs([("Neon Exit", false), ("Neon Exit", false), ("Neon Exit (Video)", true)], [0: 2], "one video goes to one song")

func expectQueue(_ rows: [(String, Bool)], picked: Set<Int>, tapped: Int?, _ kept: [Int], _ start: Int?, _ name: String) {
    let got = SongVideoPairs.queue(titles: rows.map(\.0), isVideo: rows.map(\.1), videoPicked: { picked.contains($0) }, tapped: tapped)
    if got.kept != kept || got.tapped != start { print("FAIL \(name): got \(got), expected \(kept) starting \(String(describing: start))"); failures += 1 }
}
let album: [(String, Bool)] = [("Intro", false), ("Neon Exit", false), ("Neon Exit (Official Video)", true), ("Outro", false)]
expectQueue(album, picked: [], tapped: nil, [0, 1, 3], nil, "play album leaves out the video of a paired song")
expectQueue(album, picked: [1], tapped: nil, [0, 2, 3], nil, "a picked video plays in its song's place")
expectQueue(album, picked: [1], tapped: 1, [0, 2, 3], 1, "tapping a song with its video picked starts the video")
expectQueue(album, picked: [], tapped: 3, [0, 1, 3], 2, "a tap after the pair still starts the tapped song")
expectQueue([("Solo Video", true), ("Song", false)], picked: [], tapped: nil, [0, 1], nil, "a video with no song stays in the queue")

let bullyCredits = ["Kanye West", "Kanye West & Travis Scott", "Kanye West & Peso Pluma"]
expect(CatalogMerge.guestCreditBase(of: "Kanye West & Travis Scott", among: bullyCredits) ?? "none", "Kanye West", "a video credited with a guest joins the lead artist's album")
expect(CatalogMerge.guestCreditBase(of: "Kanye West", among: bullyCredits) ?? "none", "none", "the lead artist's album stays where it is")
expect(CatalogMerge.guestCreditBase(of: "Someone Else & Kanye West", among: bullyCredits) ?? "none", "none", "a guest spot by the lead artist is another album")

typealias Release = (title: String, artist: String, tracks: Int?, explicit: Bool)
func editions(_ list: [Release], sources: [String]? = nil) -> [[Release]] {
    let source = Dictionary(uniqueKeysWithValues: list.indices.map { ("\(list[$0].title)|\(list[$0].tracks ?? 0)|\($0)", sources?[$0] ?? "s\($0)") })
    let tagged = list.indices.map { (list[$0], "\(list[$0].title)|\(list[$0].tracks ?? 0)|\($0)") }
    let distinct = AlbumEditions.distinct(tagged, title: \.0.title, artist: \.0.artist, isExplicit: \.0.explicit,
                                          source: { source[$0.1] ?? "" }).map(\.0)
    return AlbumEditions.group(distinct, title: \.title, artists: { [$0.artist.lowercased()] }, trackCount: \.tracks,
                               id: { "\($0.title)\($0.explicit)" }, editionKey: AlbumEditionKey.key)
}
func expectEditions(_ plain: [(String, String, Int?)], explicit: Set<Int> = [], kept: [String], versions: [Int], _ name: String) {
    let groups = editions(plain.enumerated().map { ($1.0, $1.1, $1.2, explicit.contains($0)) })
    let keptTitles = groups.map { $0[0].title }, counts = groups.map(\.count)
    if keptTitles != kept || counts != versions {
        print("FAIL \(name): got \(keptTitles) \(counts), expected \(kept) \(versions)"); failures += 1
    }
}
expectEditions([("BULLY - DELUXE", "Ye", 24), ("BULLY", "Ye", 17)], kept: ["BULLY"], versions: [2],
               "deluxe and regular are one row showing the regular")
expectEditions([("eternal sunshine (slightly deluxe)", "Ariana Grande", 17), ("eternal sunshine", "Ariana Grande", 13)],
               kept: ["eternal sunshine"], versions: [2], "slightly deluxe joins the regular")
expectEditions([("BULLY", "Ye", 17), ("BULLY", "Ye", 17), ("BULLY - DELUXE", "Ye", 24)], kept: ["BULLY"], versions: [2],
               "the same edition from two sources counts once")
expectEditions([("Album", "A", 12), ("Album", "A", 12)], kept: ["Album"], versions: [1], "one edition has no versions")
let sameTitle = editions([("BULLY", "Ye", 18, true), ("BULLY", "Ye", 4, true), ("BULLY - DELUXE", "Ye", 32, true)],
                         sources: ["itunes", "itunes", "itunes"])
if sameTitle.map(\.count) != [3] {
    print("FAIL one store's two albums with the same title both stay: got \(sameTitle.map(\.count))"); failures += 1
}
let crossSource = editions([("BULLY", "Ye", 18, true), ("BULLY", "Ye", 18, true)], sources: ["itunes", "spotify"])
if crossSource.map(\.count) != [1] {
    print("FAIL the same album from two stores counts once: got \(crossSource.map(\.count))"); failures += 1
}
expectEditions([("Album", "A", 12), ("Album", "B", 10)], kept: ["Album", "Album"], versions: [1, 1],
               "another artist is another album")
expectEditions([("Album (Live)", "A", 12), ("Album", "A", 10)], kept: ["Album (Live)", "Album"], versions: [1, 1],
               "a live album stays its own row")
expectEditions([("Album (Deluxe)", "A", 20), ("Album", "A", 12), ("Album", "A", 14)], explicit: [2], kept: ["Album"], versions: [3],
               "clean and explicit sit with the deluxe")

let page = Release(title: "BULLY - DELUXE", artist: "Ye", tracks: 32, explicit: true)
let sameArtistAlbums = [("BULLY", "Ye"), ("Donda", "Ye"), ("BULLY (Live)", "Ye"), ("BULLY", "Someone Else")]
    .map { Release(title: $0.0, artist: $0.1, tracks: 10, explicit: true) }
let more = AlbumEditions.otherAlbums(sameArtistAlbums, besides: page, title: \.title,
                                     artists: { [$0.artist.lowercased()] }, editionKey: AlbumEditionKey.key)
let moreNames = more.map { "\($0.title)|\($0.artist)" }
if moreNames != ["Donda|Ye", "BULLY (Live)|Ye", "BULLY|Someone Else"] {
    print("FAIL More by leaves out the albums already under Other Versions: got \(moreNames)"); failures += 1
}

func expectArtist(_ name: String, _ rows: [(String?, String?)], _ want: String?, _ what: String) {
    let got = CatalogMerge.artistID(named: name, among: rows)
    if got != want { print("FAIL \(what): got \(got ?? "nil")"); failures += 1 }
}
expectArtist("Kanye West", [("1", "Kanye West Tribute"), ("2715720", "Kanye West")], "2715720", "the artist page is the one with the same name")
expectArtist("Beyonce", [("9", "Beyoncé")], "9", "accents don't matter when finding the artist page")
expectArtist("Ye", [("1", "Kanye West Tribute")], nil, "no artist page when no name matches")
expectArtist("A$AP Rocky", [(nil, "A$AP Rocky"), ("25", "a$ap rocky")], "25", "rows without an id are skipped")

typealias Song = RecordingPick.Song
func expectPick(_ wanted: Song, _ uploads: [Song], _ want: Int, _ name: String) {
    let got = RecordingPick.pick(wanted, from: uploads)?.index
    if got != want { print("FAIL \(name): picked \(got.map(String.init) ?? "nothing"), expected \(want)"); failures += 1 }
}
let byLength = [Song(title: "I Can't Wait", artist: "Ye", duration: 138),
                Song(title: "I Can't Wait", artist: "Ye", duration: 128)]
expectPick(Song(title: "I Can't Wait", artist: "Ye", duration: 127), byLength, 1,
           "the regular gets the upload with the regular's length")
expectPick(Song(title: "I Can't Wait", artist: "Ye", duration: 137), byLength, 0,
           "the deluxe gets the upload with the deluxe's length")
let byAlbum = [Song(title: "I CAN’T WAIT (feat. Ms. Lauryn Hill)", artist: "Kanye West, Ye & Ms. Lauryn Hill", album: "BULLY - DELUXE"),
               Song(title: "I CAN’T WAIT", artist: "Kanye West & Ye", album: "BULLY")]
expectPick(Song(title: "I CAN’T WAIT", artist: "Kanye West", album: "BULLY", duration: 127), byAlbum, 1,
           "the regular gets the upload from the regular album")
expectPick(Song(title: "I CAN’T WAIT", artist: "Kanye West & Lauryn Hill", album: "BULLY - DELUXE", duration: 137), byAlbum, 0,
           "the deluxe gets the upload from the deluxe album")
let breath = [Song(title: "LAST BREATH", artist: "Ye & Kanye West", album: "BULLY", duration: 143),
              Song(title: "LAST BREATH (feat. Peso Pluma)", artist: "Kanye West & Ye", album: "BULLY", duration: 187)]
expectPick(Song(title: "LAST BREATH", artist: "Kanye West", album: "BULLY", duration: 186.3), breath, 1,
           "two uploads on one album: the length decides")
let otherSong = [Song(title: "THIS ONE HERE", artist: "Kanye West", album: "BULLY - DELUXE"),
                 Song(title: "THIS A MUST", artist: "Kanye West", album: "BULLY")]
expectPick(Song(title: "THIS A MUST", artist: "Kanye West", album: "BULLY - DELUXE", duration: 86.7), otherSong, 1,
           "another song on the right album never wins over the right song")
let remixOnAlbum = [Song(title: "Circles (Remix)", artist: "Ye", album: "BULLY"),
                    Song(title: "Circles", artist: "Ye", album: "BULLY - DELUXE")]
expectPick(Song(title: "Circles", artist: "Ye", album: "BULLY", duration: 91), remixOnAlbum, 1,
           "a remix on the right album never wins over the song itself")

func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}
let oneAudio = [Song(title: "CIRCLES", artist: "Kanye West & Ye", album: "BULLY - DELUXE"),
                Song(title: "LAST BREATH", artist: "Ye & Kanye West", album: "BULLY")]
let circles = RecordingPick.pick(Song(title: "CIRCLES", artist: "Kanye West", album: "BULLY", duration: 91.7), from: oneAudio)
check(circles?.index == 0 && circles?.ownVersion == false && circles?.audios == 1,
      "a song the source holds once is used and marked as not this version's own audio")
let own = RecordingPick.pick(Song(title: "I CAN’T WAIT", artist: "Kanye West", album: "BULLY", duration: 127), from: byAlbum)
check(own?.ownVersion == true && own?.audios == 2, "the version's own upload is marked as its own")
let single = RecordingPick.pick(Song(title: "Mercy", artist: "Kanye West", album: "Mercy - Single"),
                                from: [Song(title: "Mercy", artist: "Kanye West", album: "Mercy")])
check(single?.ownVersion == true, "a single's album name matches without the Single suffix")

let regularSong = Song(title: "I CAN’T WAIT", artist: "Kanye West", album: "BULLY", duration: 127)
check(RecordingPick.otherVersion(regularSong, byAlbum[0]), "a deluxe copy never stands in for the regular song")
check(!RecordingPick.otherVersion(regularSong, byAlbum[1]), "the regular copy stands in for the regular song")
check(RecordingPick.otherVersion(regularSong, Song(title: "I CAN’T WAIT", artist: "Kanye West", duration: 137)),
      "a copy with another length never stands in")
check(!RecordingPick.otherVersion(regularSong, Song(title: "I CAN’T WAIT", artist: "Kanye West")),
      "a copy that says nothing about its version may stand in")

check(RecordingPick.otherEdition("BULLY", "BULLY - DELUXE", editionKey: AlbumEditionKey.key),
      "a downloaded deluxe file is another edition of the regular")
check(!RecordingPick.otherEdition("BULLY", "Bully", editionKey: AlbumEditionKey.key), "the same album is not another edition")
check(!RecordingPick.otherEdition("BULLY", "Donda", editionKey: AlbumEditionKey.key), "another album is not an edition")
check(!RecordingPick.otherEdition(nil, "BULLY", editionKey: AlbumEditionKey.key), "an unknown album is not an edition")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: catalog identity")
