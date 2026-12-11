import Foundation
import Testing
@testable import BackroomCore

struct ArtistPhotoTests {
    @Test func photoRules() {
        let photo = URL(string: "https://example.com/artist.jpg")!
        let album = URL(string: "file:///covers/album.jpg")!
        #expect(ArtistPhotoRules.shown(photo: photo, album: album) == photo, "the artist photo wins over album art")
        #expect(ArtistPhotoRules.shown(photo: nil, album: album) == album, "album art stands in when there is no photo")
        #expect(ArtistPhotoRules.shown(photo: photo, album: nil) == photo, "a photo shows without any album art")
        #expect(ArtistPhotoRules.shown(photo: nil, album: nil) == nil, "nothing to show stays empty")

        let catalog = Data(#"{"data":[{"attributes":{"name":"Nova","artwork":{"url":"https://example.com/nova/{w}x{h}bb.jpg"}}}]}"#.utf8)
        #expect(ArtistPhotoRules.template(inCatalog: catalog) == "https://example.com/nova/{w}x{h}bb.jpg", "the catalog answer gives the photo")
        let bare = Data(#"{"data":[{"attributes":{"name":"Nova"}}]}"#.utf8)
        #expect(ArtistPhotoRules.template(inCatalog: bare) == nil, "an artist without a photo has none")
        #expect(ArtistPhotoRules.template(inCatalog: Data("nonsense".utf8)) == nil, "an unreadable answer has none")

        let header: [String: Any] = ["sections": [
            ["id": "x.ArtistDetailHeader", "items": [["circleArtwork": ["dictionary": ["url": "https://example.com/p/{w}x{h}{c}.{f}"]]]]],
        ]]
        #expect(ArtistPhotoRules.template(inPage: [header]) == "https://example.com/p/{w}x{h}{c}.{f}", "the artist page header gives the photo")
        let shelves: [String: Any] = ["sections": [
            ["id": "albums", "items": [["circleArtwork": ["dictionary": ["url": "https://example.com/cover"]]]]],
        ]]
        #expect(ArtistPhotoRules.template(inPage: [shelves]) == nil, "only the header is the artist's photo")

        #expect(ArtistPhotoRules.isFresh("t", age: 24 * 60 * 60) == true, "a found photo is kept for days")
        #expect(ArtistPhotoRules.isFresh("t", age: 31 * 24 * 60 * 60) == false, "a found photo is checked again after a month")
        #expect(ArtistPhotoRules.isFresh("", age: 60) == true, "a miss is not asked again right away")
        #expect(ArtistPhotoRules.isFresh("", age: 60 * 60) == false, "a miss is asked again later")

        let day: TimeInterval = 24 * 60 * 60
        let none = ArtistPhotoRules.noPhoto
        #expect(ArtistPhotoRules.isFresh(none, age: 2 * day) == true, "Apple confirming there is no photo is remembered for days")
        #expect(ArtistPhotoRules.isFresh(none, age: 4 * day) == false, "a confirmed miss is asked again after a few days")
        #expect(ArtistPhotoRules.shouldSave(none) == true, "a confirmed miss is saved")
        #expect(ArtistPhotoRules.shouldSave("") == false, "a lookup that could not reach Apple is never saved")
        #expect(ArtistPhotoRules.shouldSave("https://example.com/{w}x{h}bb.jpg") == true, "a found photo is saved")
        #expect(ArtistPhotoRules.isPhoto(none) == false, "a confirmed miss shows no photo")
        #expect(ArtistPhotoRules.isPhoto("") == false, "an unchecked artist shows no photo")
        #expect(ArtistPhotoRules.isPhoto("https://example.com/{w}x{h}bb.jpg") == true, "a template is a photo")
        #expect(ArtistPhotoRules.idIsFresh("123", age: 365 * day) == true, "a found artist id is kept")
        #expect(ArtistPhotoRules.idIsFresh("", age: 2 * day) == true, "Apple having no such artist is remembered for days")
        #expect(ArtistPhotoRules.idIsFresh("", age: 4 * day) == false, "no such artist is asked again after a few days")
        #expect(ArtistPhotoRules.photo(inPage: [header]) == "https://example.com/p/{w}x{h}{c}.{f}", "a read page gives its header photo")
        let bareHeader: [String: Any] = ["sections": [["id": "x.ArtistDetailHeader", "items": [["title": "Nova"]]]]]
        #expect(ArtistPhotoRules.photo(inPage: [bareHeader]) == none, "a page whose artist header has no photo confirms there is none")
        #expect(ArtistPhotoRules.photo(inPage: [shelves]) == nil, "a page without the artist header (a new layout) confirms nothing")
        #expect(ArtistPhotoRules.photo(inPage: []) == nil, "a page that could not be read confirms nothing")
        #expect(ArtistPhotoRules.photo(inCatalog: catalog) == "https://example.com/nova/{w}x{h}bb.jpg", "the catalog answer gives the photo")
        #expect(ArtistPhotoRules.photo(inCatalog: bare) == none, "the catalog answering for the artist without artwork confirms there is none")
        #expect(ArtistPhotoRules.photo(inCatalog: Data(#"{"errors":[{"status":"401"}]}"#.utf8)) == nil, "a refused catalog call confirms nothing")
        #expect(ArtistPhotoRules.photo(inCatalog: Data(#"{"data":[]}"#.utf8)) == nil, "an empty catalog answer confirms nothing")
        #expect(ArtistPhotoRules.photo(inCatalog: Data("nonsense".utf8)) == nil, "an unreadable catalog answer confirms nothing")
        let found = "https://example.com/p/{w}x{h}bb.jpg"
        #expect(ArtistPhotoRules.photo(amp: found, page: nil) == found, "the catalog photo wins")
        #expect(ArtistPhotoRules.photo(amp: none, page: found) == found, "the page photo shows when the catalog has none")
        #expect(ArtistPhotoRules.photo(amp: nil, page: found) == found, "the page photo shows when the catalog call failed")
        #expect(ArtistPhotoRules.photo(amp: nil, page: none) == none, "the page's header with no photo confirms there is none")
        #expect(ArtistPhotoRules.photo(amp: none, page: nil) == none, "the catalog's answer stands when the page's layout is not understood")
        #expect(ArtistPhotoRules.photo(amp: nil, page: nil) == nil, "a failed catalog call and a page not understood confirm nothing")
    }
}
