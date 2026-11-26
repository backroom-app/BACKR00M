import XCTest
@testable import Backroom

final class DownloadFileNameTests: XCTestCase {
    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    func testTwoDownloadsOfTheSameNameGetTwoFiles() throws {
        let wanted = try folder().appendingPathComponent("01 - Intro.m4a")
        let first = OfflineDownloadManager.reserveDownloadFile(wanted)
        let second = OfflineDownloadManager.reserveDownloadFile(wanted)
        defer { OfflineDownloadManager.releaseDownloadFile(first); OfflineDownloadManager.releaseDownloadFile(second) }
        XCTAssertEqual(first.lastPathComponent, "01 - Intro.m4a")
        XCTAssertEqual(second.lastPathComponent, "01 - Intro 2.m4a")
    }

    func testADownloadNeverReplacesAFileThatIsAlreadyThere() throws {
        let wanted = try folder().appendingPathComponent("01 - Intro.m4a")
        try Data("mine".utf8).write(to: wanted)
        let got = OfflineDownloadManager.reserveDownloadFile(wanted)
        defer { OfflineDownloadManager.releaseDownloadFile(got) }
        XCTAssertEqual(got.lastPathComponent, "01 - Intro 2.m4a")
    }

    func testAFinishedReservationFreesTheName() throws {
        let wanted = try folder().appendingPathComponent("01 - Intro.m4a")
        OfflineDownloadManager.releaseDownloadFile(OfflineDownloadManager.reserveDownloadFile(wanted))
        let again = OfflineDownloadManager.reserveDownloadFile(wanted)
        defer { OfflineDownloadManager.releaseDownloadFile(again) }
        XCTAssertEqual(again.lastPathComponent, "01 - Intro.m4a")
    }
}
