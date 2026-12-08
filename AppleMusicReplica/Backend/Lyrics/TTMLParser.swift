import Foundation

enum TTMLParser {
    static func parse(_ text: String) -> Lyrics? {
        let delegate = Delegate()
        let parser = XMLParser(data: Data(text.utf8))
        parser.delegate = delegate
        guard parser.parse() else { return nil }

        let lines = delegate.lines.compactMap { builder -> LyricLine? in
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

    private struct WordBuilder {
        let start: TimeInterval
        let end: TimeInterval
        var text: String
    }

    private struct LineBuilder {
        var begin: TimeInterval?
        var text = ""
        var words: [WordBuilder] = []
    }

    private final class Delegate: NSObject, XMLParserDelegate {
        var lines: [LineBuilder] = []
        private var line: LineBuilder?
        private var word: WordBuilder?
        private var skipping: [Bool] = []

        func parser(_ parser: XMLParser,
                    didStartElement elementName: String,
                    namespaceURI: String?,
                    qualifiedName qName: String?,
                    attributes attributeDict: [String: String]) {
            switch elementName {
            case "p":
                line = LineBuilder(begin: time(attributeDict["begin"]))
                skipping = []
            case "span" where line != nil:
                let role = attributeDict["ttm:role"]
                skipping.append(role == "x-translation" || role == "x-roman")
                if word == nil, !skipping.contains(true), let begin = time(attributeDict["begin"]) {
                    word = WordBuilder(start: begin,
                                       end: time(attributeDict["end"]) ?? begin,
                                       text: "")
                }
            case "br" where !skipping.contains(true):
                if word != nil {
                    word?.text += "\n"
                } else if let last = line?.words.indices.last {
                    line?.words[last].text += "\n"
                } else {
                    line?.text += "\n"
                }
            default:
                break
            }
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            guard !skipping.contains(true) else { return }
            if word != nil {
                word?.text += string
            } else if line != nil {
                if let last = line?.words.indices.last {
                    line?.words[last].text += string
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
                let skipped = skipping.popLast() ?? false
                guard !skipped, let finished = word else { break }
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

        private static let longestSong: TimeInterval = 24 * 60 * 60

        private func time(_ raw: String?) -> TimeInterval? {
            guard let value = clockSeconds(raw), (0..<Self.longestSong).contains(value) else { return nil }
            return value
        }

        private func clockSeconds(_ raw: String?) -> TimeInterval? {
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
            let values = parts.compactMap { Double($0) }
            guard (1...3).contains(parts.count), values.count == parts.count else { return nil }
            return values.reduce(0) { $0 * 60 + $1 }
        }
    }
}
