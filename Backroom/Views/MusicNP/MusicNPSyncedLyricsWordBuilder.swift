import UIKit

@MainActor
enum MusicNPSyncedLyricsWordBuilder {
    typealias Word = MusicNPSyncedLyricsLineLayer.Word
    typealias Syllable = MusicNPSyncedLyricsLineLayer.Syllable
    typealias Glyph = MusicNPSyncedLyricsLineLayer.Glyph

    // 0x100e05a70
    static func runs(of line: CTLine) -> [CTRun] {
        CTLineGetGlyphRuns(line) as? [CTRun] ?? []
    }

    static let runGetFont: @convention(c) (CTRun) -> Unmanaged<CTFont> = {
        PrivateSymbol.ctRunGetFont.resolved({ unsafeBitCast($0, to: (@convention(c) (CTRun) -> Unmanaged<CTFont>).self) }, absent: nil)!
    }()

    // 0x100e060e0
    static func positions(of run: CTRun) -> [CGPoint] {
        var positions = [CGPoint](repeating: .zero, count: CTRunGetGlyphCount(run))
        CTRunGetPositions(run, CFRange(location: 0, length: 0), &positions)
        return positions
    }

    // 0x100e061c8
    static func stringIndices(of run: CTRun) -> [Int] {
        var indices = [CFIndex](repeating: 0, count: CTRunGetGlyphCount(run))
        CTRunGetStringIndices(run, CFRange(location: 0, length: 0), &indices)
        return indices
    }

    // 0x100e05b8c
    static func glyphRange(forCharacterRange range: NSRange, stringIndices indices: [Int]) -> NSRange? {
        let characters = IndexSet(integersIn: range.location..<(range.location + range.length))
        var glyphs = IndexSet()
        for (glyph, index) in indices.enumerated() where characters.contains(index) {
            glyphs.insert(glyph)
        }
        guard let first = glyphs.rangeView.first else {
            return nil
        }
        return NSRange(location: first.lowerBound, length: first.count)
    }

    // 0x100e05f5c
    static func imageBounds(of run: CTRun, glyphRange: NSRange, positions: [CGPoint]?, scale: CGFloat) -> CGRect {
        let bounds = CTRunGetImageBounds(run, nil, CFRange(location: glyphRange.location, length: glyphRange.length))
        let positions = positions ?? Self.positions(of: run)
        let width = bounds.width + abs(positions[glyphRange.location].x - bounds.origin.x)
        let x = (scale * bounds.origin.x).rounded(.down) / scale
        let y = (scale * bounds.origin.y).rounded(.down) / scale
        let roundedWidth = (scale * (width + (bounds.origin.x - x))).rounded(.up) / scale
        let roundedHeight = (scale * (bounds.height + (bounds.origin.y - y))).rounded(.up) / scale
        return CGRect(x: x, y: y, width: roundedWidth, height: roundedHeight)
    }

    // 0x100e06174
    static func imageBounds(of run: CTRun, glyphIndex: Int, positions: [CGPoint], scale: CGFloat) -> CGRect {
        imageBounds(of: run, glyphRange: NSRange(location: glyphIndex, length: 1), positions: positions, scale: scale)
    }

    static func wordCharacterRange(_ word: MusicNPLyricsWord, offset: Int) -> (start: Int, end: Int) {
        let length: Int
        if let first = word.syllables.first, let last = word.syllables.last {
            length = last.range.location + last.range.length - first.range.location
        } else {
            length = 0
        }
        let start = (word.syllables.first?.range.location ?? 0) + offset
        return (start, start + length)
    }

    static func intersection(start: Int, end: Int, runStart: Int, runEnd: Int) -> NSRange? {
        let upper = min(runEnd, end)
        if runStart >= start, runStart < end {
            return NSRange(location: runStart, length: upper - runStart)
        }
        if start >= runStart, start < runEnd {
            return NSRange(location: start, length: upper - start)
        }
        return nil
    }

