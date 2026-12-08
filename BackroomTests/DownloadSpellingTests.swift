import XCTest
@testable import Backroom

final class DownloadSpellingTests: XCTestCase {
    private func song(_ path: String) -> MediaItem {
        MediaItem(id: "local.\(path)", title: "Song", artistName: "A", albumTitle: "Al", albumArtistName: nil,
                  duration: 1, artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: path)))
    }

    func testADownloadIsRecognisedWhicheverWayTheFolderIsSpelled() {
        let index: Set<String> = ["/var/mobile/Containers/Data/Application/X/Documents/Queen/Album/01 - Song.m4a"]
        let row = song("/private/var/mobile/Containers/Data/Application/X/Documents/Queen/Album/01 - Song.m4a")
        XCTAssertEqual(row.sourceState(downloadedPaths: index), .streamed)
        XCTAssertEqual(LocalAlbum(id: "a", title: "Album", artistName: "Queen", artworkURL: nil, tracks: [row])
            .sourceState(downloadedPaths: index), .streamed)
    }

    func testOwnFilesStayLocal() {
        let row = song("/private/var/mobile/Containers/Data/Application/X/Documents/Mine/a.flac")
        XCTAssertEqual(row.sourceState(downloadedPaths: []), .localOnly)
    }
}
