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

let photo = URL(string: "https://tracker.example/webp/ye.webp")!
expect(TrackerPhotoAnswer(photo), .found(photo), "a matched artist with a picture gets the tracker's photo")
expect(TrackerPhotoAnswer(nil), TrackerPhotoAnswer.none, "a matched artist with no picture address has no tracker photo")
expect(TrackerPhotoAnswer(failure: TrackerError.unavailable), TrackerPhotoAnswer.none, "no tracker module added: the tracker has no photo")
expect(TrackerPhotoAnswer(failure: TrackerError.httpStatus(503)), .failed, "a tracker host error is a failed fetch, not 'no photo'")
expect(TrackerPhotoAnswer(failure: URLError(.notConnectedToInternet)), .failed, "no connection is a failed fetch, not 'no photo'")
expect(TrackerPhotoAnswer.none.confirmsNone, true, "the tracker saying it has none lets 'no photo' be saved")
expect(TrackerPhotoAnswer.failed.confirmsNone, false, "a failed tracker fetch never saves 'no photo' for 3 days")
expect(TrackerPhotoAnswer.found(photo).confirmsNone, false, "a found photo is not 'no photo'")

if failures > 0 { exit(1) }
print("tracker artist photo: ok")
