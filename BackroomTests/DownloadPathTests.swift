import XCTest
@testable import Backroom

final class DownloadPathTests: XCTestCase {
    func testNamesStartingWithADotStayVisible() {
        XCTAssertFalse(OfflineDownloadManager.sanitizePathComponent("...And Justice for All").hasPrefix("."))
        XCTAssertFalse(OfflineDownloadManager.sanitizePathComponent(".hidden").hasPrefix("."))
        XCTAssertEqual(OfflineDownloadManager.sanitizePathComponent(".."), "Untitled")
        XCTAssertEqual(OfflineDownloadManager.sanitizePathComponent("Alien"), "Alien")
    }

    func testArtistFoldersNeverTakeTheAppsOwnFolders() {
        for name in ["Archive", "Favorites", "Artwork", "Lyrics", "archive"] {
            XCTAssertNotEqual(OfflineDownloadManager.artistFolderName(name).lowercased(), name.lowercased())
        }
        XCTAssertEqual(OfflineDownloadManager.artistFolderName("Arca"), "Arca")
    }

    func testLongNamesFitTheFileNameLimit() {
        let long = String(repeating: "あ", count: 90)
        XCTAssertLessThanOrEqual(OfflineDownloadManager.sanitizePathComponent(long).utf8.count, 200)
        XCTAssertTrue(long.hasPrefix(OfflineDownloadManager.sanitizePathComponent(long)))
        XCTAssertEqual(OfflineDownloadManager.sanitizePathComponent(String(repeating: "a", count: 90)).count, 90)
    }
}
