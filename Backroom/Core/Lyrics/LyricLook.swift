import Foundation

enum LyricLook {
    struct Line: Equatable, Sendable {
        let scale: Double
        let blur: Double
        let alpha: Double
        let lift: Double
        let glow: Double
        let delay: Double
    }

    struct Break: Equatable, Sendable {
        let before: Int
        let from: TimeInterval
        let to: TimeInterval
    }

    static let otherScale = 0.97
    static let dim = 0.30
    static let unsyncedAlpha = 0.42
    static let blurStep = 1.2
    static let blurMost = 4.0
    static let cascadeStep = 0.04
    static let cascadeMost = 8
    static let lift = 3.0
    static let glow = 8.0
    static let lineChange = 0.3
    static let springDamping = 0.9
    static let blurChange = 0.6
    static let wordLift = 2.5
    static let secondShare = 24.0 / 30.0
    static let breakLeast: TimeInterval = 5
    static let breakDots = 3
    static let tickReach: TimeInterval = 0.2
    static let jumpLeast: TimeInterval = 0.75
    static let scrubGlide: TimeInterval = 0.2

    static func line(at index: Int, active: Int?, synced: Bool, scrolling: Bool, reduceMotion: Bool) -> Line {
        guard synced else {
            return Line(scale: 1, blur: 0, alpha: unsyncedAlpha, lift: 0, glow: 0, delay: 0)
        }
        let distance = abs(index - (active ?? -1))
        guard distance > 0 else {
            return Line(scale: 1, blur: 0, alpha: 1, lift: reduceMotion ? 0 : lift, glow: glow, delay: 0)
        }
        let blur = scrolling ? 0 : min(Double(distance) * blurStep, blurMost)
        let delay = reduceMotion ? 0 : Double(min(distance, cascadeMost)) * cascadeStep
        return Line(scale: reduceMotion ? 1 : otherScale, blur: blur, alpha: dim, lift: 0, glow: 0, delay: delay)
    }

    static func now(clock: TimeInterval, stampedAt: Date, at date: Date, playing: Bool = true) -> TimeInterval {
        guard playing else { return clock }
        return clock + min(max(date.timeIntervalSince(stampedAt), 0), tickReach)
    }

    static func jumped(from old: TimeInterval, to new: TimeInterval, after elapsed: TimeInterval, playing: Bool) -> Bool {
        let expected = old + (playing ? max(elapsed, 0) : 0)
        return abs(new - expected) > jumpLeast
    }

    static func restingFill(_ fill: Double, edges: [Double]) -> Double {
        guard fill > 0, fill < 1 else { return fill }
        return ([0, 1] + edges).min { abs($0 - fill) < abs($1 - fill) } ?? fill
    }

    static func secondSize(forLine size: Double) -> Double {
        (size * secondShare).rounded()
    }

    static func fill(start: TimeInterval, end: TimeInterval, now: TimeInterval) -> Double {
        guard end > start else { return now >= start ? 1 : 0 }
        return min(max((now - start) / (end - start), 0), 1)
    }

    static func breaks(in lines: [LyricLine]) -> [Break] {
        let timed = lines.indices.filter { lines[$0].time != nil }
        guard let first = timed.first, let firstTime = lines[first].time else { return [] }
        var found: [Break] = []
        if firstTime >= breakLeast {
            found.append(Break(before: first, from: 0, to: firstTime))
        }
        for (place, index) in timed.enumerated().dropLast() {
            let next = timed[place + 1]
            guard let start = lines[index].time, let nextTime = lines[next].time else { continue }
            let line = lines[index]
            let blank = line.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let from: TimeInterval
            if blank {
                from = start
            } else if let lastEnd = line.words.map(\.end).max() {
                from = lastEnd
            } else {
                continue
            }
            if nextTime - from >= breakLeast {
                found.append(Break(before: next, from: from, to: nextTime))
            }
        }
        return found
    }

    static func progress(of gap: Break, now: TimeInterval) -> Double? {
        guard now >= gap.from, now < gap.to, gap.to > gap.from else { return nil }
        return (now - gap.from) / (gap.to - gap.from)
    }

    static func dot(_ place: Int, progress: Double) -> Double {
        let lit = min(max(progress * Double(breakDots) - Double(place), 0), 1)
        return dim + (1 - dim) * lit
    }
}
