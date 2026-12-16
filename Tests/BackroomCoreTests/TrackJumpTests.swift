import Foundation
import Testing
@testable import BackroomCore

struct TrackJumpTests {
    @Test func aCatalogAlbumOpensAtOnceAndLooksUpAfter() {
        #expect(TrackJump.album(inLibrary: false, storeID: "1440857781") == .openThenLookUp,
                "Go to Album on a catalog song pushes the page at once and finds the album on it, never waits for the lookup first")
    }

    @Test func aCatalogArtistOpensAtOnceAndLooksUpAfter() {
        #expect(TrackJump.artist(inLibrary: false, storeID: "1440857781", name: "Drake") == .openThenLookUp,
                "Go to Artist on a catalog song pushes the page at once and finds the artist on it")
    }

    @Test func libraryPagesOpenAsBefore() {
        #expect(TrackJump.album(inLibrary: true, storeID: "1") == .library)
        #expect(TrackJump.artist(inLibrary: true, storeID: nil, name: "Drake") == .library)
    }

    @Test func anArtistWithNoStoreIDOpensByName() {
        #expect(TrackJump.artist(inLibrary: false, storeID: nil, name: " Drake ") == .byName("Drake"),
                "a module or tracker song's artist opens the artist page by name instead of doing nothing")
        #expect(TrackJump.artist(inLibrary: false, storeID: "", name: "Drake") == .byName("Drake"))
        #expect(TrackJump.artist(inLibrary: false, storeID: nil, name: "  ") == .nothing)
    }

    @Test func anAlbumWithNothingToFindItByStaysPut() {
        #expect(TrackJump.album(inLibrary: false, storeID: nil) == .nothing)
        #expect(TrackJump.album(inLibrary: false, storeID: "") == .nothing)
    }
}
