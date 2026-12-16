import Foundation
import Testing
@testable import BackroomCore

struct PlayNextChainTests {
    @Test func aSwipeNeverStartsPlaying() {
        var chain = PlayNextChain()
        #expect(chain.step(currentID: nil, position: 0, queueCount: 0, adding: 1) == .hold,
                "with nothing playing, a swiped song is held, never started")
        #expect(chain.step(currentID: nil, position: 0, queueCount: 3, adding: 1) == .hold,
                "with no current song, a swiped song is held, never started")
        #expect(chain.step(currentID: "A", position: 0, queueCount: 0, adding: 1) == .hold,
                "with an empty queue, a swiped song is held, never started")
    }

    @Test func swipedSongsChainAfterTheCurrentSong() {
        var chain = PlayNextChain()
        #expect(chain.step(currentID: "A", position: 0, queueCount: 10, adding: 1) == .insert(at: 1),
                "the first swiped song plays right after the current one")
        #expect(chain.step(currentID: "A", position: 0, queueCount: 11, adding: 1) == .insert(at: 2),
                "the second goes after the first, not in front of it")
        #expect(chain.step(currentID: "A", position: 0, queueCount: 12, adding: 1) == .insert(at: 3),
                "the third goes after the second")
    }

    @Test func aSwipeOfSeveralSongsMovesTheChainByAll() {
        var chain = PlayNextChain()
        #expect(chain.step(currentID: "A", position: 4, queueCount: 10, adding: 3) == .insert(at: 5))
        #expect(chain.step(currentID: "A", position: 4, queueCount: 13, adding: 1) == .insert(at: 8),
                "the next swipe lands after all three")
    }

    @Test func aNewCurrentSongStartsANewChain() {
        var chain = PlayNextChain()
        _ = chain.step(currentID: "A", position: 0, queueCount: 10, adding: 1)
        _ = chain.step(currentID: "A", position: 0, queueCount: 11, adding: 1)
        #expect(chain.step(currentID: "B", position: 1, queueCount: 12, adding: 1) == .insert(at: 2),
                "once the current song changes, the next swipe goes right after the new current song")
    }

    @Test func theChainNeverRunsPastTheQueue() {
        var chain = PlayNextChain()
        _ = chain.step(currentID: "A", position: 0, queueCount: 3, adding: 1)
        _ = chain.step(currentID: "A", position: 0, queueCount: 4, adding: 1)
        #expect(chain.step(currentID: "A", position: 0, queueCount: 2, adding: 1) == .insert(at: 2),
                "songs taken out of Up Next pull the insertion point back inside the queue")
        #expect(chain.step(currentID: "A", position: 0, queueCount: 10, adding: 1) == .insert(at: 3),
                "the chain carries on from where it was pulled back to")
    }

    @Test func aHeldSongStartsTheChain() {
        var chain = PlayNextChain()
        _ = chain.step(currentID: nil, position: 0, queueCount: 0, adding: 1)
        #expect(chain.step(currentID: "B", position: 0, queueCount: 1, adding: 1) == .insert(at: 1),
                "after a held song becomes current, the next swipe goes right after it")
    }
}
