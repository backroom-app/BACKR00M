import XCTest
@testable import Backroom

final class StorageBreakdownTests: XCTestCase {
    func testEachFolderLandsInItsCategory() {
        let cases: [(String, StorageCategory)] = [
            ("Documents/Queen/Innuendo/01 Innuendo.flac", .music),
            ("Documents/Favorites/Song.MP3", .music),
            ("Documents/Archive/Old Song.m4a", .music),
            ("Documents/Artwork/cover.jpg", .artwork),
            ("Documents/Artwork/Queen.json", .artwork),
            ("Documents/Lyrics/abc.json", .lyrics),
            ("Documents/Queen/Innuendo/01 Innuendo.lrc", .lyrics),
            ("Library/Caches/ArtistPages/x.json", .caches),
            ("Library/Caches/AnimatedArtwork/clip.mp4", .caches),
            ("Documents/Library Database.json", .saved),
            ("Documents/Playlists.json", .saved),
            ("Library/Application Support/AppData/backup/Playlists.json", .saved),
            ("Library/Application Support/AppData/manifest.json", .saved),
            ("Documents/Queen/Innuendo/cover.jpg", .other),
            ("tmp/upload.part", .other),
            ("Library/Preferences/app.plist", .other),
        ]
        for (path, expected) in cases {
            XCTAssertEqual(StorageBreakdown.category(of: path), expected, path)
        }
    }

    func testGroupingSumsSizesPerCategoryAndInTotal() {
        let breakdown = StorageBreakdown.group([
            ("Documents/A/1.flac", 300),
            ("Documents/A/2.mp3", 200),
            ("Documents/Artwork/a.jpg", 50),
            ("Library/Caches/x", 40),
            ("Documents/Playlists.json", 10),
        ])
        XCTAssertEqual(breakdown.total, 600)
        XCTAssertEqual(breakdown.size(of: .music), 500)
        XCTAssertEqual(breakdown.size(of: .artwork), 50)
        XCTAssertEqual(breakdown.size(of: .caches), 40)
        XCTAssertEqual(breakdown.size(of: .saved), 10)
        XCTAssertEqual(breakdown.size(of: .lyrics), 0)
        XCTAssertEqual(breakdown.size(of: .other), 0)
    }

    func testRowsListEveryCategoryLargestFirstWithShares() {
        let breakdown = StorageBreakdown.group([
            ("Documents/A/1.flac", 750),
            ("Library/Caches/x", 250),
        ])
        let rows = breakdown.rows
        XCTAssertEqual(rows.map(\.category).prefix(2), [.music, .caches])
        XCTAssertEqual(Set(rows.map(\.category)), Set(StorageCategory.allCases))
        XCTAssertEqual(rows[0].share, 0.75, accuracy: 0.0001)
        XCTAssertEqual(rows[1].share, 0.25, accuracy: 0.0001)
        XCTAssertEqual(rows.last?.share, 0)
    }

    func testEmptyAppHasZeroSharesNotNaN() {
        let rows = StorageBreakdown.group([]).rows
        XCTAssertEqual(rows.count, StorageCategory.allCases.count)
        XCTAssertTrue(rows.allSatisfy { $0.share == 0 })
    }

    func testLeadingSlashAndCaseDoNotChangeTheCategory() {
        XCTAssertEqual(StorageBreakdown.category(of: "/Documents/Lyrics/a.json"), .lyrics)
        XCTAssertEqual(StorageBreakdown.category(of: "Documents/x/Song.FLAC"), .music)
    }
    func testMeasureSortsARealFolderTree() throws {
        let home = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: home) }
        for path in ["Documents/A/1.mp3", "Documents/Playlists.json", "Library/Caches/x"] {
            let url = home.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(repeating: 1, count: 4096).write(to: url)
        }
        let breakdown = StorageBreakdown.measure(home: home)
        XCTAssertGreaterThan(breakdown.size(of: .music), 0)
        XCTAssertGreaterThan(breakdown.size(of: .saved), 0)
        XCTAssertGreaterThan(breakdown.size(of: .caches), 0)
        XCTAssertEqual(breakdown.size(of: .other), 0)
        XCTAssertEqual(breakdown.total, breakdown.size(of: .music) + breakdown.size(of: .saved) + breakdown.size(of: .caches))
        XCTAssertNotNil(breakdown.free)
    }
}
