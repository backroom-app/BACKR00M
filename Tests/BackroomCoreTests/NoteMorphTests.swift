import Foundation
import Testing
@testable import BackroomCore

struct NoteMorphTests {
    typealias Point = NoteMorph.Point

    static func crosses(_ a: Point, _ b: Point, _ c: Point, _ d: Point) -> Bool {
        func side(_ p: Point, _ q: Point, _ r: Point) -> Double { (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x) }
        let d1 = side(c, d, a), d2 = side(c, d, b), d3 = side(a, b, c), d4 = side(a, b, d)
        return d1 * d2 < 0 && d3 * d4 < 0
    }

    static func edges(_ loop: [Point]) -> [(Point, Point)] {
        loop.indices.map { (loop[$0], loop[($0 + 1) % loop.count]) }
    }

    static func selfCrossings(_ loop: [Point]) -> Int {
        let all = edges(loop)
        var found = 0
        for i in all.indices {
            for j in all.indices where j > i + 1 && !(i == 0 && j == all.count - 1) {
                if crosses(all[i].0, all[i].1, all[j].0, all[j].1) { found += 1 }
            }
        }
        return found
    }

    static func crossings(_ one: [Point], _ two: [Point]) -> Int {
        var found = 0
        for e in edges(one) { for f in edges(two) where crosses(e.0, e.1, f.0, f.1) { found += 1 } }
        return found
    }

    static func area(_ loop: [Point]) -> Double {
        edges(loop).reduce(0) { $0 + ($1.0.x * $1.1.y - $1.1.x * $1.0.y) } / 2
    }

    static func inside(_ p: Point, _ loop: [Point]) -> Bool {
        var odd = false
        for (a, b) in edges(loop) where (a.y > p.y) != (b.y > p.y) {
            if p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x { odd.toggle() }
        }
        return odd
    }

    static let ring = NoteMorph.ring(band: 0.18)
    static let note = NoteMorph.wholeNote()

    @Test func bothShapesHaveTheSamePointsOnEachEdge() {
        for shape in [Self.ring, Self.note] {
            #expect(shape.outer.count == NoteMorph.count, "an outer edge is not sampled as \(NoteMorph.count) points, so the morph has nothing to pair")
            #expect(shape.inner.count == NoteMorph.count, "an inner edge is not sampled as \(NoteMorph.count) points, so the morph has nothing to pair")
        }
    }

    @Test func theMorphStartsOnTheRingAndEndsOnTheNote() {
        #expect(NoteMorph.between(Self.ring, Self.note, t: 0) == Self.ring, "the morph does not start on the ring")
        let end = NoteMorph.between(Self.ring, Self.note, t: 1)
        let got: [Point] = end.outer + end.inner
        let want: [Point] = Self.note.outer + Self.note.inner
        var gap = got.count == want.count ? 0.0 : 1.0
        for (one, two) in zip(got, want) { gap = max(gap, abs(one.x - two.x) + abs(one.y - two.y)) }
        #expect(!end.outer.isEmpty && gap < 1e-9, "the morph does not end on the whole note")
    }

    @Test func nothingCrossesAtTheStartMiddleOrEnd() {
        for t in [0.0, 0.25, 0.5, 0.75, 1.0] {
            let shape = NoteMorph.between(Self.ring, Self.note, t: t)
            #expect(!shape.outer.isEmpty && Self.selfCrossings(shape.outer) == 0, "the outer edge crosses itself at t = \(t)")
            #expect(!shape.inner.isEmpty && Self.selfCrossings(shape.inner) == 0, "the hole crosses itself at t = \(t)")
            #expect(!shape.outer.isEmpty && Self.crossings(shape.outer, shape.inner) == 0, "the hole crosses the outer edge at t = \(t)")
            #expect(!shape.inner.isEmpty && shape.inner.allSatisfy { Self.inside($0, shape.outer) }, "the hole pokes out of the shape at t = \(t)")
        }
    }

    @Test func edgesWindTheSameWayAndStartLinedUp() {
        for shape in [Self.ring, Self.note] {
            #expect(Self.area(shape.outer) * Self.area(shape.inner) > 0, "an inner edge winds against its outer edge, so the morph twists")
        }
        #expect(Self.area(Self.ring.outer) * Self.area(Self.note.outer) > 0, "the ring and the note wind opposite ways, so the morph flips")
        for (one, two) in [(Self.ring.outer, Self.note.outer), (Self.ring.inner, Self.note.inner)] {
            guard let a = one.first, let b = two.first else { Issue.record("an edge has no points"); continue }
            #expect(abs(atan2(a.y, a.x) - atan2(b.y, b.x)) < 0.35, "the two shapes' first points are not lined up, so the morph spins its points around")
        }
    }

    @Test func theNoteIsAWideOvalWithATiltedHole() {
        let xs = Self.note.outer.map(\.x), ys = Self.note.outer.map(\.y)
        let width = (xs.max() ?? 0) - (xs.min() ?? 0), height = (ys.max() ?? 0) - (ys.min() ?? 0)
        #expect(width > height * 1.15 && width < height * 1.8, "the whole note's body is not a slightly wide oval")
        let far = Self.note.inner.max { hypot($0.x, $0.y) < hypot($1.x, $1.y) }
        let tilt = far.map { abs(atan2($0.y, $0.x)) } ?? 0
        #expect(tilt > 0.3 && tilt < Double.pi - 0.3, "the whole note's hole is not tilted")
        #expect(Self.note.outer.allSatisfy { hypot($0.x, $0.y) <= 1.0001 }, "the whole note does not fit the ring's box")
    }

    @Test func theShareEasesBackAndForth() {
        let p = NoteMorph.period
        #expect(abs(NoteMorph.share(at: 0)) < 1e-9, "the morph does not start on the ring")
        #expect(abs(NoteMorph.share(at: p / 2) - 1) < 1e-9, "the morph does not reach the whole note halfway through its loop")
        #expect(abs(NoteMorph.share(at: p) - NoteMorph.share(at: 0)) < 1e-9, "the morph does not come back to the ring")
        let early = NoteMorph.share(at: p * 0.05), middle = NoteMorph.share(at: p * 0.25)
        #expect(early < 0.05 && abs(middle - 0.5) < 1e-9, "the morph does not ease in and out")
    }
}
