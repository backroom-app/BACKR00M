import Testing
@testable import BackroomCore

struct RectEdgeTests {
    @Test func topPassesThroughBothWays() {
        #expect(uiRectEdgeFromDirectionalRectEdge(1, false) == 1)
        #expect(uiRectEdgeFromDirectionalRectEdge(1, true) == 1)
    }

    @Test func bottomPassesThroughBothWays() {
        #expect(uiRectEdgeFromDirectionalRectEdge(4, false) == 4)
        #expect(uiRectEdgeFromDirectionalRectEdge(4, true) == 4)
    }

    @Test func leadingIsLeftLeftToRightAndRightRightToLeft() {
        #expect(uiRectEdgeFromDirectionalRectEdge(2, false) == 2)
        #expect(uiRectEdgeFromDirectionalRectEdge(2, true) == 8)
    }

    @Test func trailingIsRightLeftToRightAndLeftRightToLeft() {
        #expect(uiRectEdgeFromDirectionalRectEdge(8, false) == 8)
        #expect(uiRectEdgeFromDirectionalRectEdge(8, true) == 2)
    }

    @Test func combinedEdges() {
        #expect(uiRectEdgeFromDirectionalRectEdge(15, false) == 15)
        #expect(uiRectEdgeFromDirectionalRectEdge(15, true) == 15)
        #expect(uiRectEdgeFromDirectionalRectEdge(3, false) == 3)
        #expect(uiRectEdgeFromDirectionalRectEdge(3, true) == 9)
        #expect(uiRectEdgeFromDirectionalRectEdge(12, true) == 6)
    }

    @Test func bitsAboveTheFourEdgesAreDropped() {
        #expect(uiRectEdgeFromDirectionalRectEdge(16, false) == 0)
        #expect(uiRectEdgeFromDirectionalRectEdge(17, true) == 1)
    }
}