    // 0x100e79d38
    static func makeWords(
        line ctLine: CTLine,
        lineFrame: CGRect,
        baseline: CGFloat,
        lyricWords: [MusicNPLyricsWord],
        text: String,
        offset initialOffset: Int,
        lineStart: Int,
        previousWords: [Word],
        specs: MusicNPLyricsSpecs
    ) -> (words: [Word], offset: Int) {
        var previous = previousWords
        var result: [Word] = []
        var offset = initialOffset
        let delta = lineStart - CTLineGetStringRange(ctLine).location
        let scale = specs.metric08
        let padding = 1 / scale
        for run in runs(of: ctLine) {
            var height = lineFrame.height
            var textY = baseline
            if MusicNPTrackTitleStackViewLabel.containsExcessiveHeightCharacters(text) {
                var left: CGFloat = 0
                var top: CGFloat = 0
                var right: CGFloat = 0
                var bottom: CGFloat = 0
                _ = MusicNPPrivateUIKit.fontGetLanguageAwareOutsets(runGetFont(run).takeUnretainedValue(), &left, &top, &right, &bottom)
                textY = baseline - (top + bottom)
                height += top + bottom
            }
            let positions = positions(of: run)
            let stringRange = CTRunGetStringRange(run)
            var indices = stringIndices(of: run)
            var runStart = stringRange.location
            if delta != 0 {
                runStart += delta
                indices = indices.map { $0 + delta }
            }
            let runEnd = runStart + stringRange.length
            for lyricWord in lyricWords {
                let bounds = wordCharacterRange(lyricWord, offset: offset)
                guard let local = intersection(start: bounds.start, end: bounds.end, runStart: runStart, runEnd: runEnd), local.length >= 1 else {
                    continue
                }
                guard let range = Range(local, in: text) else {
                    continue
                }
                let wordRange = NSRange(range, in: text) // 0x100e0d674
                let substring = text[range]
                if substring == " " {
                    continue
                }
                if substring == "\n" || substring == "\u{2060}" {
                    offset += 1
                    continue
                }
                guard let glyphs = glyphRange(forCharacterRange: local, stringIndices: indices) else {
                    continue
                }
                let wordBounds = imageBounds(of: run, glyphRange: glyphs, positions: positions, scale: scale)
                let wordX = wordBounds.minX - padding
                let wordWidth = wordBounds.width + 2 * padding
                if let index = previous.firstIndex(where: { reusable($0, text: String(substring), range: wordRange, lyricWord: lyricWord, textY: textY, height: height) }) {
                    let word = previous[index]
                    word.xOffset += wordX - word.frame.origin.x
                    word.frame = CGRect(x: wordX, y: 0, width: wordWidth, height: height)
                    for syllable in word.syllables {
                        syllable.xOffset = word.xOffset
                        for glyph in syllable.glyphs {
                            glyph.xOffset = word.xOffset
                        }
                    }
                    word.originalFrame = word.frame
                    word.index = result.count
                    result.append(word)
                    previous.remove(at: index) // 0x100ec5da4
                    continue
                }
                let word = Word(correspondingLyricWord: lyricWord, text: String(substring), range: wordRange, index: result.count) // 0x100e7b1a8
                word.run = run
                word.frame = CGRect(x: wordX, y: 0, width: wordWidth, height: height)
                word.originalFrame = word.frame
                word.syllables = makeSyllables(
                    lyricWord: lyricWord,
                    run: run,
                    text: text,
                    offset: offset,
                    runStart: runStart,
                    runEnd: runEnd,
                    indices: indices,
                    positions: positions,
                    scale: scale,
                    wordX: wordX,
                    textY: textY,
                    height: height,
                    previousSyllable: result.last?.syllables.last
                )
                result.append(word)
            }
        }
        result.sort { $0.frame.origin.x < $1.frame.origin.x } // 0x100e84c78
        return (result, offset)
    }

    static func reusable(_ word: Word, text: String, range: NSRange, lyricWord: MusicNPLyricsWord, textY: CGFloat, height: CGFloat) -> Bool {
        guard word.text == text, word.range == range else {
            return false
        }
        let firstStart = word.syllables.first?.startTime ?? 0
        if let first = lyricWord.syllables.first {
            if firstStart != first.startTime {
                return false
            }
        } else if firstStart != 0 {
            return false
        }
        let lastEnd = word.syllables.last?.endTime ?? 0
        if let last = lyricWord.syllables.last {
            if lastEnd != last.endTime {
                return false
            }
        } else if lastEnd != 0 {
            return false
        }
        guard let first = word.syllables.first, first.textPosition.y == textY else {
            return false
        }
        return height == word.frame.height
    }

    // 0x100e7a8dc
    static func makeSyllables(
        lyricWord: MusicNPLyricsWord,
        run: CTRun,
        text: String,
        offset: Int,
        runStart: Int,
        runEnd: Int,
        indices: [Int],
        positions: [CGPoint],
        scale: CGFloat,
        wordX: CGFloat,
        textY: CGFloat,
        height: CGFloat,
        previousSyllable: Syllable?
    ) -> [Syllable] {
        let padding = 1 / scale
        var syllables: [Syllable] = []
        for lyricSyllable in lyricWord.syllables {
            let start = lyricSyllable.range.location + offset
            let end = start + lyricSyllable.range.length
            guard let local = intersection(start: start, end: end, runStart: runStart, runEnd: runEnd), local.length >= 1 else {
                continue
            }
            guard let range = Range(local, in: text), let glyphRange = glyphRange(forCharacterRange: local, stringIndices: indices) else {
                continue
            }
            let syllableText = String(text[range])
            let bounds = imageBounds(of: run, glyphRange: glyphRange, positions: positions, scale: scale)
            var glyphs: [Glyph] = []
            for glyphIndex in glyphRange.location..<(glyphRange.location + glyphRange.length) {
                let glyphBounds = imageBounds(of: run, glyphIndex: glyphIndex, positions: positions, scale: scale)
                let character = text[String.Index(utf16Offset: indices[glyphIndex], in: text)]
                let glyph = Glyph(
                    glyphIndex: glyphIndex,
                    textPosition: CGPoint(x: -(glyphBounds.minX - padding), y: textY),
                    run: run,
                    text: String(character),
                    frame: CGRect(x: padding + glyphBounds.minX - wordX, y: 0, width: 2 * padding + glyphBounds.width, height: height)
                )
                glyphs.append(glyph)
            }
            var startTime = lyricSyllable.startTime
            var endTime = lyricSyllable.endTime
            if lyricSyllable.range.length != local.length {
                let duration = lyricSyllable.endTime - lyricSyllable.startTime
                let length = Double(lyricSyllable.range.length)
                if let previousSyllable, previousSyllable.correspondingLyricSyllable == lyricSyllable {
                    startTime = previousSyllable.endTime
                } else {
                    startTime = lyricSyllable.startTime + duration * (Double(local.location - start) / length)
                }
                if local.location + local.length != end {
                    endTime = startTime + duration * (Double(local.length) / length)
                }
            }
            let syllable = Syllable(
                correspondingLyricSyllable: lyricSyllable,
                text: syllableText,
                glyphs: glyphs,
                range: glyphRange,
                run: run,
                textPosition: CGPoint(x: -(bounds.minX - padding), y: textY),
                startTime: startTime,
                endTime: endTime,
                frame: CGRect(x: padding + bounds.minX - wordX, y: 0, width: 2 * padding + bounds.width, height: height)
            )
            syllables.append(syllable)
        }
        return syllables
    }
}
