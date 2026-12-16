import Foundation
import Testing
@testable import BackroomCore

struct ArtistPhotoSourcesTests {
    private func info(_ url: String, _ license: String, _ author: String?, nonFree: String? = nil) throws -> Data {
        var meta: [String: Any] = ["LicenseShortName": ["value": license]]
        if let author { meta["Artist"] = ["value": author] }
        if let nonFree { meta["NonFree"] = ["value": nonFree] }
        let root: [String: Any] = ["query": ["pages": ["7": ["imageinfo": [["thumburl": url, "extmetadata": meta]]]]]]
        return try JSONSerialization.data(withJSONObject: root)
    }

    @Test func rules() throws {
        let cover = URL(string: "file:///covers/a.jpg")!
        #expect(ArtistPhotoRules.albumCover([nil, nil, cover]) == cover, "an artist whose first song has no cover still gets the next song's cover")
        #expect(ArtistPhotoRules.albumCover([nil]) == nil, "no cover anywhere stays empty")

        let black = [UInt8](repeating: 0, count: 16 * 16 * 4).enumerated().map { $0.offset % 4 == 3 ? UInt8(255) : 0 }
        #expect(ArtistPhotoRules.isFlat(rgba: black), "a black square is not a photo")
        #expect(ArtistPhotoRules.isFlat(rgba: []), "an empty picture is not a photo")
        var face = black
        for pixel in 0..<(16 * 16) where (pixel / 16) > 4 && (pixel / 16) < 12 && (pixel % 16) > 4 && (pixel % 16) < 12 {
            face[pixel * 4] = 210; face[pixel * 4 + 1] = 160; face[pixel * 4 + 2] = 130
        }
        #expect(!(ArtistPhotoRules.isFlat(rgba: face)), "a face on a black background is a photo")
        var noise = black
        for pixel in 0..<(16 * 16) { noise[pixel * 4] = UInt8(pixel % 7) }
        #expect(ArtistPhotoRules.isFlat(rgba: noise), "a nearly even color with slight noise is still flat")

        let search = Data(#"{"search":[{"id":"Q1","label":"Kanye West","description":"American rapper and record producer"},{"id":"Q2","label":"Kanye West","description":"2009 painting"},{"id":"Q3","label":"Kanye","description":"American singer"},{"id":"Q4","label":"kanye west","description":"hip hop musician"}]}"#.utf8)
        #expect(ArtistPhotoRules.wikidataCandidates(inSearch: search, name: "Kanye West") == ["Q1", "Q4"], "only same-name musicians are candidates")

        let claims = Data(#"{"claims":{"P18":[{"mainsnak":{"datavalue":{"value":"Kanye West at the 2009 Tribeca Film Festival.jpg"}}}]}}"#.utf8)
        #expect(ArtistPhotoRules.commonsFile(inClaims: claims) == "Kanye West at the 2009 Tribeca Film Festival.jpg", "the Wikidata image claim names the Commons file")
        #expect(ArtistPhotoRules.commonsFile(inClaims: Data(#"{"claims":{}}"#.utf8)) == nil, "no image claim, no file")

        let thumb = "https://upload.wikimedia.org/wikipedia/commons/thumb/a/ab/K.jpg/600px-K.jpg"
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info(thumb, "CC BY-SA 2.0", "<a href=\"x\">David Shankbone</a>")) == ArtistPhotoRules.CommonsImage(url: thumb, license: "CC BY-SA 2.0", author: "<a href=\"x\">David Shankbone</a>"), "a CC BY-SA photo is used")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info(thumb, "CC BY-NC 2.0", "A")) == nil, "a non-commercial license is not free")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info(thumb, "CC BY-ND 4.0", "A")) == nil, "a no-derivatives license is not free")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info(thumb, "Fair use", "A")) == nil, "fair use is not free")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info(thumb, "CC BY 4.0", "A", nonFree: "true")) == nil, "a file marked non-free is skipped")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info(thumb, "CC BY 4.0", nil)) == nil, "an attribution license without an author is skipped")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info(thumb, "Public domain", nil))?.license == "Public domain", "a public domain photo needs no author")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info(thumb, "CC0", nil))?.license == "CC0", "a CC0 photo needs no author")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info("https://example.com/K.jpg", "CC0", nil)) == nil, "photos come only from upload.wikimedia.org")
        #expect(ArtistPhotoRules.commonsImage(inInfo: try info("http://upload.wikimedia.org/K.jpg", "CC0", nil)) == nil, "photos come only over https")

        #expect(ArtistPhotoRules.credit(author: "David Shankbone", license: "CC BY-SA 2.0") == "David Shankbone, CC BY-SA 2.0, Wikimedia Commons", "the credit names the author, license and Commons")
        #expect(ArtistPhotoRules.credit(author: nil, license: "Public domain") == "Public domain, Wikimedia Commons", "a public domain credit has no author")

        let filled: (String) -> URL? = { URL(string: $0.replacingOccurrences(of: "SIZE", with: "600x600")) }
        #expect(ArtistPhotoRules.photoURL(ArtistPhotoFind(template: "https://a.mzstatic.com/p/SIZE.jpg"), filled: filled)?.absoluteString == "https://a.mzstatic.com/p/600x600.jpg", "Apple's photo is filled to size")
        #expect(ArtistPhotoRules.photoURL(ArtistPhotoFind(template: thumb, kind: .commons), filled: filled)?.absoluteString == thumb, "a Commons photo is used as found")
        #expect(ArtistPhotoRules.photoURL(ArtistPhotoFind(template: "https://example.com/K.jpg", kind: .commons), filled: filled) == nil, "a Commons find from another host is never shown")
        #expect(ArtistPhotoRules.photoURL(ArtistPhotoFind(template: "https://tracker.example/ye.jpg", kind: .tracker), filled: filled)?.absoluteString == "https://tracker.example/ye.jpg", "the tracker's photo is used as found")
        #expect(ArtistPhotoRules.photoURL(ArtistPhotoFind(template: "http://tracker.example/ye.jpg", kind: .tracker), filled: filled) == nil, "a tracker photo comes only over https")
        #expect(ArtistPhotoRules.photoURL(ArtistPhotoFind(template: ArtistPhotoRules.noPhoto, kind: .tracker), filled: filled) == nil, "no photo shows nothing")
    }
}
