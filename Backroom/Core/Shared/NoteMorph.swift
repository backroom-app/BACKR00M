import Foundation

enum NoteMorph {
    typealias Point = LoadingRing.Point

    struct Outline: Equatable, Sendable {
        let outer: [Point]
        let inner: [Point]
    }

    static let count = 96
    static let settingKey = "AMRWholeNoteLoadingRing"
    static let period = 3.2
    static let start = -Double.pi / 2
    static let noteHeight = 0.72
    static let holeLength = 0.46
    static let holeWidth = 0.26
    static let holeTilt = -35 * Double.pi / 180
    private static let dense = 2048

    static func ring(band: Double) -> Outline {
        Outline(outer: oval(width: 1, height: 1, tilt: 0), inner: oval(width: 1 - band, height: 1 - band, tilt: 0))
    }

    static func wholeNote() -> Outline {
        Outline(outer: oval(width: 1, height: noteHeight, tilt: 0),
                inner: oval(width: holeLength, height: holeWidth, tilt: holeTilt))
    }

    static func between(_ from: Outline, _ to: Outline, t: Double) -> Outline {
        Outline(outer: mix(from.outer, to.outer, t), inner: mix(from.inner, to.inner, t))
    }

    static func share(at time: Double) -> Double {
        var phase = time.truncatingRemainder(dividingBy: period) / period
        if phase < 0 { phase += 1 }
        let there = phase < 0.5 ? 2 * phase : 2 - 2 * phase
        return there * there * (3 - 2 * there)
    }

    static func outline(at time: Double, from ring: Outline, to note: Outline) -> Outline {
        between(ring, note, t: share(at: time))
    }

    private static func mix(_ from: [Point], _ to: [Point], _ t: Double) -> [Point] {
        if t <= 0 { return from }
        if t >= 1 { return to }
        return zip(from, to).map { Point(x: $0.x + ($1.x - $0.x) * t, y: $0.y + ($1.y - $0.y) * t) }
    }

    private static func oval(width: Double, height: Double, tilt: Double) -> [Point] {
        let turnCos = cos(tilt), turnSin = sin(tilt)
        let path = (0..<dense).map { step -> Point in
            let angle = 2 * Double.pi * Double(step) / Double(dense)
            let x = width * cos(angle), y = height * sin(angle)
            return Point(x: x * turnCos - y * turnSin, y: x * turnSin + y * turnCos)
        }
        let first = path.indices.min { offStart(path[$0]) < offStart(path[$1]) } ?? 0
        return evenly(Array(path[first...] + path[..<first]))
    }

    private static func offStart(_ point: Point) -> Double {
        let gap = abs(atan2(point.y, point.x) - start)
        return min(gap, 2 * Double.pi - gap)
    }

    private static func evenly(_ path: [Point]) -> [Point] {
        var lengths = [0.0]
        for index in path.indices {
            let next = path[(index + 1) % path.count]
            lengths.append(lengths[index] + hypot(next.x - path[index].x, next.y - path[index].y))
        }
        let total = lengths[path.count]
        var out: [Point] = []
        var segment = 0
        for step in 0..<count {
            let wanted = total * Double(step) / Double(count)
            while lengths[segment + 1] < wanted { segment += 1 }
            let from = path[segment], to = path[(segment + 1) % path.count]
            let span = lengths[segment + 1] - lengths[segment]
            let share = span > 0 ? (wanted - lengths[segment]) / span : 0
            out.append(Point(x: from.x + (to.x - from.x) * share, y: from.y + (to.y - from.y) * share))
        }
        return out
    }
}
