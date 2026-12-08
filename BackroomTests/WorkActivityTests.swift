import XCTest
@testable import Backroom

@MainActor
final class WorkActivityTests: XCTestCase {
    private var feed: ActivityFeed { ActivityFeed.shared }

    private func recent(_ title: String) -> ActivityRow? {
        feed.refresh()
        return feed.recent.first { $0.title == title }
    }

    func testSameSubjectFoldsIntoOneRowWithACount() {
        let song = "Fold \(UUID().uuidString)"
        for _ in 0..<3 { Activity.note(.library, "Favorite", .text(song)) }
        let row = recent("Library: Favorite \(song)")
        XCTAssertEqual(row?.count, 3)
        XCTAssertEqual(feed.recent.filter { $0.title == "Library: Favorite \(song)" }.count, 1)
    }

    func testArtworkOfOneAlbumFoldsAcrossDiscsAndSizes() {
        let album = "Album \(UUID().uuidString)"
        let folder = "/tmp/Artwork/"
        Activity.note(.artwork, "", .artwork(folder + "\(album) - Disc 1 - abc.jpg"))
        Activity.note(.artwork, "", .artwork(folder + "\(album) - Disc 2 - def.jpg"))
        Activity.note(.artwork, "", .artwork(folder + "\(album) - Disc 1 - abc.jpg"))
        XCTAssertEqual(recent("Artwork: \(album)")?.count, 3)
    }

    func testRunningWorkShowsEachSubjectOnceThenMovesToRecent() {
        let name = "Run \(UUID().uuidString).json"
        let first = Activity.begin(.saving, "", .text(name))
        let second = Activity.begin(.saving, "", .text(name))
        feed.refresh()
        XCTAssertEqual(feed.running.filter { $0.title == "Saving \(name)" }.count, 1)
        XCTAssertEqual(feed.running.first { $0.title == "Saving \(name)" }?.count, 2)
        Activity.end(first)
        Activity.end(second)
        feed.refresh()
        XCTAssertFalse(feed.running.contains { $0.title == "Saving \(name)" })
        XCTAssertEqual(recent("Saving \(name)")?.count, 2)
    }

    func testScanReportsAlbumNamesAndProgress() {
        let tag = UUID().uuidString
        Activity.scanStarted()
        Activity.scanPlanned(total: 3)
        Activity.scanned("/Music/Album A \(tag)/01.mp3")
        feed.refresh()
        XCTAssertEqual(feed.scan?.album, "Album A \(tag)")
        XCTAssertEqual(feed.scan?.done, 1)
        XCTAssertEqual(feed.scan?.total, 3)
        XCTAssertTrue(feed.running.contains { $0.title == "Scanning Album A \(tag)" && $0.detail == "1 of 3 songs" })
        Activity.scanned("/Music/Album A \(tag)/02.mp3")
        Activity.scanned("/Music/Album B \(tag)/01.mp3")
        XCTAssertEqual(recent("Scanned Album A \(tag)")?.detail, "2 songs")
        Activity.scanEnded()
        feed.refresh()
        XCTAssertNil(feed.scan)
        XCTAssertNotNil(feed.scanFinished)
        XCTAssertEqual(recent("Scanned Album B \(tag)")?.detail, "1 song")
    }

    func testStoreMissShowsTheStoreNameAndAHitDoesNot() async throws {
        let name = "TestStore\(UUID().uuidString.prefix(8))"
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        let store = Store<String, Int>(StorePolicy(name: name, version: 1, memoryLimit: 4,
                                                   isFresh: { _, _ in true }),
                                       directory: directory)
        _ = try await store.value("answer") { _ in 42 }
        XCTAssertEqual(recent("Loading \(name): answer")?.count, 1)
        _ = try await store.value("answer") { _ in 42 }
        _ = store.cached("answer")
        XCTAssertEqual(recent("Loading \(name): answer")?.count, 1)
        let row = feed.caches.first { $0.name == name }
        XCTAssertEqual(row?.entries, 1)
        XCTAssertEqual(row?.misses, 1)
        XCTAssertEqual(row?.hits, 2)
        try? FileManager.default.removeItem(at: directory)
    }

    func testRecentListIsCappedNewestFirst() {
        for n in 0..<(Activity.limit + 20) {
            Activity.note(.library, "Capped", .text("\(n)"))
        }
        feed.refresh()
        XCTAssertEqual(feed.recent.count, Activity.limit)
        XCTAssertEqual(feed.recent.first?.title, "Library: Capped \(Activity.limit + 19)")
    }

    func testWorkJobsAreNotListed() async {
        _ = await Work.background { 1 }
        Work.io.write {}
        Work.io.flushBlocking()
        feed.refresh()
        XCTAssertFalse(feed.recent.contains { $0.title.contains("WorkActivityTests") })
    }
    func testSubjectNames() {
        XCTAssertEqual(ActivitySubject.url(URL(fileURLWithPath: "/tmp/x/Favorites.json")).text, "Favorites.json")
        XCTAssertEqual(ActivitySubject.artwork("/x/Cover.jpg").text, "Cover")
        XCTAssertEqual(ActivitySubject.artwork("/x/Album - Disc 2 - abc.jpg").text, "Album")
    }

    func testLibraryAndLyricsTitles() {
        let name = UUID().uuidString
        Activity.note(.library, "Merging", .text(name))
        Activity.note(.library, "Album list updated", .text(""))
        Activity.note(.lyrics, "", .text(name))
        XCTAssertNotNil(recent("Library: Merging \(name)"))
        XCTAssertNotNil(recent("Library: Album list updated"))
        XCTAssertNotNil(recent("Lyrics: \(name)"))
    }

    func testScanRowBeforeTheFirstSong() {
        Activity.scanStarted()
        feed.refresh()
        let row = feed.running.first { $0.title == "Checking the library folder" }
        XCTAssertNotNil(row)
        XCTAssertNil(row?.detail)
        Activity.scanEnded()
    }

    func testDuringPassesValueAndErrorThrough() {
        struct Boom: Error {}
        let ok = "During ok \(UUID().uuidString)"
        let bad = "During bad \(UUID().uuidString)"
        XCTAssertEqual(Activity.during(.saving, "", .text(ok)) { 7 }, 7)
        XCTAssertThrowsError(try Activity.during(.saving, "", .text(bad)) { () throws -> Int in throw Boom() })
        feed.refresh()
        XCTAssertEqual(recent("Saving \(ok)")?.count, 1)
        XCTAssertEqual(recent("Saving \(bad)")?.count, 1)
        XCTAssertFalse(feed.running.contains { $0.title == "Saving \(ok)" || $0.title == "Saving \(bad)" })
    }

    func testImageCacheIsListed() {
        feed.refresh()
        XCTAssertEqual(feed.caches.filter { $0.name == "Images" }.count, 1)
    }
}
