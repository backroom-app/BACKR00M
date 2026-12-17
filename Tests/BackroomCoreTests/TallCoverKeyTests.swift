import Foundation
import Testing
@testable import BackroomCore

struct TallCoverKeyTests {
    @Test func sameAlbumKeepsOneKey() {
        let solo = TallCoverKey.of(album: "Views", artist: "Drake", disc: 1, animated: true)
        #expect(TallCoverKey.of(album: "Views", artist: "Drake, Future", disc: 1, animated: true) == solo, "a featured artist on one song keeps the album's cover")
        #expect(TallCoverKey.of(album: "Views", artist: "Drake feat. Rihanna", disc: 1, animated: true) == solo)
        #expect(TallCoverKey.of(album: "views", artist: "drake", disc: 1, animated: true) == solo, "case does not split an album")
    }

    @Test func eachDiscHasItsOwnKey() {
        let one = TallCoverKey.of(album: "Views", artist: "Drake", disc: 1, animated: true)
        #expect(TallCoverKey.of(album: "Views", artist: "Drake", disc: 2, animated: true) != one, "a disc with its own cover shows that disc's cover")
        #expect(TallCoverKey.of(album: "Views", artist: "Drake, Future", disc: 2, animated: true) == TallCoverKey.of(album: "Views", artist: "Drake", disc: 2, animated: true), "songs on one disc keep one cover")
    }

    @Test func otherAlbumsAndSettingsChangeTheKey() {
        let views = TallCoverKey.of(album: "Views", artist: "Drake", disc: 1, animated: true)
        #expect(TallCoverKey.of(album: "Scorpion", artist: "Drake", disc: 1, animated: true) != views)
        #expect(TallCoverKey.of(album: "Views", artist: "Future", disc: 1, animated: true) != views)
        #expect(TallCoverKey.of(album: "Views", artist: "Drake", disc: 1, animated: false) != views, "turning animated covers off looks again")
        #expect(TallCoverKey.of(album: nil, artist: "Drake", disc: 1, animated: true) != views)
        #expect(TallCoverKey.of(album: nil, artist: "Drake", disc: 1, animated: true) == TallCoverKey.of(album: "", artist: "Future", disc: 2, animated: true), "no album is one key")
    }
}
