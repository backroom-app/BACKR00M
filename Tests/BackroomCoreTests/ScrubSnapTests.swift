import Foundation
import Testing
@testable import BackroomCore

struct ScrubSnapTests {
    @Test func snap() {
        let reach = 0.015

        var drag = ScrubSnap(start: 0.5, reach: reach)
        var buzzes = 0
        for raw in stride(from: 0.5, through: 0.52, by: 0.001) {
            let step = drag.follow(raw)
            #expect(abs(step.value - raw) < 1e-9, "the knob sticks at the start point when the drag begins (\(raw) shows \(step.value))")
            if step.buzz { buzzes += 1 }
        }
        #expect(buzzes == 0, "the drag buzzes before it ever came back to the start point")

        var back = ScrubSnap(start: 0.5, reach: reach)
        _ = back.follow(0.6)
        var snapBuzzes = 0
        var landed: [Double] = []
        for raw in stride(from: 0.6, through: 0.49, by: -0.001) {
            let step = back.follow(raw)
            if step.buzz { snapBuzzes += 1 }
            if abs(raw - 0.5) < back.zone * 0.5 { landed.append(step.value) }
        }
        #expect(snapBuzzes == 1, "dragging back over the start point buzzes \(snapBuzzes) times instead of once")
        #expect(!landed.isEmpty && landed.allSatisfy { $0 == 0.5 }, "dragging back near the start point does not land on it exactly")
        #expect(abs(back.follow(0.4).value - 0.4) < 1e-9, "the knob lingers at the start point after the finger moved on")
        _ = back.follow(0.5)
        #expect(snapBuzzes == 1, "the drag back buzzed once before staying on the start point")
        #expect(!back.follow(0.5).buzz, "staying on the start point buzzes again")
        #expect(!back.follow(0.6).buzz, "leaving the start point buzzes")
        #expect(back.follow(0.5).buzz, "crossing into the start point again does not buzz once more")

        #expect(ScrubSnap(start: 0.5, reach: reach).zone <= reach, "the snap zone is not small (over its reach)")
        var last = Double.infinity
        for start in [0.4, 0.1, 0.02, 0.01, 0.005, 0.001, 0.0] {
            let zone = ScrubSnap(start: start, reach: reach).zone
            #expect(zone <= last, "the snap zone grows as the start point nears 0:00 (\(start))")
            last = zone
            var toZero = ScrubSnap(start: start, reach: reach)
            _ = toZero.follow(min(1, start + 0.2))
            #expect(toZero.follow(0).value == 0, "0:00 cannot be reached from a start point at \(start)")
            var toStart = ScrubSnap(start: start, reach: reach)
            _ = toStart.follow(min(1, start + 0.2))
            #expect(toStart.follow(start).value == start, "the start point at \(start) cannot be reached")
        }
        var toEnd = ScrubSnap(start: 0.995, reach: reach)
        _ = toEnd.follow(0.8)
        #expect(toEnd.follow(1).value == 1, "the end cannot be reached from a start point near it")
    }

    @Test func zoneEdgesSnap() {
        var middle = ScrubSnap(start: 0.5, reach: 0.25)
        _ = middle.follow(0.9)
        #expect(middle.zone == 0.25, "the zone is the reach when the start point is far from both ends")
        #expect(middle.follow(0.75).value == 0.5, "a drag exactly one zone away from the start point snaps to it")

        var nearEnd = ScrubSnap(start: 0.75, reach: 1)
        _ = nearEnd.follow(0.1)
        #expect(nearEnd.zone == 0.125, "near the end the zone is half the room left to the end")
        #expect(nearEnd.follow(0.875).value == 0.75, "a drag exactly one end-side zone past the start point snaps to it")
    }
}
