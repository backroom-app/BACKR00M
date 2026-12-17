import UIKit

@MainActor
final class MusicNPSyncedLyricsTextContainer {
    typealias Line = MusicNPSyncedLyricsLineLayer.Line
    typealias Word = MusicNPSyncedLyricsLineLayer.Word

    struct Input {
        var adjustedText: String
        var words: [MusicNPLyricsWord]
        var transliteratedText: String?
        var transliteratedWords: [MusicNPLyricsWord]?
        var language: Locale.Language?
        var specs: MusicNPLyricsSpecs
        var kind: UInt8
        var alignment: NSTextAlignment
        var direction: UInt8
    }

    @MainActor
    final class TextLayoutDiffMetadata {
        var previousLines: [Line]
        var previousWords: [ObjectIdentifier: [Word]]
        var previousLineFrames: [ObjectIdentifier: CGRect]
        var reusedLines: [Line] = []
        var previousTextContainerFrame: CGRect
        var previousTransliteratedText: String?

        init(container: MusicNPSyncedLyricsTextContainer) {
            previousLines = container.lines
            previousWords = Dictionary(uniqueKeysWithValues: container.lines.map { (ObjectIdentifier($0), $0.words) })
            previousLineFrames = Dictionary(uniqueKeysWithValues: container.lines.map { (ObjectIdentifier($0), $0.frame) })
            previousTextContainerFrame = container.frame
            previousTransliteratedText = container.transliterationText
        }
    }

    @MainActor
    final class Builder {
        var textKitManager: MusicNPLyricsTextKitManager?
        var textContainer: MusicNPSyncedLyricsTextContainer?
        var textLayoutDiffMetadata: TextLayoutDiffMetadata?
        var lineBreakAdjustmentCountMap: [Int: Int] = [:]
        var renderedDirection: UInt8 = 0

