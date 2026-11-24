import XCTest
@testable import Backroom

final class FavoritesKeyTests: XCTestCase {
    func testSameSongInTwoContainersSharesOneKey() {
        let old = "local./var/mobile/Containers/Data/Application/AAAA-1111/Documents/Artist/Album/Song.mp3"
        let new = "local./var/mobile/Containers/Data/Application/BBBB-2222/Documents/Artist/Album/Song.mp3"
        XCTAssertEqual(FavoritesStore.stableKey(old), FavoritesStore.stableKey(new))
    }

    func testStreamedIDsPassThrough() {
        XCTAssertEqual(FavoritesStore.stableKey("catalog.123"), "catalog.123")
    }
}
