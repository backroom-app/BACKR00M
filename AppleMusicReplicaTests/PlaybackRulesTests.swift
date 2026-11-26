import XCTest
@testable import Backroom

@MainActor
final class PlaybackRulesTests: XCTestCase {
    private func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "Queen", albumTitle: "A Night at the Opera",
                  albumArtistName: "Queen", duration: 200, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/\(id).m4a")),
                  discNumber: 1, trackNumber: 1, genre: nil, year: nil)
    }

    private var songs: [MediaItem] { (0..<10).map { song("s\($0)") } }

    func testShuffledListStartsWithTheChosenSongAndHoldsEverySongOnce() {
        let items = songs
        let order = PlaybackRules.queueOrder(items, startingWith: items[5], shuffled: true)
        XCTAssertEqual(order.first?.id, "s5")
        XCTAssertEqual(order.map(\.id).sorted(), items.map(\.id).sorted())
    }

    func testUnshuffledListKeepsItsOrder() {
        let items = songs
        XCTAssertEqual(PlaybackRules.queueOrder(items, startingWith: items[5], shuffled: false).map(\.id),
                       items.map(\.id))
    }

    func testShuffleOnPlaysTheNextRowOfTheList() {
        let player = PlaybackCoordinator(scrobbles: ScrobbleService())
        player.setRepeatMode(.off)
        for _ in 0..<20 {
            player.setQueue(songs, position: 0)
            if player.isShuffled { player.toggleShuffle() }
            player.toggleShuffle()
            let next = player.queue.indices.contains(player.queuePosition + 1)
                ? player.queue[player.queuePosition + 1].id : nil
            XCTAssertEqual(player.previewNext()?.id, next)
        }
    }

    func testSleepTimerWaitsForTheSongToEnd() {
        XCTAssertEqual(PlaybackRules.sleepEnding(songRemaining: 120), .stopAtSongEnd)
        XCTAssertEqual(PlaybackRules.sleepEnding(songRemaining: 300), .stopAtSongEnd)
    }

    func testSleepTimerFadesOutWhenTheSongRunsMoreThanFiveMinutesPastTheTime() {
        XCTAssertEqual(PlaybackRules.sleepEnding(songRemaining: 301), .fadeNow)
    }

    func testSleepTimerFadesOutWhenTheSongLengthIsUnknown() {
        XCTAssertEqual(PlaybackRules.sleepEnding(songRemaining: nil), .fadeNow)
    }
}
