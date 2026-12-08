import XCTest
@testable import Backroom

final class FLACTagTests: XCTestCase {
    func testFlacTagsAreReadFromTheFile() async throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("flac")
        try FLACFixture.file(silentFrames: 2, loudFrames: 20, comments: [
            "TITLE=Bohemian Rhapsody", "ARTIST=Queen", "ALBUM=A Night at the Opera", "ALBUMARTIST=Queen",
            "TRACKNUMBER=11/12", "DISCNUMBER=2", "GENRE=Rock", "DATE=1975-10-31",
        ]).write(to: url)
        let item = try await LibraryScanner.track(for: url, fallbackTitle: "file name")
        XCTAssertEqual(item.title, "Bohemian Rhapsody")
        XCTAssertEqual(item.artistName, "Queen")
        XCTAssertEqual(item.albumTitle, "A Night at the Opera")
        XCTAssertEqual(item.albumArtistName, "Queen")
        XCTAssertEqual(item.trackNumber, 11)
        XCTAssertEqual(item.discNumber, 2)
        XCTAssertEqual(item.genre, "Rock")
        XCTAssertEqual(item.year, 1975)
    }
}
