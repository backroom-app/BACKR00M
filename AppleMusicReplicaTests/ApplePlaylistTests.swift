import XCTest
@testable import Backroom

final class ApplePlaylistTests: XCTestCase {
    private func page(_ json: String) -> String {
        #"<script type="application/json" id="serialized-server-data">"# + json + "</script>"
    }

    func testParseReadsTitleCuratorAndSongsOnce() {
        let json = #"{"data":[{"data":{"canonicalURL":"https://music.apple.com/us/playlist/x/pl.1","sections":["#
            + #"{"id":"playlist-detail-header-section - a","items":[{"title":"Hits","subtitleLinks":[{"title":"Apple Music"}]}]},"#
            + #"{"id":"track-list - b","items":["#
            + #"{"contentDescriptor":{"kind":"song","identifiers":{"storeAdamID":"1"}}},"#
            + #"{"contentDescriptor":{"kind":"song","identifiers":{"storeAdamID":"1"}}},"#
            + #"{"contentDescriptor":{"kind":"musicVideo","identifiers":{"storeAdamID":"9"}}},"#
            + #"{"contentDescriptor":{"kind":"song","identifiers":{"storeAdamID":"2"}}}]}]}}]}"#
        let parsed = ApplePlaylistStore.parse(page(json), id: "pl.1")
        XCTAssertEqual(parsed?.title, "Hits")
        XCTAssertEqual(parsed?.curator, "Apple Music")
        XCTAssertEqual(parsed?.trackIDs, ["1", "2"])
        XCTAssertEqual(parsed?.url?.absoluteString, "https://music.apple.com/us/playlist/x/pl.1")
    }

    func testParseWithoutHeaderOrSongsIsNil() {
        XCTAssertNil(ApplePlaylistStore.parse(page(#"{"data":[{"data":{"sections":[]}}]}"#), id: "pl.1"))
    }

    func testHeaderWithoutReadableSongsIsNil() {
        let json = #"{"data":[{"data":{"sections":["#
            + #"{"id":"playlist-detail-header-section - a","items":[{"title":"Hits"}]},"#
            + #"{"id":"track-list - b","items":[{"contentDescriptor":{"kind":"song"}}]}]}}]}"#
        XCTAssertNil(ApplePlaylistStore.parse(page(json), id: "pl.1"))
    }

    func testVideoOnlyPlaylistIsReadable() {
        let json = #"{"data":[{"data":{"sections":["#
            + #"{"id":"playlist-detail-header-section - a","items":[{"title":"Clips"}]},"#
            + #"{"id":"track-list - b","items":[{"contentDescriptor":{"kind":"musicVideo","identifiers":{"storeAdamID":"9"}}}]}]}}]}"#
        XCTAssertEqual(ApplePlaylistStore.parse(page(json), id: "pl.1")?.trackIDs, [])
    }

    func testPageWithoutTitleHasNoTitle() throws {
        let json = #"{"data":[{"data":{"sections":["#
            + #"{"id":"track-list - b","items":[{"contentDescriptor":{"kind":"song","identifiers":{"storeAdamID":"1"}}}]}]}}]}"#
        let parsed = try XCTUnwrap(ApplePlaylistStore.parse(page(json), id: "pl.1"))
        XCTAssertNil(parsed.title)
        XCTAssertEqual(parsed.trackIDs, ["1"])
    }
}
