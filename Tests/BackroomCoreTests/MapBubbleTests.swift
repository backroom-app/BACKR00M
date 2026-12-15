import Foundation
import Testing
@testable import BackroomCore

struct MapBubbleTests {
    private func path(_ points: [(Double, Double)]) -> [MapXY] {
        points.map { MapXY(x: $0.0, y: $0.1) }
    }

    @Test func aWidePathGetsItsBubbleAboveItsHorizontalMiddle() throws {
        let place = try #require(MapBubble.place(path([(0, 100), (100, 80), (300, 120)])))
        #expect(place.anchor == MapXY(x: 150, y: 90), "the arrow points at where the path crosses the middle of its width")
        #expect(place.arrow == .down, "the bubble sits above, its arrow pointing down")
        #expect(place.center.x == 150, "centered over the anchor")
        #expect(place.center.y == 90 - MapBubble.padding - MapBubble.arrowLength - place.side / 2, "padding between the path and the arrow tip")
    }

    @Test func aTallPathGetsItsBubbleBesideItsVerticalMiddle() throws {
        let place = try #require(MapBubble.place(path([(50, 0), (70, 400)])))
        #expect(place.anchor == MapXY(x: 60, y: 200), "the arrow points at the middle of the path's height")
        #expect(place.arrow == .left, "the bubble sits to the right, its arrow pointing left")
        #expect(place.center.x == 60 + MapBubble.padding + MapBubble.arrowLength + place.side / 2, "padding between the path and the arrow tip")
    }

    @Test func artGrowsWithZoomAndFadesWithoutRoom() throws {
        let small = try #require(MapBubble.place(path([(0, 0), (120, 0)])))
        let big = try #require(MapBubble.place(path([(0, 0), (400, 0)])))
        let huge = try #require(MapBubble.place(path([(0, 0), (4000, 0)])))
        #expect(small.side < big.side, "zooming in (a longer path on screen) grows the art")
        #expect(huge.side == MapBubble.largest, "the art stops growing at its largest size")
        #expect(big.opacity == 1, "with room the art is fully shown")
        let tight = try #require(MapBubble.place(path([(0, 0), (MapBubble.room + MapBubble.fade / 2, 0)])))
        #expect(tight.opacity > 0 && tight.opacity < 1, "close to too small, the art is fading")
        #expect(MapBubble.place(path([(0, 0), (MapBubble.room - 1, 0)])) == nil, "a path too short for the art shows none")
        #expect(MapBubble.place([]) == nil, "no path, no art")
    }

    @Test func overlappingBubblesKeepTheFirst() {
        let a = MapBubble.place(path([(0, 100), (300, 100)]))
        let b = MapBubble.place(path([(10, 105), (310, 105)]))
        let c = MapBubble.place(path([(0, 900), (300, 900)]))
        let shown = MapBubble.declutter([a, b, c])
        #expect(shown[0] != nil && shown[1] == nil && shown[2] != nil, "a bubble on top of an earlier one is hidden, others stay")
    }
}
