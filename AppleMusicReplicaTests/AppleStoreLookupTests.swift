import XCTest
@testable import Backroom

@MainActor
final class AppleStoreLookupTests: XCTestCase {
    private var folder: URL!

    override func setUp() {
        super.setUp()
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("AppleStoreLookupTests-\(UUID().uuidString)")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: folder)
        super.tearDown()
    }

    private let song: [String: Any] = ["kind": "song", "trackId": 11, "trackName": "Song",
                                       "artistName": "Artist", "previewUrl": "https://example.com/11.m4a"]

    private func lookup(freshFor: TimeInterval, ask: @escaping AppleStoreLookup.Ask) -> AppleStoreLookup {
        let store = Store<String, MediaItem?>(StorePolicy(name: "AppleStoreLookupTests", version: 1, memoryLimit: 10,
                                                         isFresh: { _, age in age < freshFor }), directory: folder)
        return AppleStoreLookup(items: store, ask: ask)
    }

    func testFailedRefreshKeepsTheSavedRow() async {
        var calls = 0
        let song = song
        let lookup = lookup(freshFor: 0) { _ in
            calls += 1
            if calls > 1 { throw URLError(.notConnectedToInternet) }
            return [song]
        }
        _ = await lookup.rows(for: ["11"])
        let again = await lookup.rows(for: ["11"])
        XCTAssertEqual(calls, 2)
        XCTAssertEqual(again.map(\.title), ["Song"])
    }

    func testSongAppleLeavesOutIsAskedOnce() async {
        var calls = 0
        let lookup = lookup(freshFor: 60 * 60) { _ in
            calls += 1
            return []
        }
        _ = await lookup.rows(for: ["11"])
        let again = await lookup.rows(for: ["11"])
        XCTAssertEqual(calls, 1)
        XCTAssertEqual(again.count, 0)
    }
}
