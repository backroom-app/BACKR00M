// Vitrine port of Shared/Lyrics/KaraokeTiming.m (word-estimate half)
// (My-Name-Is-Jeff/vitrine, GPL-3.0).
//
// Vitrine times whole lines from the source and estimates the words inside a
// line-timed line so it can sweep word by word: 350 ms base + 75 ms per
// letter, CJK syllables counting 3, +2 weight per word for the breath
// between words, clamped to >= 60 % of the gap to the next line and <= 1.8x
// the estimate. Unspaced scripts split per syllable; Thai/Lao/Myanmar/Khmer
// split at the system dictionary's words. This file is that algorithm in
// Swift, operating on the app's own LyricWord model so no Spotify types cross
// the bridge. Constants and behavior match Vitrine exactly.

import Foundation

enum VitrineWordTiming {
    static let lineBaseMs = 350
    static let msPerLetter = 75
    static let minGapShare = 0.6
    static let maxStretch = 1.8
    static let wordWeight = 2
    static let syllableLetters = 3

    /// Fill word times for a line-timed line. `gapMs` is the time to the next
    /// line (0 for the last). Returns (start,end) per word in ms.
    static func estimateWords(line text: String, startMs: Int, gapMs: Int) -> [(start: Int, end: Int)] {
        let pieces = piecesOf(text)
        guard !pieces.isEmpty else { return [] }
        var letters = 0, weight = 0
        for p in pieces {
            let c = lettersIn(p)
            letters += c
            weight += c + wordWeight
        }
        let estimate = lineBaseMs + letters * msPerLetter
        var sung = estimate
        if gapMs > 0 {
            sung = max(Int(Double(gapMs) * minGapShare), min(Int(Double(estimate) * maxStretch), gapMs))
            if estimate > 0 { sung = min(sung, max(estimate, Int(Double(gapMs) * minGapShare))) }
            sung = min(sung, gapMs)
        }
        // Distribute `sung` across pieces by weight.
        var out: [(Int, Int)] = []
        var cursor = startMs
        let totalWeight = max(weight, 1)
        for (i, p) in pieces.enumerated() {
            let w = lettersIn(p) + wordWeight
            let dur: Int
            if i == pieces.count - 1 {
                dur = max(0, startMs + sung - cursor)
            } else {
                dur = Int(Double(sung) * Double(w) / Double(totalWeight))
            }
            out.append((cursor, cursor + dur))
            cursor += dur
        }
        return out
    }

    // MARK: - pieces (mirrors piecesOf / lettersIn in KaraokeTiming.m)

    static func isUnspaced(_ s: String) -> Bool {
        s.unicodeScalars.contains { isUnspacedScalar($0.value) }
    }

    static func isUnspacedScalar(_ v: UInt32) -> Bool {
        switch v {
        case 0x3000..<0x3040, 0x3040..<0x3100, 0x3400..<0x3DA0,
             0x4E00..<0xA000, 0xAC00..<0xD7A4, 0xF900..<0xFB00,
             0xFF66..<0xFF9E:
            return true
        default:
            return false
        }
    }

    static func isDictionaryScalar(_ v: UInt32) -> Bool {
        switch v {
        case 0x0E00..<0x0F00, 0x1000..<0x10A0, 0x1780..<0x1800:
            return true
        default:
            return false
        }
    }

    static func lettersIn(_ text: String) -> Int {
        var count = 0
        for ch in text {
            guard let v = ch.unicodeScalars.first?.value else { continue }
            if isUnspacedScalar(v) { count += syllableLetters }
            else if ch.isLetter || ch.isNumber { count += 1 }
        }
        return count
    }

    static func piecesOf(_ line: String) -> [String] {
        var pieces: [String] = []
        for token in line.split(whereSeparator: \.isWhitespace) {
            let t = String(token)
            if t.isEmpty { continue }
            if t.unicodeScalars.contains(where: { isDictionaryScalar($0.value) }) {
                t.enumerateSubstrings(in: t.startIndex..<t.endIndex, options: .byWords) { word, _, _, _ in
                    if let word { pieces.append(word) }
                }
                continue
            }
            if isUnspaced(t) {
                var run = ""
                for ch in t {
                    guard let v = ch.unicodeScalars.first?.value else { continue }
                    if !isUnspacedScalar(v) { run.append(ch); continue }
                    if !run.isEmpty { pieces.append(run); run = "" }
                    pieces.append(String(ch))
                }
                if !run.isEmpty { pieces.append(run) }
            } else {
                pieces.append(t)
            }
        }
        return pieces
    }
}
