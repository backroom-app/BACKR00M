import Foundation
import Testing
@testable import BackroomCore

struct AlbumCoverChoiceTests {
    let tall = URL(fileURLWithPath: "/motion/tall.mp4")
    let other = URL(fileURLWithPath: "/motion/other.mp4")

    @Test func everySongOfAnAlbumHasOneKey() {
        let first = AlbumCoverChoice.albumKey(title: "Graduation", albumArtist: "Kanye West", artist: "Kanye West")
        let featured = AlbumCoverChoice.albumKey(title: "Graduation", albumArtist: nil, artist: "Kanye West feat. T-Pain")
        #expect(first != nil && first == featured, "a featured artist on one song does not make it another album (owner #43)")
        #expect(AlbumCoverChoice.albumKey(title: " ", albumArtist: nil, artist: "A") == nil)
        #expect(AlbumCoverChoice.albumKey(title: "Graduation", albumArtist: "", artist: "Kanye West") == first)
        #expect(AlbumCoverChoice.albumKey(title: "Yeezus", albumArtist: "Kanye West", artist: "Kanye West") != first)
    }

    @Test func theSameAlbumKeepsItsTallCoverWhileTheNextSongLooksItUp() {
        #expect(AlbumCoverChoice.tall(shown: tall, shownAlbum: "a", album: "a", found: nil) == tall,
                "no square flash between songs of one album")
        #expect(AlbumCoverChoice.tall(shown: tall, shownAlbum: "a", album: "a", found: other) == other)
        #expect(AlbumCoverChoice.tall(shown: tall, shownAlbum: "a", album: "b", found: nil) == nil, "another album drops it")
        #expect(AlbumCoverChoice.tall(shown: tall, shownAlbum: nil, album: nil, found: nil) == nil)
    }
}
