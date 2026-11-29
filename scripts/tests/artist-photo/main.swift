import Foundation

var failures = 0
func expect<T: Equatable>(_ actual: T, _ expected: T, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

let photo = URL(string: "https://example.com/artist.jpg")!
let album = URL(string: "file:///covers/album.jpg")!
expect(ArtistPhotoRules.shown(photo: photo, album: album), photo, "the artist photo wins over album art")
expect(ArtistPhotoRules.shown(photo: nil, album: album), album, "album art stands in when there is no photo")
expect(ArtistPhotoRules.shown(photo: photo, album: nil), photo, "a photo shows without any album art")
expect(ArtistPhotoRules.shown(photo: nil, album: nil), nil, "nothing to show stays empty")

let catalog = Data(#"{"data":[{"attributes":{"name":"Nova","artwork":{"url":"https://example.com/nova/{w}x{h}bb.jpg"}}}]}"#.utf8)
expect(ArtistPhotoRules.template(inCatalog: catalog), "https://example.com/nova/{w}x{h}bb.jpg", "the catalog answer gives the photo")
let bare = Data(#"{"data":[{"attributes":{"name":"Nova"}}]}"#.utf8)
expect(ArtistPhotoRules.template(inCatalog: bare), nil, "an artist without a photo has none")
expect(ArtistPhotoRules.template(inCatalog: Data("nonsense".utf8)), nil, "an unreadable answer has none")

let header: [String: Any] = ["sections": [
    ["id": "x.ArtistDetailHeader", "items": [["circleArtwork": ["dictionary": ["url": "https://example.com/p/{w}x{h}{c}.{f}"]]]]],
]]
expect(ArtistPhotoRules.template(inPage: [header]), "https://example.com/p/{w}x{h}{c}.{f}", "the artist page header gives the photo")
let shelves: [String: Any] = ["sections": [
    ["id": "albums", "items": [["circleArtwork": ["dictionary": ["url": "https://example.com/cover"]]]]],
]]
expect(ArtistPhotoRules.template(inPage: [shelves]), nil, "only the header is the artist's photo")

expect(ArtistPhotoRules.isFresh("t", age: 24 * 60 * 60), true, "a found photo is kept for days")
expect(ArtistPhotoRules.isFresh("t", age: 31 * 24 * 60 * 60), false, "a found photo is checked again after a month")
expect(ArtistPhotoRules.isFresh("", age: 60), true, "a miss is not asked again right away")
expect(ArtistPhotoRules.isFresh("", age: 60 * 60), false, "a miss is asked again later")

if failures > 0 { exit(1) }
print("ok: artist photo rules")
