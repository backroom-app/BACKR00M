import Foundation
import Testing
@testable import BackroomCore

struct BarSlideTests {
    private static let album = ["a", "b", "c", "d", "e", "f", "g"]

    private static func slide(queue: [String] = album, at position: Int, list: [String] = album,
                              tapped: String, from listOrder: [String] = album) -> PlaybackRules.BarSlide? {
        PlaybackRules.barSlide(playingFrom: listOrder, queue: queue, at: position, tappedIn: list, tapped: tapped)
    }

    @Test func aLaterSongSlidesForward() {
        #expect(Self.slide(at: 1, tapped: "f") == .forward, "playing B, tapping F in the same album does not slide the bar forward like a skip")
        #expect(Self.slide(at: 1, tapped: "c") == .forward, "the next song in the same album does not slide the bar forward")
    }

    @Test func anEarlierSongSlidesBack() {
        #expect(Self.slide(at: 5, tapped: "b") == .back, "playing F, tapping B in the same album does not slide the bar back")
        #expect(Self.slide(at: 1, tapped: "a") == .back, "the song before in the same album does not slide the bar back")
    }

    @Test func theSameSongDoesNotSlide() {
        #expect(Self.slide(at: 1, tapped: "b") == nil, "tapping the song already playing slides the bar")
    }

    @Test func anotherListSwitchesAtOnce() {
        let playlist = ["x", "b", "f", "y"]
        #expect(Self.slide(at: 1, list: playlist, tapped: "f") == nil, "a song tapped in another list slides the bar")
        #expect(Self.slide(at: 1, list: Array(Self.album.dropLast()), tapped: "f") == nil, "a list missing a song of the playing one counts as the same list")
        #expect(Self.slide(at: 1, list: Self.album.reversed(), tapped: "f") == nil, "the same songs in another order count as the same list")
        #expect(Self.slide(queue: [], at: 0, tapped: "f", from: []) == nil, "with nothing playing the bar slides")
    }

    @Test func shuffleGoesByTheQueueOrder() {
        let shuffled = ["d", "g", "b", "a", "f", "c", "e"]
        #expect(Self.slide(queue: shuffled, at: 2, tapped: "a") == .forward, "shuffled, a song later in the queue but earlier in the album does not slide forward")
        #expect(Self.slide(queue: shuffled, at: 2, tapped: "f") == .forward, "shuffled, a song later in the queue does not slide forward")
        #expect(Self.slide(queue: shuffled, at: 2, tapped: "g") == .back, "shuffled, a song earlier in the queue but later in the album does not slide back")
    }

    @Test func aSongOutOfTheQueueSwitchesAtOnce() {
        let trimmed = ["a", "b", "c"]
        #expect(Self.slide(queue: trimmed, at: 1, tapped: "f") == nil, "a song of the list no longer in the queue slides the bar")
        #expect(Self.slide(queue: Self.album, at: 9, tapped: "f") == nil, "a play position past the queue slides the bar")
    }
}
