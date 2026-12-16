import Foundation
import Testing
@testable import BackroomCore

struct QueueScrollAnchorTests {
    @Test func theTopRowStaysWhenItIsStillThere() {
        #expect(QueueScrollAnchor.keep(old: ["a", "b", "c", "d"], new: ["c", "d"], topVisible: "c") == "c",
                "tapping a song above the rows on screen removes rows above; the row at the top stays put")
    }

    @Test func aHistoryRowAddedAboveDoesNotMoveTheList() {
        #expect(QueueScrollAnchor.keep(old: ["b", "c"], new: ["a", "b", "c"], topVisible: "c") == "c",
                "a played song inserted above keeps the row on screen where it was")
    }

    @Test func aGoneTopRowHandsOverToTheNextRowStillThere() {
        #expect(QueueScrollAnchor.keep(old: ["a", "b", "c", "d", "e"], new: ["d", "e"], topVisible: "b") == "d",
                "the tapped row and those above it leave; the next one still there takes their place")
        #expect(QueueScrollAnchor.keep(old: ["a", "b"], new: ["x"], topVisible: "a") == "x")
    }

    @Test func nothingToHoldGivesNothing() {
        #expect(QueueScrollAnchor.keep(old: ["a"], new: [String](), topVisible: "a") == nil)
        #expect(QueueScrollAnchor.keep(old: [String](), new: ["a", "b"], topVisible: nil) == nil,
                "a list resting at its top with no row read yet stays at its top")
    }
}
