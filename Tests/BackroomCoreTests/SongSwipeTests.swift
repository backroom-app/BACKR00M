import Foundation
import Testing
@testable import BackroomCore

struct SongSwipeTests {
    @Test func aRightSwipeRevealsTheDelete() {
        #expect(SongSwipe.deleteReveal(base: 0, travel: 40, reach: 140) == 40, "the row follows a finger moving right")
        #expect(SongSwipe.deleteReveal(base: 0, travel: 300, reach: 140) == 140, "the row stops at its reach")
    }

    @Test func aLeftSwipeNeverRevealsTheDelete() {
        #expect(SongSwipe.deleteReveal(base: 0, travel: -60, reach: 140) == 0, "a finger moving left leaves the row shut")
        #expect(SongSwipe.deleteReveal(base: 72, travel: -100, reach: 140) == 0, "an open row swiped left closes, never past shut")
    }

    @Test func anOpenRowKeepsItsPlace() {
        #expect(SongSwipe.deleteReveal(base: 72, travel: 10, reach: 140) == 82, "an open row picks up from where it stands")
    }

    @Test func letGoOpensPastHalfOrAFarSwipe() {
        #expect(SongSwipe.deleteOpens(offset: 40, travel: 40, reveal: 72), "past half the reveal opens")
        #expect(!SongSwipe.deleteOpens(offset: 36, travel: 36, reveal: 72), "exactly half stays shut")
        #expect(SongSwipe.deleteOpens(offset: 0, travel: 101, reveal: 72), "a far right swipe opens")
        #expect(!SongSwipe.deleteOpens(offset: 0, travel: -120, reveal: 72), "a far left swipe never opens the delete")
    }
}
