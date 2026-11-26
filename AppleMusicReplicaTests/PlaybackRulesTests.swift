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

    func testTurningShuffleOffGoesBackToTheListOrderFromThePlayingSong() {
        let items = songs
        let shuffled = [7, 2, 9, 0, 5, 1, 8, 3, 6, 4].map { items[$0] }
        let back = PlaybackRules.unshuffled(shuffled, original: items, position: 4)
        XCTAssertEqual(back.queue.map(\.id), items.map(\.id))
        XCTAssertEqual(back.position, 5)
    }

    func testTurningShuffleOffKeepsAddedSongsRightAfterThePlayingSong() {
        let items = songs
        let shuffled = [7, 2, 5].map { items[$0] } + [song("added")] + [9, 0, 1, 8, 3, 6, 4].map { items[$0] }
        let back = PlaybackRules.unshuffled(shuffled, original: items, position: 2)
        XCTAssertEqual(back.queue.map(\.id), ["s0", "s1", "s2", "s3", "s4", "s5", "added", "s6", "s7", "s8", "s9"])
        XCTAssertEqual(back.position, 5)
    }

    func testShuffleOnThenOffPutsTheListBackInOrder() {
        let player = PlaybackCoordinator(scrobbles: ScrobbleService())
        player.shuffleOrder = { Array($0.reversed()) }
        let items = songs
        player.setQueue(items, position: 2)
        if player.isShuffled { player.toggleShuffle() }
        player.toggleShuffle()
        XCTAssertEqual(player.queue.map(\.id), ["s0", "s1", "s2", "s9", "s8", "s7", "s6", "s5", "s4", "s3"])
        player.toggleShuffle()
        XCTAssertFalse(player.isShuffled)
        XCTAssertEqual(player.queue.map(\.id), items.map(\.id))
        XCTAssertEqual(player.queuePosition, 2)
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
