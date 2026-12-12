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
}
