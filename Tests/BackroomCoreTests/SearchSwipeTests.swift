import Foundation
import Testing
@testable import BackroomCore

struct SearchSwipeTests {
    @Test func swipeKinds() {
        var m = SearchSwipeModel()

        #expect(m.classify(startX: 200) == .tabs, "a swipe from the middle switches tabs")
        #expect(m.classify(startX: 6) == .tabs, "kind holds for the rest of one gesture")
        m.end()
        #expect(m.kind == nil, "end clears the kind")
        #expect(m.classify(startX: 6) == .backEdge, "a swipe from the left edge is the close swipe")
        m.end()
        #expect(m.classify(startX: 30) == .tabs, "x equal to the edge zone is inside, not edge")
        m.end()
    }

    @Test func pullsAndEdges() {
        #expect(SearchSwipeModel.pullOutcome(pulled: 20) == .stay, "a short pull does nothing")
        #expect(SearchSwipeModel.pullOutcome(pulled: -120) == .stay, "pulling up does nothing")
        #expect(SearchSwipeModel.pullOutcome(pulled: 80) == .toggleKeyboard, "a medium pull shows or hides the keyboard")
        #expect(SearchSwipeModel.pullOutcome(pulled: 60) == .toggleKeyboard, "a pull of exactly the keyboard distance shows or hides the keyboard")
        #expect(SearchSwipeModel.pullOutcome(pulled: 59) == .stay, "a pull just short of the keyboard distance does nothing")
        #expect(SearchSwipeModel.pullOutcome(pulled: 600) == .toggleKeyboard, "a long pull never closes Search, it only shows or hides the keyboard")

        #expect(SearchSwipeModel.edgeCloses(pulled: 100, predicted: 100), "an edge swipe pulled far enough closes")
        #expect(SearchSwipeModel.edgeCloses(pulled: 30, predicted: 300), "a quick edge flick closes")
        #expect(!SearchSwipeModel.edgeCloses(pulled: 40, predicted: 60), "a short slow edge swipe springs back")
        #expect(!SearchSwipeModel.edgeCloses(pulled: 120, predicted: -50), "moving back before letting go cancels")
        #expect(!SearchSwipeModel.edgeCloses(pulled: 120, predicted: 0), "stopping dead before letting go cancels")
        #expect(!SearchSwipeModel.edgeCloses(pulled: 90, predicted: 100), "an edge swipe pulled exactly 90 points springs back")
        #expect(SearchSwipeModel.edgeCloses(pulled: 91, predicted: 100), "an edge swipe pulled past 90 points closes")
        #expect(!SearchSwipeModel.edgeCloses(pulled: 30, predicted: 240), "an edge flick heading exactly 240 points springs back")
        #expect(SearchSwipeModel.keyboardAfterEdgeSwipe(wasUp: true, closed: false), "a cancelled edge swipe brings the keyboard back")
        #expect(!SearchSwipeModel.keyboardAfterEdgeSwipe(wasUp: true, closed: true), "a finished edge swipe keeps the keyboard down")
        #expect(!SearchSwipeModel.keyboardAfterEdgeSwipe(wasUp: false, closed: false), "a cancelled edge swipe keeps a hidden keyboard hidden")
    }

    @Test func tapGuard() {
        var tap = SearchTapGuard()
        let down = CGPoint(x: 120, y: 300)
        #expect(tap.allows(touch: down), "a plain tap opens the row")
        tap.note(touch: down, moved: 4)
        #expect(tap.allows(touch: down), "a tap that stayed inside the slop opens the row")
        tap.note(touch: down, moved: 10)
        #expect(tap.allows(touch: down), "a tap that moved exactly the slop still opens the row")
        tap.note(touch: down, moved: 38)
        #expect(!tap.allows(touch: down), "a touch that was pulled down does not open the row")
        #expect(abs(tap.moved(of: down) - 38) < 0.001, "the moved distance is reported for the log")
        tap.note(touch: down, moved: 5)
        #expect(!tap.allows(touch: down), "the largest movement of the touch is kept")
        #expect(tap.allows(touch: CGPoint(x: 121, y: 300)), "the next touch is a fresh tap")
        #expect(tap.moved(of: CGPoint(x: 121, y: 300)) == 0, "a fresh touch has moved nothing")
        tap.note(touch: CGPoint(x: 50, y: 80), moved: 20)
        #expect(tap.allows(touch: down), "a new touch replaces the old one")
    }

    @Test func pullOffsets() {
        #expect(SearchSwipeModel.pullOffset(dragged: 2000) <= SearchSwipeModel.maxPull, "a long pull down stops moving Search past a short distance")
        #expect(SearchSwipeModel.pullOffset(dragged: 40) > 0, "a short pull down still moves Search a little")
        #expect(SearchSwipeModel.pullOffset(dragged: -50) == 0, "pulling up does not move Search")
    }
}
