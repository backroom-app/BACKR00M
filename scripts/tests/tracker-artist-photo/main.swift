import Foundation

var failures = 0
@MainActor func expect<T: Equatable>(_ actual: T, _ expected: T, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

let tracker = [
    Artist(name: "Kanye West [Alt]", baseName: "Kanye West", sheetId: "alt"),
    Artist(name: "Kanye West", sheetId: "main", isBest: true),
    Artist(name: "Playboi Carti", sheetId: "carti"),
    Artist(name: "Beyoncé", sheetId: "bey"),
]
expect(TrackerArtistMatch.pick("Kanye West", in: tracker)?.sheetId, "main", "the main tracker's photo, not the [Alt] sheet's")
expect(TrackerArtistMatch.pick("playboi carti", in: tracker)?.sheetId, "carti", "names match whatever their case")
expect(TrackerArtistMatch.pick("Beyonce", in: tracker)?.sheetId, "bey", "accents don't stop a match")
expect(TrackerArtistMatch.pick("Travis Scott", in: tracker)?.sheetId, nil, "an artist with no tracker gets no tracker photo")
expect(TrackerArtistMatch.pick("  ", in: tracker)?.sheetId, nil, "a blank name matches nothing")

if failures > 0 { exit(1) }
print("tracker artist photo: ok")
