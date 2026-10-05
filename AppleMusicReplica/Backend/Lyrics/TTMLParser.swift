import Foundation

/// Reads TTML lyric files — the word-level format Apple Music uses and the
/// community TTML toolchain produces (Unison serves them verbatim).
///
/// The shape that matters is small and regular:
///
/// ```xml
/// <p begin="0:02.705" end="0:03.322">
///   <span begin="0:02.705" end="0:02.865">What</span>
///   <span begin="0:02.865" end="0:03.027">up,</span>
/// </p>
/// ```
///
/// A paragraph per line, a span per token (sometimes a syllable, not a whole
/// word), times as `HH:MM:SS.mmm` or plain seconds. Everything else in the
/// document — metadata, styling, speaker agents — is ignored.
///
/// Whitespace *between* spans is folded onto the preceding token so that
/// concatenating a line's words reproduces the line, spacing and all.
enum TTMLParser {
    static func parse(_ text: String) -> Lyrics? {
        guard let data = text.data(using: .utf8) else { return nil }
        let delegate = Delegate()
        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.shouldProcessNamespaces = false
        guard parser.parse() else { return nil }

        let lines = delegate.lines.compactMap { builder -> LyricLine? in
            // Characters captured while a span was open never reached the
            // line-level buffer, so when there are tokens they are the source
            // of truth.
            let content = (builder.words.isEmpty
                           ? builder.text
                           : builder.words.map(\.text).joined())
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !content.isEmpty, let begin = builder.begin else { return nil }
            return LyricLine(
                time: begin,
                text: content,
                words: builder.words.map {
                    LyricWord(start: $0.start, end: $0.end, text: $0.text)
                }
            )
        }
        guard !lines.isEmpty else { return nil }
        return Lyrics(lines: lines)
    }

    // MARK: - Accumulators

    private struct WordBuilder {
        let start: TimeInterval
        let end: TimeInterval
        var text: String
    }

    /// Mutable while parsing, converted to the immutable model once the
    /// paragraph closes — which lets `LyricLine` keep its `let`s.
    private struct LineBuilder {
        var begin: TimeInterval?
        var text = ""
        var words: [WordBuilder] = []
    }

    private final class Delegate: NSObject, XMLParserDelegate {
        var lines: [LineBuilder] = []
        private var line: LineBuilder?
        private var word: WordBuilder?

        func parser(_ parser: XMLParser,
                    didStartElement elementName: String,
                    namespaceURI: String?,
                    qualifiedName qName: String?,
                    attributes attributeDict: [String: String]) {
            switch elementName {
            case "p":
                line = LineBuilder(begin: time(attributeDict["begin"]))
            case "span" where line != nil && word == nil:
                // A span without its own timing is decoration, not a token; its
                // characters still land in the line text below. The `word == nil`
                // guard keeps a nested span — background-vocal markup wraps its
                // own span in a role-only span — from clobbering the token it
                // sits inside.
                if let begin = time(attributeDict["begin"]) {
                    word = WordBuilder(start: begin,
                                       end: time(attributeDict["end"]) ?? begin,
                                       text: "")
                }
            case "br":
                line?.text += "\n"
            default:
                break
            }
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            if word != nil {
                word?.text += string
            } else if line != nil {
                // Whitespace sitting between two spans belongs to the token
                // before it, so joining the words rebuilds the line with its
                // original spacing intact.
                if var last = line?.words.popLast() {
                    last.text += string
                    line?.words.append(last)
                } else {
                    line?.text += string
                }
            }
        }

        func parser(_ parser: XMLParser,
                    didEndElement elementName: String,
                    namespaceURI: String?,
                    qualifiedName qName: String?) {
            switch elementName {
            case "span":
                guard let finished = word else { break }
                word = nil
                line?.words.append(finished)
            case "p":
                guard let finished = line else { break }
                line = nil
                lines.append(finished)
            default:
                break
            }
        }

        /// `HH:MM:SS.mmm`, `MM:SS.mmm`, plain seconds, or a `ms`/`s` suffix.
        private func time(_ raw: String?) -> TimeInterval? {
            guard let raw else { return nil }
            let trimmed = raw.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { return nil }

            if trimmed.hasSuffix("ms") {
                return Double(trimmed.dropLast(2)).map { $0 / 1000 }
            }
            if trimmed.hasSuffix("s") {
                return Double(trimmed.dropLast())
            }

            let parts = trimmed.split(separator: ":")
            switch parts.count {
            case 1:
                return Double(parts[0])
            case 2:
                guard let minutes = Double(parts[0]), let seconds = Double(parts[1]) else {
                    return nil
                }
                return minutes * 60 + seconds
            case 3:
                guard let hours = Double(parts[0]),
                      let minutes = Double(parts[1]),
                      let seconds = Double(parts[2]) else { return nil }
                return hours * 3600 + minutes * 60 + seconds
            default:
                return nil
            }
        }
    }
}
