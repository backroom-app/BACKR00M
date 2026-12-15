import Foundation
import Testing
@testable import BackroomCore

struct DiscCoverTests {
    private func t(_ disc: Int, _ cover: String?) -> DiscCover.Track { DiscCover.Track(disc: disc, cover: cover) }

    @Test func discWithItsOwnCoverShowsIt() {
        let tracks = [t(1, "a.jpg"), t(1, "a.jpg"), t(2, "b.jpg")]
        #expect(DiscCover.ownsCover(disc: 2, tracks: tracks), "owner: if a disc has a different cover, show that disc's cover")
    }

    @Test func sameCoverIsTheAlbumsCover() {
        let tracks = [t(1, "a.jpg"), t(2, "a.jpg")]
        #expect(!DiscCover.ownsCover(disc: 2, tracks: tracks), "same cover on every disc: the album's cover, moving one included")
        #expect(!DiscCover.ownsCover(disc: 1, tracks: [t(1, "a.jpg"), t(2, "b.jpg")]), "the first disc is the album's cover")
    }

    @Test func missingCoversNeverCountAsOwn() {
        #expect(!DiscCover.ownsCover(disc: 2, tracks: [t(1, "a.jpg"), t(2, nil)]))
        #expect(!DiscCover.ownsCover(disc: 2, tracks: [t(1, nil), t(2, "b.jpg")]), "with no other cover the disc's is the album's")
        #expect(!DiscCover.ownsCover(disc: 3, tracks: [t(1, "a.jpg"), t(2, "b.jpg")]))
        #expect(!DiscCover.ownsCover(disc: 2, tracks: []))
    }
}
