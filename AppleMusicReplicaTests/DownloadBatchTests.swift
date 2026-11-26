import XCTest
@testable import Backroom

@MainActor
final class DownloadBatchTests: XCTestCase {
    private let first = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    private let second = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!

    func testTheStatusStaysWhileAnotherBatchRuns() {
        var lines = BatchStatusLines()
        lines.set("Downloading A (0/3)…", for: first)
        lines.set("Downloading B (0/2)…", for: second)
        lines.set(nil, for: first)
        XCTAssertEqual(lines.shown, "Downloading B (0/2)…")
        lines.set("Downloading B (1/2)…", for: second)
        XCTAssertEqual(lines.shown, "Downloading B (1/2)…")
        lines.set(nil, for: second)
        XCTAssertNil(lines.shown)
    }

    private func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: "Al", albumArtistName: nil, duration: 200, artworkURL: nil,
                  source: .catalogTrack(provider: "apple", trackID: id, streamURL: URL(string: "https://example.com/\(id)")!))
    }

    func testFailedSongsStaySavedForTheNextLaunch() {
        let batch = OfflineDownloadManager.PendingBatch(id: first, label: "Album", items: [song("a"), song("b"), song("c")])
        let left = OfflineDownloadManager.remainingBatch(batch, failedIDs: ["a", "c"])
        XCTAssertEqual(left?.items.map(\.id), ["a", "c"])
        XCTAssertEqual(left?.id, first)
        XCTAssertEqual(left?.attempts, 1)
        XCTAssertNil(OfflineDownloadManager.remainingBatch(batch, failedIDs: []))
    }

    func testASongThatKeepsFailingIsDroppedAfterThreeTries() {
        let batch = OfflineDownloadManager.PendingBatch(id: first, label: "Album", items: [song("a")], attempts: 2)
        XCTAssertNil(OfflineDownloadManager.remainingBatch(batch, failedIDs: ["a"]))
    }

    func testLaunchResumesOnlyBatchesTheUserStarted() {
        var automatic = OfflineDownloadManager.PendingBatch(id: first, label: "Library", items: [song("a")])
        automatic.automatic = true
        let mine = OfflineDownloadManager.PendingBatch(id: second, label: "Album", items: [song("b")])
        for on in [true, false] {
            XCTAssertEqual(OfflineDownloadManager.resumable([automatic, mine], autoDownloadOn: on).map(\.id), [second])
        }
    }

    func testAFailedTryWhileOfflineIsNotCounted() {
        let batch = OfflineDownloadManager.PendingBatch(id: first, label: "Album", items: [song("a")], attempts: 2)
        let left = OfflineDownloadManager.remainingBatch(batch, failedIDs: ["a"], online: false)
        XCTAssertEqual(left?.items.map(\.id), ["a"])
        XCTAssertEqual(left?.attempts, 2)
    }
}
