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

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: catalog identity")
