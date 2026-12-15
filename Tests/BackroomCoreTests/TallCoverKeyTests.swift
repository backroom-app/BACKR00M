import Foundation
import Testing
@testable import BackroomCore

struct TallCoverKeyTests {
    @Test func sameAlbumKeepsOneKey() {
        let solo = TallCoverKey.of(album: "Views", artist: "Drake", animated: true)
        #expect(TallCoverKey.of(album: "Views", artist: "Drake, Future", animated: true) == solo, "a featured artist on one song keeps the album's cover")
        #expect(TallCoverKey.of(album: "Views", artist: "Drake feat. Rihanna", animated: true) == solo)
        #expect(TallCoverKey.of(album: "views", artist: "drake", animated: true) == solo, "case does not split an album")
    }

    @Test func otherAlbumsAndSettingsChangeTheKey() {
        let views = TallCoverKey.of(album: "Views", artist: "Drake", animated: true)
        #expect(TallCoverKey.of(album: "Scorpion", artist: "Drake", animated: true) != views)
        #expect(TallCoverKey.of(album: "Views", artist: "Future", animated: true) != views)
        #expect(TallCoverKey.of(album: "Views", artist: "Drake", animated: false) != views, "turning animated covers off looks again")
        #expect(TallCoverKey.of(album: nil, artist: "Drake", animated: true) != views)
        #expect(TallCoverKey.of(album: nil, artist: "Drake", animated: true) == TallCoverKey.of(album: "", artist: "Future", animated: true), "no album is one key")
    }
}
