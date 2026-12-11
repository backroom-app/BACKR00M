import Foundation
import Testing
@testable import BackroomCore

struct AlbumFactsKeptTests {
    @Test func worthKeeping() {
        #expect(!AlbumFactsRules.worthKeeping(notes: nil, artworkURL: nil), "an album whose web lookup failed is asked again, not saved with no description")
        #expect(AlbumFactsRules.worthKeeping(notes: "About this album", artworkURL: nil), "a description is saved")
        #expect(AlbumFactsRules.worthKeeping(notes: nil, artworkURL: "https://example.com/cover.jpg"), "a page that answered with only a cover is saved")
    }
}
