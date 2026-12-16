import Foundation
import Testing
@testable import BackroomCore

struct SkipSwipeZoneTests {
    @Test func aDragStartingOnTheScrubberNeverSwitchesSongs() {
        let commentsWaveTop: CGFloat = 505
        for y: CGFloat in [505, 510, 521.9, 600] {
            #expect(SkipSwipeZone.leavesToScrubber(windowY: y, scrubberTop: commentsWaveTop),
                    "a touch at y \(y), on or below the scrubber's top \(commentsWaveTop), is the scrubber's: it seeks, never swipes songs")
        }
    }

    @Test func theTitleAreaStillSwipes() {
        for y: CGFloat in [120, 480, 504.9] {
            #expect(!SkipSwipeZone.leavesToScrubber(windowY: y, scrubberTop: 505),
                    "a touch at y \(y), above the scrubber, still starts the song swipe")
        }
        #expect(!SkipSwipeZone.leavesToScrubber(windowY: 500, scrubberTop: nil),
                "before the scrubber is measured the band keeps its traced bottom")
    }
}
