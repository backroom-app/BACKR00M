import Foundation
import Testing
@testable import BackroomCore

struct LoadingRingTests {
    static let frame = 1.0 / 120
    static let times = stride(from: 0.0, through: 12.0, by: frame).map { $0 }
    static let degree = Double.pi / 180
    static let side = 40.0

    static func wrapped(_ angle: Double) -> Double {
        let turn = 2 * Double.pi
        let a = angle.truncatingRemainder(dividingBy: turn)
        return a > Double.pi ? a - turn : a < -Double.pi ? a + turn : a
    }

    static func distance(_ one: LoadingRing.Point, _ two: LoadingRing.Point) -> Double {
        let dx = one.x - two.x, dy = one.y - two.y
        return (dx * dx + dy * dy).squareRoot()
    }

    static func drawn(_ angle: Double, at time: Double) -> (x: Double, y: Double) {
        let shape = LoadingRing.transform(at: time, side: side)
        let x = side / 2 + side / 2 * cos(angle), y = side / 2 + side / 2 * sin(angle)
        return (shape.a * x + shape.c * y + shape.tx, shape.b * x + shape.d * y + shape.ty)
    }

    static func expected(_ angle: Double, at time: Double) -> (x: Double, y: Double) {
        let pose = LoadingRing.pose(at: time)
        let spun = (x: cos(angle + pose.spin), y: sin(angle + pose.spin))
        let leaned = (x: spun.x, y: spun.y * cos(pose.tip))
        let turned = (x: leaned.x * cos(pose.turn) - leaned.y * sin(pose.turn),
                      y: leaned.x * sin(pose.turn) + leaned.y * cos(pose.turn))
        return (side / 2 + side / 2 * turned.x, side / 2 + side / 2 * turned.y)
    }

