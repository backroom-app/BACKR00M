import Foundation

struct HeardWord: Equatable, Sendable {
    let text: String
    let start: Double
    let end: Double
    var confidence: Double? = nil
}

struct TimedLyricLine: Equatable, Sendable {
    let text: String
    let start: Double
    var end: Double? = nil
    var words: [HeardWord] = []
}

struct CleanFade: Equatable, Hashable, Codable, Sendable {
    let start: Double
    let end: Double

    func overlaps(_ other: CleanFade, within gap: Double = 0) -> Bool {
        start <= other.end + gap && other.start <= end + gap
    }

    func shifted(by offset: Double) -> CleanFade {
        CleanFade(start: start + offset, end: end + offset)
    }
}

struct CleanPlan: Equatable, Sendable {
    var fades: [CleanFade]
    var wordCount: Int
    var unclear: [Double]
}

struct CleanMapJoin: Equatable, Sendable {
    let plan: CleanPlan
    let agrees: Bool
}

enum CleanPlanner {
    static let clearConfidence = 0.6
    static let unclearConfidence = 0.35
    static let shortestWord = 0.12
    static let lineSearchPad = 0.4

    static func plan(heard: [HeardWord], lyrics: [TimedLyricLine] = [], songLength: Double? = nil) -> CleanPlan {
        var fades = heard.filter { WorkSafeWords.isExplicit($0.text) }.map(fade)
        var unclear: [Double] = []
        let lines = lyrics.sorted { $0.start < $1.start }
        for (index, line) in lines.enumerated() {
            let wanted = WorkSafeWords.count(in: line.text)
            guard wanted > 0 else { continue }
            let lineEnd = line.end ?? (index + 1 < lines.count ? lines[index + 1].start : songLength ?? line.start + 8)
            let window = CleanFade(start: line.start - lineSearchPad, end: lineEnd + lineSearchPad)
            let placed = fades.filter { $0.overlaps(window) }.count
            guard placed < wanted else { continue }
            let timedWords = line.words.filter { WorkSafeWords.isExplicit($0.text) }.map(fade)
            let missing = timedWords.filter { word in !fades.contains { $0.overlaps(word) } }
            fades += missing
            if placed + missing.count < wanted { unclear.append(line.start) }
        }
        if lines.isEmpty { unclear += mumbled(heard) }
        let count = fades.count
        return CleanPlan(fades: merged(fades), wordCount: count, unclear: Array(Set(unclear)).sorted())
    }

    static func fade(_ word: HeardWord) -> CleanFade {
        let length = max(word.end - word.start, shortestWord)
        return CleanFade(start: word.start, end: word.start + length)
    }

    static func mumbled(_ heard: [HeardWord]) -> [Double] {
        var starts: [Double] = []
        var run: [HeardWord] = []
        func close() {
            if run.count >= 3, let first = run.first { starts.append(first.start) }
            run = []
        }
        for word in heard {
            if let confidence = word.confidence, confidence < unclearConfidence {
                run.append(word)
            } else {
                close()
            }
        }
        close()
        return starts
    }

    static func merged(_ fades: [CleanFade], gap: Double = 0.05) -> [CleanFade] {
        var out: [CleanFade] = []
        for fade in fades.sorted(by: { $0.start < $1.start }) {
            if let last = out.last, last.overlaps(fade, within: gap) {
                out[out.count - 1] = CleanFade(start: last.start, end: max(last.end, fade.end))
            } else {
                out.append(fade)
            }
        }
        return out
    }

    static func union(_ a: [CleanFade], _ b: [CleanFade]) -> [CleanFade] {
        merged(a + b)
    }

    static func confirmed(_ fades: [CleanFade], heard: [HeardWord], pad: Double = 0.25) -> Bool {
        fades.allSatisfy { keeps($0, heard: heard, pad: pad) }
    }

    static func joined(_ plan: CleanPlan, theirs: [CleanFade], theirWords: Int, heard: [HeardWord], pad: Double = 0.25) -> CleanMapJoin {
        let kept = theirs.filter { keeps($0, heard: heard, pad: pad) }
        let agrees = kept.count == theirs.count
        let words = agrees ? max(plan.wordCount, theirWords) : max(plan.wordCount, kept.count)
        let fades = union(plan.fades, kept)
        return CleanMapJoin(plan: CleanPlan(fades: fades, wordCount: words, unclear: plan.unclear), agrees: agrees)
    }

    static let longestSharedFade = 10.0
    static let mostSharedFades = 2000

    static func shareable(_ fades: [CleanFade], offset: Double, lengthMs: Int) -> [CleanFade] {
        let last = Double(lengthMs) / 1000 + longestSharedFade
        var out: [CleanFade] = []
        for fade in fades.map({ $0.shifted(by: -offset) }) {
            var start = max(fade.start, 0)
            let end = min(fade.end, last)
            while end - start > 0.001 {
                let piece = min(end, start + longestSharedFade)
                out.append(CleanFade(start: start, end: piece))
                start = piece
            }
        }
        return Array(out.prefix(mostSharedFades))
    }

    private static func keeps(_ fade: CleanFade, heard: [HeardWord], pad: Double) -> Bool {
        let near = heard.filter { $0.end >= fade.start - pad && $0.start <= fade.end + pad }
        if near.contains(where: { WorkSafeWords.isExplicit($0.text) }) { return true }
        let clear = near.filter { ($0.confidence ?? 1) >= clearConfidence }
        return clear.isEmpty
    }
}

enum CleanPrune {
    struct Plan: Equatable, Sendable {
        let droppedIDs: Set<String>
        let droppedFiles: Set<String>
    }

    static func plan(files: [String: String], libraryIDs: Set<String>, saved: (String) -> Bool) -> Plan {
        guard !libraryIDs.isEmpty else { return Plan(droppedIDs: [], droppedFiles: []) }
        let dropped = Set(files.keys.filter { !libraryIDs.contains($0) && !saved($0) })
        let kept = Set(files.filter { !dropped.contains($0.key) }.values)
        let gone = Set(files.filter { dropped.contains($0.key) }.values).subtracting(kept)
        return Plan(droppedIDs: dropped, droppedFiles: gone)
    }
}
