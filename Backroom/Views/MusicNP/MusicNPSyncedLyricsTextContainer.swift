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

        // 0x100e761fc
        func layoutText(force: Bool, size: CGSize, input: Input) -> MusicNPSyncedLyricsTextContainer? {
            if let container = textContainer {
                let previousText = container.text.replacingOccurrences(of: "\n", with: "")
                if previousText == input.adjustedText.replacingOccurrences(of: "\n", with: "") {
                    if container.transliterationText == input.transliteratedText, !force {
                        return container // 0x100e79904 guess
                    }
                    if textLayoutDiffMetadata == nil {
                        textLayoutDiffMetadata = TextLayoutDiffMetadata(container: container)
                    }
                } else {
                    lineBreakAdjustmentCountMap = [:]
                    container.removeLayers() // 0x100e8ad34
                    textContainer = nil
                }
            }
            var previousLines = textLayoutDiffMetadata?.previousLines ?? []
            let manager = makeTextKitManager(size: size, input: input)
            let usage = manager.layoutManager.usageBoundsForTextContainer
            var lines: [Line] = []
            var offset = 0
            for lineWithFrame in manager.linesWithFrames() {
                let ctLine = MusicNPLyricsTextKitManager.lineRef(of: lineWithFrame.line)
                let line = makeLine(
                    lineWithFrame.line,
                    ctLine: ctLine,
                    frame: lineWithFrame.frame,
                    range: lineWithFrame.range,
                    isTransliteration: false,
                    offset: &offset,
                    previousLines: &previousLines,
                    manager: manager,
                    input: input
                )
                lines.append(line)
            }
            textLayoutDiffMetadata?.previousLines = previousLines // guess
            let height = lines.last.map { $0.frame.maxY } ?? 0
            let frame = CGRect(x: 0, y: 0, width: usage.maxX, height: height)
            if let container = textContainer {
                container.text = input.adjustedText
                container.transliterationText = input.transliteratedText
                container.lines = lines
                container.frame = frame
                return container
            }
            let container = MusicNPSyncedLyricsTextContainer(text: input.adjustedText, transliterationText: input.transliteratedText, lines: lines, frame: frame)
            textContainer = container
            return container
        }

        // 0x100e775cc
        func makeLine(
            _ textLine: NSTextLineFragment,
            ctLine: CTLine,
            frame: CGRect,
            range: NSRange,
            isTransliteration: Bool,
            offset: inout Int,
            previousLines: inout [Line],
            manager: MusicNPLyricsTextKitManager,
            input: Input
        ) -> Line {
            let lineText = Self.trimmed((input.adjustedText as NSString).substring(with: textLine.characterRange).replacingOccurrences(of: "\n", with: "")) // 0x100e0c898
            var reused: Line?
            if let index = previousLines.firstIndex(where: { $0.text == lineText }) { // 0x100ef1170
                reused = previousLines.remove(at: index) // 0x100ef14c4
            }
            let lineFrame = frame // guess
            let bounds = MusicNPLyricsTextKitManager.bounds(of: textLine, type: 0, options: 0)
            let built = MusicNPSyncedLyricsWordBuilder.makeWords(
                line: ctLine,
                lineFrame: lineFrame,
                baseline: bounds.origin.y,
                lyricWords: input.words,
                text: input.adjustedText,
                offset: offset,
                lineStart: isTransliteration ? 0 : range.location,
                previousWords: reused?.words ?? [],
                specs: input.specs
            )
            offset = built.offset
            let height = CTLineGetBoundsWithOptions(ctLine, []).height + input.specs.metric148 // guess
            let line = reused ?? Line()
            line.words = built.words
            line.text = (input.adjustedText as NSString).substring(with: range)
            line.characterRange = range
            line.isTransliteration = isTransliteration
            line.direction = renderedDirection
            line.startTime = Self.startTime(of: built.words)
            line.endTime = Self.endTime(of: built.words)
            var newFrame = CGRect(x: lineFrame.origin.x, y: lineFrame.origin.y, width: lineFrame.width, height: height) // guess
            if input.alignment == .right {
                newFrame.origin.x = manager.layoutManager.usageBoundsForTextContainer.maxX - newFrame.width // guess
            }
            if !newFrame.equalTo(line.frame) {
                line.frame = newFrame
                line.lastProgressedToSyllable = nil
            }
            return line
        }

        static func trimmed(_ string: String) -> String {
            var set = CharacterSet.whitespacesAndNewlines
            set.insert(charactersIn: "\u{a0}")
            return string.trimmingCharacters(in: set)
        }

        // 0x100e780e4
        static func startTime(of words: [Word]) -> Double {
            words.compactMap { $0.syllables.first?.startTime }.min() ?? 0 // 0x100e84dd4 guess
        }

        // 0x100e782a4
        static func endTime(of words: [Word]) -> Double {
            words.compactMap { $0.syllables.last?.endTime }.max() ?? 0 // 0x100e84dd4 guess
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
            line.layer?.removeFromSuperlayer() // guess
        }
        layers = nil
    }
}
