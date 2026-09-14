import XCTest
@testable import AppleMusicReplica

/// The incremental scanner's diff rules — pure once `planScan` is fed the
/// folder's URLs + modification times. These are the behaviors the review
/// wanted locked: untouched files are skipped, mtime changes or parser
/// version bumps re-parse, and vanished files drop their rows.
final class ScanDiffTests: XCTestCase {
    private func entry(_ path: String,
                       modified: TimeInterval,
                       version: Int? = DatabaseStore.databaseVersion) -> DatabaseStore.StoredEntry {
        let url = URL(fileURLWithPath: path)
        let item = MediaItem(
            id: "local.\(path)",
            title: "Track",
            artistName: "Artist",
            albumTitle: "Album",
            albumArtistName: nil,
            duration: 180,
            artworkURL: nil,
            source: .localFile(fileURL: url)
        )
        return DatabaseStore.StoredEntry(modified: modified, item: item, version: version)
    }

    func testUntouchedFilesAreSkipped() {
        let url = URL(fileURLWithPath: "/music/a.mp3")
        let plan = LibraryScanner.planScan(
            urls: [url],
            modifiedTimes: ["/music/a.mp3": 100],
            oldEntries: ["/music/a.mp3": entry("/music/a.mp3", modified: 100)]
        )
        XCTAssertTrue(plan.toParse.isEmpty)
        XCTAssertTrue(plan.removedPaths.isEmpty)
    }

    func testNewFileIsParsed() {
        let url = URL(fileURLWithPath: "/music/new.m4a")
        let plan = LibraryScanner.planScan(
            urls: [url],
            modifiedTimes: ["/music/new.m4a": 5],
            oldEntries: [:]
        )
        XCTAssertEqual(plan.toParse, [url])
    }

    func testModifiedFileIsReparsed() {
        let url = URL(fileURLWithPath: "/music/a.mp3")
        let plan = LibraryScanner.planScan(
            urls: [url],
            modifiedTimes: ["/music/a.mp3": 200], // file touched since row wrote
            oldEntries: ["/music/a.mp3": entry("/music/a.mp3", modified: 100)]
        )
        XCTAssertEqual(plan.toParse, [url])
    }

    func testParserVersionBumpReparsesEvenIfMtimeUnchanged() {
        let url = URL(fileURLWithPath: "/music/a.mp3")
        let stale = entry("/music/a.mp3", modified: 100, version: nil) // old parser
        let plan = LibraryScanner.planScan(
            urls: [url],
            modifiedTimes: ["/music/a.mp3": 100], // identical mtime
            oldEntries: ["/music/a.mp3": stale]
        )
        XCTAssertEqual(plan.toParse, [url], "Older-parser rows must re-parse")
    }

    func testVanishedFileDropsItsRow() {
        let gone = URL(fileURLWithPath: "/music/gone.flac")
        let plan = LibraryScanner.planScan(
            urls: [],
            modifiedTimes: [:],
            oldEntries: ["/music/gone.flac": entry("/music/gone.flac", modified: 100)]
        )
        XCTAssertEqual(plan.removedPaths, ["/music/gone.flac"])
        XCTAssertTrue(plan.toParse.isEmpty)
    }

    func testMixedScan() {
        let keep = URL(fileURLWithPath: "/music/keep.mp3")
        let edited = URL(fileURLWithPath: "/music/edited.m4a")
        let fresh = URL(fileURLWithPath: "/music/fresh.flac")
        let plan = LibraryScanner.planScan(
            urls: [keep, edited, fresh],
            modifiedTimes: [
                "/music/keep.mp3": 10,
                "/music/edited.m4a": 55,
                "/music/fresh.flac": 1,
            ],
            oldEntries: [
                "/music/keep.mp3": entry("/music/keep.mp3", modified: 10),      // untouched
                "/music/edited.m4a": entry("/music/edited.m4a", modified: 40),  // changed
                "/music/gone.flac": entry("/music/gone.flac", modified: 99),    // vanished
            ]
        )
        XCTAssertEqual(plan.toParse.map(\.path), ["/music/edited.m4a", "/music/fresh.flac"])
        XCTAssertEqual(plan.removedPaths, ["/music/gone.flac"])
    }
}
