import Testing
@testable import BackroomCore

struct AlbumEditionKeyTests {
    @Test func editionWordsInBracketsAreDropped() {
        #expect(AlbumEditionKey.key("Blue (Deluxe Edition)") == AlbumEditionKey.key("Blue"))
        #expect(AlbumEditionKey.key("Blue [Remastered]") == AlbumEditionKey.key("Blue"))
        #expect(AlbumEditionKey.key("Blue (20th Anniversary Edition)") == AlbumEditionKey.key("Blue"))
    }

    @Test func separateRecordWordsAreKept() {
        #expect(AlbumEditionKey.key("Blue (Live)") != AlbumEditionKey.key("Blue"))
        #expect(AlbumEditionKey.key("Blue (Live Deluxe)") != AlbumEditionKey.key("Blue"))
        #expect(AlbumEditionKey.key("Blue (Remixes)") != AlbumEditionKey.key("Blue"))
    }

    @Test func onlyTheLastDashPartIsReadAsAnEdition() {
        #expect(AlbumEditionKey.key("Title - Part 2 - Deluxe") == AlbumEditionKey.key("Title - Part 2"))
        #expect(AlbumEditionKey.key("Title - Deluxe Edition") == AlbumEditionKey.key("Title"))
        #expect(AlbumEditionKey.key("Title - Live") != AlbumEditionKey.key("Title"))
    }

    @Test func theKeyIsLettersAndNumbersOnly() {
        #expect(AlbumEditionKey.key("Vol. 1 (Deluxe)") == "vol1")
        #expect(AlbumEditionKey.key("Blue (Deluxe") != AlbumEditionKey.key("Blue"))
    }
}
