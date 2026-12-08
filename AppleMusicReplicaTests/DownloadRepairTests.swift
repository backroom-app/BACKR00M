import XCTest
@testable import Backroom

@MainActor
final class DownloadRepairTests: XCTestCase {
    private let tail = "/mobile/Containers/Data/Application/X/Documents/Queen/Album/01 - Song.m4a"

    private func stream(_ id: String) -> MediaItem {
        MediaItem(id: id, title: "Song", artistName: "Queen", albumTitle: "Album", albumArtistName: nil, duration: 200, artworkURL: nil,
                  source: .catalogTrack(provider: "apple", trackID: id, streamURL: URL(string: "https://example.com/\(id)")!))
    }

    private func repair(_ id: String, path: String) -> OfflineDownloadManager.DownloadBatchWrites.PendingRepair {
        .init(savedURL: URL(fileURLWithPath: path), cleanTitle: "Song", item: stream(id), repairedAlbum: "Album", repairedArt: nil)
    }

    func testARepairLandsOnTheScannedRowWhicheverWayTheFolderIsSpelled() {
        let scannedURL = URL(fileURLWithPath: "/private/var" + tail)
        let scanned = MediaItem(id: DatabaseStore.localID(scannedURL), title: "Song", artistName: "Queen", albumTitle: nil, albumArtistName: nil,
                                duration: 200, artworkURL: nil, source: .localFile(fileURL: scannedURL))
        let entries = [scannedURL.path: DatabaseStore.StoredEntry(modified: 0, item: scanned, version: DatabaseStore.databaseVersion)]
        let out = OfflineDownloadManager.applyingBatchWrites(to: entries, repairs: [repair("a", path: "/var" + tail)], retiredIDs: [],
                                                             isCancelled: { _ in false })
        XCTAssertEqual(Array(out.keys), [scannedURL.path])
        XCTAssertEqual(out[scannedURL.path]?.item.albumTitle, "Album")
    }

    func testOneDownloadSwapsTheStreamRowForTheFileRowInOneWrite() {
        let streamed = stream("a")
        let entries = [streamed.id: DatabaseStore.StoredEntry(modified: 0, item: streamed, version: DatabaseStore.databaseVersion)]
        let out = OfflineDownloadManager.applyingBatchWrites(to: entries, repairs: [repair("a", path: "/private/var" + tail)],
                                                             retiredIDs: [streamed.id], isCancelled: { _ in false })
        XCTAssertEqual(Array(out.keys), ["/private/var" + tail])
        XCTAssertEqual(out["/private/var" + tail]?.item.albumTitle, "Album")
        XCTAssertEqual(out["/private/var" + tail]?.item.source.isLocalFile, true)
    }

    func testOneDownloadPutsItsTagEditsOnARowARescanAlreadyMadeForItsFile() {
        let fileURL = URL(fileURLWithPath: "/private/var" + tail)
        let scanned = MediaItem(id: DatabaseStore.localID(fileURL), title: "Song", artistName: "Queen", albumTitle: "File Album",
                                albumArtistName: nil, duration: 200, artworkURL: nil, source: .localFile(fileURL: fileURL))
        let entries = [fileURL.path: DatabaseStore.StoredEntry(modified: 7, item: scanned, version: DatabaseStore.databaseVersion,
                                                               ownTags: DatabaseStore.OwnTags(scanned))]
        let edits = [DatabaseStore.canonicalOverrideKey(fileURL.path): DatabaseStore.TagOverride(albumTitle: "Download Album")]
        let batch = OfflineDownloadManager.applyingBatchWrites(to: entries, repairs: [repair("a", path: fileURL.path)], retiredIDs: [],
                                                               isCancelled: { _ in false })
        XCTAssertEqual(batch[fileURL.path]?.item.albumTitle, "File Album")
        let one = OfflineDownloadManager.applyingBatchWrites(to: entries, repairs: [repair("a", path: fileURL.path)], retiredIDs: [],
                                                             overrides: edits, isCancelled: { _ in false })
        XCTAssertEqual(one[fileURL.path]?.item.albumTitle, "Download Album")
        XCTAssertEqual(one[fileURL.path]?.item.id, scanned.id)
        XCTAssertEqual(one[fileURL.path]?.modified, 7)
    }

    func testASongDeletedDuringItsDownloadGetsNoRow() {
        let out = OfflineDownloadManager.applyingBatchWrites(
            to: [:], repairs: [repair("kept", path: "/private/var/kept.m4a"), repair("deleted", path: "/private/var/deleted.m4a")],
            retiredIDs: [], isCancelled: { $0 == "deleted" })
        XCTAssertEqual(Array(out.keys), ["/private/var/kept.m4a"])
    }
}
