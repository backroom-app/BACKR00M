import Foundation
import Testing
@testable import BackroomCore

struct CommentVersionsTests {
    private func rec(_ id: String, _ length: Int?) -> CommentRecording {
        CommentRecording(recordingID: id, label: "Original", lengthMs: length, timedCount: 0)
    }

    @Test func recordingsAreNumberedOldestFirstAndThePlayingOneIsViewed() {
        let shelf = CommentVersionShelf(recordings: [rec("r1", 174_000), rec("r2", 192_000), rec("r3", 228_000)],
                                        playingRecording: "r2")
        #expect(shelf.names == ["V1", "V2", "V3"])
        #expect(shelf.playingName == "V2" && shelf.viewed == 1 && shelf.viewsPlaying)
        #expect(shelf.name(of: "r3") == "V3" && shelf.name(of: "gone") == "Other version" && shelf.name(of: nil) == nil)
        let one = CommentVersionShelf(recordings: [], playingRecording: "r1")
        #expect(one.names == [CommentVersionShelf.single], "a lone known recording is This version")
    }

    @Test func swipingMovesTheViewAndAVersionFilterFollowsIt() {
        var shelf = CommentVersionShelf(names: ["V1", "V2", "V3"], playing: 0, lengthMs: 200_000)
        shelf.view(1)
        #expect(shelf.viewed == 1 && shelf.filter == nil, "with All picked the list stays as it is")
        shelf.choose(2)
        #expect(shelf.viewed == 2 && shelf.filterName == "V3", "tapping a version views it")
        shelf.view(0)
        #expect(shelf.filterName == "V1", "a picked version filter follows the swipe")
        shelf.view(7)
        #expect(shelf.viewed == 0, "no swipe past the last version")
        shelf.choose(nil)
        #expect(shelf.filter == nil && shelf.viewed == 0, "All keeps the version in view")
    }

    @Test func theFilterKeepsGeneralCommentsAndTheViewedVersion() {
        var shelf = CommentVersionShelf(names: ["V1", "V2"], playing: 0, lengthMs: nil)
        #expect(shelf.shows(version: "V2") && shelf.shows(version: nil))
        shelf.choose(1)
        #expect(shelf.shows(version: nil) && shelf.shows(version: "V2") && !shelf.shows(version: "V1"))
    }

    @Test func aTimeSeeksOnlyOnThePlayingRecording() {
        let shelf = CommentVersionShelf(names: ["V1", "V2"], playing: 0, lengthMs: nil)
        #expect(shelf.tap(version: "V1", time: 84) == .seek(84))
        #expect(shelf.tap(version: "V2", time: 84) == .otherVersion("V2"), "another recording says which version, never seeks")
        #expect(shelf.tap(version: "Other version", time: 84) == .unknown, "an unknown recording never seeks")
        let unplayed = CommentVersionShelf(names: ["V1"], playing: nil, lengthMs: nil)
        #expect(unplayed.tap(version: "V1", time: 3) == .otherVersion("V1"))
    }

    @Test func anotherVersionsWaveShowsWhereItsCommentsAre() {
        let bars = CommentWave.bars(markersMs: [0, 100_000], lengthMs: 200_000, count: 20)
        #expect(bars.count == 20)
        #expect(bars[0] > bars[5] && bars[10] > bars[5], "bumps sit at the comments' places")
        #expect(bars[5] == CommentWave.floor, "quiet stretches stay flat")
        #expect(bars.allSatisfy { $0 <= 1 })
        let stacked = CommentWave.bars(markersMs: [50_000, 50_000, 50_000], lengthMs: 100_000, count: 10)
        #expect(stacked[5] == 1, "a busy moment tops out, never past the bar")
        #expect(CommentWave.bars(markersMs: [300_000], lengthMs: nil, count: 10)[9] > CommentWave.floor,
                "with no length the wave still holds the last comment")
        #expect(CommentWave.bars(markersMs: [], lengthMs: 1, count: 0).isEmpty)
    }
}
