import Foundation

enum TTMLParser {
    static func parse(_ text: String) -> Lyrics? {
        guard let data = text.data(using: .utf8) else { return nil }
        let delegate = Delegate()
        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.shouldProcessNamespaces = false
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

        func parser(_ parser: XMLParser,
                    didStartElement elementName: String,
                    namespaceURI: String?,
                    qualifiedName qName: String?,
                    attributes attributeDict: [String: String]) {
            switch elementName {
            case "p":
                line = LineBuilder(begin: time(attributeDict["begin"]))
            case "span" where line != nil && word == nil:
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