    @Test func theDrawnRingSpinsFlatThenLeansFlatProjectedThenTurnsItsLean() {
        for t in Self.times.enumerated().filter({ $0.offset % 7 == 0 }).map(\.element) {
            for k in 0..<12 {
                let angle = Double(k) * Double.pi / 6
                let one = Self.drawn(angle, at: t), two = Self.expected(angle, at: t)
                #expect(abs(one.x - two.x) < 1e-9 && abs(one.y - two.y) < 1e-9,
                        "what LoadingRingView draws at \(t) is the spin, then the flat lean, then the turn of the lean, about the ring's center")
            }
        }
    }

    @Test func thePointsTheChecksMeasureAreTheOnesDrawn() {
        for t in [0.2, 1.7, 3.3, 5.1] {
            let pose = LoadingRing.pose(at: t)
            for k in 0..<8 {
                let angle = Double(k) * Double.pi / 4
                let point = LoadingRing.point(angle, at: pose), drawn = Self.drawn(angle, at: t)
                #expect(abs(Self.side / 2 + Self.side / 2 * point.x - drawn.x) < 1e-9
                        && abs(Self.side / 2 + Self.side / 2 * point.y - drawn.y) < 1e-9)
            }
        }
    }

    @Test func theRingStaysCenteredAndInsideItsBox() {
        for t in Self.times {
            let shape = LoadingRing.transform(at: t, side: Self.side)
            let middle = Self.side / 2
            #expect(abs(shape.a * middle + shape.c * middle + shape.tx - middle) < 1e-9
                    && abs(shape.b * middle + shape.d * middle + shape.ty - middle) < 1e-9,
                    "the ring's center stays at the box's center at \(t): no near side drawn bigger")
            let outline = LoadingRing.outline(at: t)
            let xs = outline.map(\.x), ys = outline.map(\.y)
            #expect(xs.allSatisfy { abs($0) <= 1 + 1e-9 } && ys.allSatisfy { abs($0) <= 1 + 1e-9 }, "the ring stays inside its box at \(t)")
            let middleX = ((xs.max() ?? 0) + (xs.min() ?? 0)) / 2, middleY = ((ys.max() ?? 0) + (ys.min() ?? 0)) / 2
            let meanX = xs.reduce(0, +) / Double(xs.count), meanY = ys.reduce(0, +) / Double(ys.count)
            #expect(abs(middleX) < 1e-6 && abs(middleY) < 1e-6 && abs(meanX) < 1e-6 && abs(meanY) < 1e-6)
        }
    }

    @Test func theLongSideSpansTheBoxAndTheShortSideShowsTheLean() {
        for t in Self.times {
            let pose = LoadingRing.pose(at: t)
            #expect(pose.tip >= LoadingRing.tipLeast - 1e-9 && pose.tip <= LoadingRing.tipMost + 1e-9)
            #expect(pose.tip > 5 * Self.degree, "the ring always leans a little, so it always reads as 3D, at \(t)")
            #expect(pose.tip < 75 * Self.degree, "the ring never turns edge-on into a thin line at \(t)")
            let shape = LoadingRing.transform(at: t, side: 0)
            let radii = (0..<360).map { k -> Double in
                let angle = Double(k) * Self.degree
                let x = shape.a * cos(angle) + shape.c * sin(angle), y = shape.b * cos(angle) + shape.d * sin(angle)
                return (x * x + y * y).squareRoot()
            }
            #expect(abs((radii.max() ?? 0) - 1) < 0.001, "the ring's long side always spans the whole box at \(t)")
            #expect(abs((radii.min() ?? 0) - cos(pose.tip)) < 0.001, "the drawn ring's short side is its lean at \(t)")
        }
    }

    @Test func theRingMovesSmoothlyFromFrameToFrame() {
        for (a, b) in zip(Self.times, Self.times.dropFirst()) {
            let one = LoadingRing.outline(at: a), two = LoadingRing.outline(at: b)
            let jump = zip(one, two).map(Self.distance).max() ?? 0
            #expect(jump < 0.08, "a point jumped \(jump) at \(a)")
        }
        let now = Date().timeIntervalSinceReferenceDate
        let a = LoadingRing.outline(at: now), b = LoadingRing.outline(at: now + Self.frame)
        #expect(zip(a, b).allSatisfy { abs($0.x - $1.x) < 0.08 && abs($0.y - $1.y) < 0.08 }, "smooth at today's clock time too")
    }

    @Test func theRingSpinsLikeAPinwheelAndItsLeanGoesAround() {
        let spins = Self.times.prefix(Int(LoadingRing.spinPeriod / Self.frame) + 1).map { LoadingRing.pose(at: $0).spin }
        let spinSteps = zip(spins, spins.dropFirst()).map { Self.wrapped($1 - $0) }
        #expect(spinSteps.allSatisfy { abs($0 - spinSteps[0]) < 1e-6 } && abs(spinSteps[0]) > 0, "the ring spins flat at one steady pace")
        #expect(abs(abs(spinSteps.reduce(0, +)) - 2 * Double.pi) < 0.05, "one full spin every \(LoadingRing.spinPeriod) s")
        let turns = Self.times.prefix(Int(LoadingRing.turnPeriod / Self.frame) + 1).map { LoadingRing.pose(at: $0).turn }
        let turnSteps = zip(turns, turns.dropFirst()).map { Self.wrapped($1 - $0) }
        #expect(abs(abs(turnSteps.reduce(0, +)) - 2 * Double.pi) < 0.05, "the lean goes all the way around every \(LoadingRing.turnPeriod) s")
        #expect(turnSteps.allSatisfy { abs($0 - turnSteps[0]) < 1e-6 }, "the lean turns at one steady pace")
        let tips = Self.times.map { LoadingRing.pose(at: $0).tip }
        #expect((tips.max() ?? 0) - (tips.min() ?? 0) > 30 * Self.degree, "the ring tips toward you and back, not one fixed lean")
        let lit = Self.times.prefix(200).map { Self.drawn(0, at: $0) }
        #expect(zip(lit, lit.dropFirst()).contains { abs($0.x - $1.x) > 0.01 || abs($0.y - $1.y) > 0.01 }, "the bright spot travels around the drawn ring")
    }

    @Test func theMotionRepeatsEveryLoop() {
        for t in [0.3, 1.1, 2.9, 4.4] {
            let one = LoadingRing.transform(at: t, side: Self.side), two = LoadingRing.transform(at: t + LoadingRing.loop, side: Self.side)
            #expect(abs(one.a - two.a) < 1e-6 && abs(one.b - two.b) < 1e-6 && abs(one.c - two.c) < 1e-6
                    && abs(one.d - two.d) < 1e-6 && abs(one.tx - two.tx) < 1e-6 && abs(one.ty - two.ty) < 1e-6,
                    "the drawn ring looks the same every \(LoadingRing.loop) s")
        }
    }

    @Test func theGlassIsBrighterOnOneSideWithNoSeam() {
        let glass = LoadingRing.glass
        #expect(!glass.isEmpty && glass.allSatisfy { $0.opacity > 0 && $0.opacity <= 1 && $0.at >= 0 && $0.at <= 1 })
        #expect((glass.map(\.opacity).max() ?? 0) - (glass.map(\.opacity).min() ?? 0) > 0.4, "the glass is brighter on one side, so its spin shows")
        #expect(glass.first?.opacity == glass.last?.opacity, "the light has no seam where it meets itself")
    }

    @Test func eachFramesDateGivesThatMomentsPose() {
        let date = Date(timeIntervalSinceReferenceDate: 812_345.7)
        #expect(LoadingRing.transform(on: date, side: Self.side) == LoadingRing.transform(at: 812_345.7, side: Self.side),
                "a frame is drawn at its own moment (review c, tests-4)")
        #expect(LoadingRing.transform(on: date, side: Self.side) != LoadingRing.transform(on: date.addingTimeInterval(0.25), side: Self.side),
                "frames a quarter second apart differ, so the ring moves")
    }
}
