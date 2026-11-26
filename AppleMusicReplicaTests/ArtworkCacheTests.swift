import XCTest
@testable import Backroom

final class ArtworkCacheTests: XCTestCase {
    private func shrunk(_ text: String, _ pixels: Int) -> String {
        ArtworkCache.shrunkForFetch(URL(string: text)!, pixels: pixels).absoluteString
    }

    func testShrunkForFetchShrinksOnlyKnownHosts() {
        let apple = "https://is1-ssl.mzstatic.com/image/thumb/a/b.jpg/"
        XCTAssertEqual(shrunk(apple + "1200x1200bb.jpg", 168), apple + "200x200bb.jpg")
        XCTAssertEqual(shrunk(apple + "1200x630cw.jpg", 600), apple + "600x315cw.jpg")
        XCTAssertEqual(shrunk(apple + "1200x1200bb.jpg", 10), apple + "100x100bb.jpg")
        XCTAssertEqual(shrunk(apple + "100x100bb.jpg", 600), apple + "100x100bb.jpg")
        let deezer = "https://cdn-images.dzcdn.net/images/cover/abc/"
        XCTAssertEqual(shrunk(deezer + "1000x1000-000000-80-0-0.jpg", 168), deezer + "200x200-000000-80-0-0.jpg")
        XCTAssertEqual(shrunk("https://example.com/1200x1200bb.jpg", 168), "https://example.com/1200x1200bb.jpg")
    }
}
