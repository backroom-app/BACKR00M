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

    static func point(_ angle: Double, at pose: Pose) -> Point {
        let along = angle + pose.spin
        let x = cos(along), y = sin(along) * cos(pose.tip)
        return Point(x: x * cos(pose.turn) - y * sin(pose.turn),
                     y: x * sin(pose.turn) + y * cos(pose.turn))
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
