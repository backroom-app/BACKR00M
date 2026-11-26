import XCTest
@testable import Backroom

@MainActor
final class StartPlaybackTests: XCTestCase {
    private func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "Queen", albumTitle: "A Night at the Opera",
                  albumArtistName: "Queen", duration: 200, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/\(id).m4a")),
                  discNumber: 1, trackNumber: 1, genre: nil, year: nil)
    }

    func testPlayStartsOnTheFirstSongThatIsStillThere() {
        let items = [song("gone"), song("here"), song("also")]
        let index = StartPlayback.firstIndex(in: items, shuffled: false, isMissing: { $0.id == "gone" })
        XCTAssertEqual(index, 1)
    }

    func testShuffleNeverStartsOnAMissingSong() {
        let items = [song("gone"), song("here")]
        for _ in 0..<50 {
            XCTAssertEqual(StartPlayback.firstIndex(in: items, shuffled: true, isMissing: { $0.id == "gone" }), 1)
        }
    }

    func testEverySongMissingStillStartsAtTheTop() {
        let items = [song("a"), song("b")]
        XCTAssertEqual(StartPlayback.firstIndex(in: items, shuffled: false, isMissing: { _ in true }), 0)
    }

    func testPlayTurnsShuffleOffAndShuffleTurnsItOn() {
        XCTAssertEqual(StartPlayback.shuffleMode(shuffled: false), false)
        XCTAssertEqual(StartPlayback.shuffleMode(shuffled: true), true)
    }
}
