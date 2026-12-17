import Foundation

enum LoadingRing {
    struct Pose: Equatable {
        let spin: Double
        let tip: Double
        let turn: Double
    }

    struct Point: Equatable {
        let x: Double
        let y: Double
    }

    struct Light: Equatable {
        let at: Double
        let opacity: Double
    }

    struct Transform: Equatable {
        let a: Double
        let b: Double
        let c: Double
        let d: Double
        let tx: Double
        let ty: Double
    }

    static let spinPeriod = 1.4
    static let tipPeriod = 2.8
    static let turnPeriod = 5.6
    static let loop = 5.6
    static let tipLeast = 14 * Double.pi / 180
    static let tipMost = 66 * Double.pi / 180
    static let outerRim = 0.85
    static let innerRim = 0.6

    static let glass = [
        Light(at: 0, opacity: 0.95),
        Light(at: 0.22, opacity: 0.22),
        Light(at: 0.4, opacity: 0.55),
        Light(at: 0.62, opacity: 0.12),
        Light(at: 0.84, opacity: 0.7),
        Light(at: 1, opacity: 0.95),
    ]

    static func pose(at time: Double) -> Pose {
        let wave = (1 - cos(2 * Double.pi * phase(time, tipPeriod))) / 2
        return Pose(spin: -2 * Double.pi * phase(time, spinPeriod),
                    tip: tipLeast + (tipMost - tipLeast) * wave,
                    turn: 2 * Double.pi * phase(time, turnPeriod))
    }

    static func transform(at time: Double, side: Double) -> Transform {
        transform(pose(at: time), side: side)
    }

    static func transform(on date: Date, side: Double) -> Transform {
        transform(at: date.timeIntervalSinceReferenceDate, side: side)
    }

    static func transform(_ pose: Pose, side: Double) -> Transform {
        let spinCos = cos(pose.spin), spinSin = sin(pose.spin)
        let lean = cos(pose.tip)
        let turnCos = cos(pose.turn), turnSin = sin(pose.turn)
        let a = turnCos * spinCos - turnSin * lean * spinSin
        let b = turnSin * spinCos + turnCos * lean * spinSin
        let c = -turnCos * spinSin - turnSin * lean * spinCos
        let d = -turnSin * spinSin + turnCos * lean * spinCos
        let middle = side / 2
        return Transform(a: a, b: b, c: c, d: d,
                         tx: middle - (a + c) * middle,
                         ty: middle - (b + d) * middle)
    }

    static func point(_ angle: Double, at pose: Pose) -> Point {
        let shape = transform(pose, side: 0)
        let x = cos(angle), y = sin(angle)
        return Point(x: shape.a * x + shape.c * y, y: shape.b * x + shape.d * y)
    }

    static func outline(at time: Double, points: Int = 72) -> [Point] {
        let pose = pose(at: time)
        return (0..<points).map { point(2 * Double.pi * Double($0) / Double(points), at: pose) }
    }

    private static func phase(_ time: Double, _ period: Double) -> Double {
        let share = time.truncatingRemainder(dividingBy: period) / period
        return share < 0 ? share + 1 : share
    }
}