        // 0x100e75220
        func makeTextKitManager(size: CGSize, input: Input) -> MusicNPLyricsTextKitManager {
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = input.alignment
            paragraph.lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: 3)
            let font = input.kind == 1 ? input.specs.subtitleFont : input.specs.titleFont
            if !input.specs.flagD8 {
                paragraph.lineSpacing = input.specs.metricD0 - CTFontGetAscent(font) + CTFontGetDescent(font)
            }
            if MusicNPTrackTitleStackViewLabel.containsExcessiveHeightCharacters(input.adjustedText) {
                var left: CGFloat = 0
                var top: CGFloat = 0
                var right: CGFloat = 0
                var bottom: CGFloat = 0
                _ = MusicNPPrivateUIKit.fontGetLanguageAwareOutsets(font, &left, &top, &right, &bottom)
                paragraph.lineSpacing += top + bottom
            }
            var languageIdentifier = ""
            if let language = input.language, language.script == nil, let code = language.languageCode {
                languageIdentifier = code.identifier
            }
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .paragraphStyle: paragraph,
                .foregroundColor: CGColor(red: 1, green: 1, blue: 1, alpha: 1),
                .languageIdentifier: languageIdentifier,
            ]
            let string = NSAttributedString(string: input.adjustedText, attributes: attributes)
            let manager: MusicNPLyricsTextKitManager
            if let existing = textKitManager {
                if existing.contentStorage.attributedString != string {
                    existing.update(with: string)
                }
                manager = existing
            } else {
                manager = MusicNPLyricsTextKitManager(text: string, size: size)
                textKitManager = manager
            }
            if manager.container.size.width != size.width {
                manager.update(with: size)
                lineBreakAdjustmentCountMap = [:]
            }
            if let fragment = manager.fragments.first {
                renderedDirection = Self.resolvedBaseWritingDirection(of: fragment) == 1 ? 1 : 0
            } else {
                renderedDirection = 0
            }
            return manager
        }

        static func resolvedBaseWritingDirection(of fragment: NSTextLayoutFragment) -> Int {
            let selector = NSSelectorFromString("resolvedBaseWritingDirection")
            guard let method = class_getInstanceMethod(object_getClass(fragment), selector) else {
                return 0
            }
            let function = unsafeBitCast(method_getImplementation(method), to: (@convention(c) (AnyObject, Selector) -> Int).self)
            return function(fragment, selector)
        }

        struct LayoutState {
            var lines: [Line] = []
            var previousLines: [Line]
            var reusedLines: [Line] = []
            var offset = 0
            var yOffset: CGFloat = 0
            var maxWidth: CGFloat = 0
            var stringLength = 0
            var words: [Word] = []
        }

        // 0x100e761fc
        func layoutText(force: Bool, size: CGSize, input: Input, updateTranslationLabel: (CGFloat, Bool) -> Void) -> MusicNPSyncedLyricsTextContainer? {
            var previousLines = textContainer?.lines ?? []
            if let container = textContainer {
                let previousText = container.text.replacingOccurrences(of: "\n", with: "")
                if previousText == input.adjustedText.replacingOccurrences(of: "\n", with: "") {
                    if container.transliterationText == input.transliteratedText, !force {
                        updateTranslationLabel(size.width, false) // 0x100e79904
                        return container
                    }
                    if textLayoutDiffMetadata == nil {
                        textLayoutDiffMetadata = TextLayoutDiffMetadata(container: container)
                    }
                } else {
                    lineBreakAdjustmentCountMap = [:]
                    container.removeLayers() // 0x100e8ad34
                    textContainer = nil
                    previousLines = []
                }
            }
            let manager = makeTextKitManager(size: size, input: input)
            let usage = manager.layoutManager.usageBoundsForTextContainer
            var width = usage.maxX
            var height = usage.height
            var state = LayoutState(previousLines: previousLines)
            for lineWithFrame in manager.linesWithFrames() {
                makeLine(
                    lineWithFrame.line,
                    ctLine: MusicNPLyricsTextKitManager.lineRef(of: lineWithFrame.line),
                    frame: lineWithFrame.frame,
                    range: lineWithFrame.range,
                    isTransliteration: false,
                    size: size,
                    state: &state,
                    manager: manager,
                    input: input
                )
            }
            if input.transliteratedText != nil {
                width = max(state.maxWidth, width)
                if input.alignment == .right {
                    let shift = width - usage.maxX
                    let direction = renderedDirection == 2 ? input.direction : renderedDirection
                    for line in state.lines {
                        let mismatched = line.isTransliteration && line.direction != direction
                        var newFrame = line.frame
                        if direction != 1 || mismatched {
                            newFrame.origin.x = width - newFrame.width
                        } else {
                            newFrame.origin.x = shift + newFrame.origin.x
                        }
                        if !newFrame.equalTo(line.frame) {
                            line.frame = newFrame
                            line.lastProgressedToSyllable = nil
                        }
                    }
                }
                if let last = state.lines.last {
                    height = last.frame.maxY
                }
            }
            let frame = CGRect(x: 0, y: 0, width: width, height: height)
            let container: MusicNPSyncedLyricsTextContainer
            var frameChanged = true
            if let existing = textContainer {
                frameChanged = !existing.frame.equalTo(frame)
                existing.text = input.adjustedText
                existing.transliterationText = input.transliteratedText
                existing.lines = state.lines
                existing.frame = frame
                container = existing
            } else {
                container = MusicNPSyncedLyricsTextContainer(text: input.adjustedText, transliterationText: input.transliteratedText, lines: state.lines, frame: frame)
                textContainer = container
            }
            updateTranslationLabel(size.width, frameChanged) // 0x100e79904
            textLayoutDiffMetadata?.reusedLines = state.reusedLines // 0x100e76cb0
            return container
        }

        // 0x100e775cc
        func makeLine(
            _ textLine: NSTextLineFragment,
            ctLine: CTLine,
            frame textFrame: CGRect,
            range: NSRange,
            isTransliteration: Bool,
            size: CGSize,
            state: inout LayoutState,
            manager: MusicNPLyricsTextKitManager,
            input: Input
        ) {
            let lineText = Self.trimmed((input.adjustedText as NSString).substring(with: textLine.characterRange).replacingOccurrences(of: "\n", with: "")) // 0x100e0c898
            var reused: Line?
            let isFirst = state.lines.isEmpty
            if let index = state.previousLines.firstIndex(where: { isFirst || $0.text == lineText }) { // 0x100ef1170
                reused = state.previousLines.remove(at: index) // 0x100ef14c4
            }
            var frame = textFrame
            frame.origin.y += state.yOffset
            let bounds = MusicNPLyricsTextKitManager.bounds(of: textLine, type: 0, options: 0)
            let built = MusicNPSyncedLyricsWordBuilder.makeWords(
                line: ctLine,
                lineFrame: frame,
                baseline: bounds.origin.y,
                lyricWords: input.words,
                text: input.adjustedText,
                offset: state.offset,
                lineStart: isTransliteration ? 0 : range.location,
                previousWords: reused?.words ?? [],
                specs: input.specs
            )
            state.words = built.words
            state.offset = built.offset
            if input.alignment == .right {
                let usageMaxX = manager.layoutManager.usageBoundsForTextContainer.maxX
                var aligns = abs(size.width - usageMaxX) >= 1
                if let last = built.words.last, abs(last.frame.maxX - frame.width) >= 1 {
                    frame.size.width = last.frame.maxX
                    aligns = true
                }
                if aligns {
                    let overflow = frame.maxX - size.width
                    frame.origin.x = (usageMaxX - frame.width) + (overflow > 0 ? overflow : 0)
                }
            }
            state.stringLength += CTLineGetStringRange(ctLine).length // 0x100e05b58
            if let line = reused {
                line.words = built.words
                line.startTime = Self.startTime(of: built.words) // 0x100e696d8
                line.endTime = Self.endTime(of: built.words)
                line.text = lineText
                let oldFrame = line.frame
                line.frame = frame
                if !frame.equalTo(oldFrame) {
                    line.lastProgressedToSyllable = nil
                }
                line.characterRange = textLine.characterRange
                Self.appendNew(line, to: &state.lines)
                Self.appendNew(line, to: &state.reusedLines)
            } else {
                let line = Line()
                line.words = built.words
                line.startTime = Self.startTime(of: built.words)
                line.endTime = Self.endTime(of: built.words)
                line.text = lineText
                line.characterRange = textLine.characterRange
                line.frame = frame
                line.isTransliteration = false
                line.animationKind = 0
                line.direction = renderedDirection == 2 ? input.direction : renderedDirection
                Self.appendNew(line, to: &state.lines)
            }
            if state.maxWidth < frame.width {
                state.maxWidth = frame.width
            }
            if isTransliteration {
                return
            }
            if (input.adjustedText as NSString).substring(with: range).contains("\n") {
                state.offset += 1
            }
        }

        // 0x100ef1170, 0x100e680bc
        static func appendNew(_ line: Line, to lines: inout [Line]) {
            if !lines.contains(where: { $0 === line }) {
                lines.append(line)
            }
        }

        static func trimmed(_ string: String) -> String {
            var set = CharacterSet.whitespacesAndNewlines
            set.insert(charactersIn: "\u{a0}")
            return string.trimmingCharacters(in: set)
        }

        // 0x100e780e4
        static func startTime(of words: [Word]) -> Double {
            words.map { $0.syllables.first?.startTime ?? 0 }.sorted().first ?? 0 // 0x100e84dd4
        }

        // 0x100e782a4
        static func endTime(of words: [Word]) -> Double {
            words.map { $0.syllables.last?.endTime ?? 0 }.sorted().last ?? 0 // 0x100e84dd4
        }
    }

    var text: String
    var transliterationText: String?
    var lines: [Line]
    var frame: CGRect
    var layers: [CALayer]?

    init(text: String, transliterationText: String?, lines: [Line], frame: CGRect) {
        self.text = text
        self.transliterationText = transliterationText
        self.lines = lines
        self.frame = frame
    }

    // 0x100e8ad34
    func removeLayers() {
        for line in lines {
            for word in line.words {
                for syllable in word.syllables {
                    syllable.layer?.removeFromSuperlayer()
                    syllable.layer = nil
                    syllable.animationStatus = .initialState
                    for glyph in syllable.glyphs {
                        glyph.layer?.removeFromSuperlayer()
                        glyph.layer = nil
                    }
                }
                word.layer?.removeFromSuperlayer()
                word.layer = nil
                word.animationStatus = .initialState
            }
            line.layer?.removeFromSuperlayer()
            line.layer = nil
        }
    }
}
