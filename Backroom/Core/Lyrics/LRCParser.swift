import Foundation

enum LRCParser {
    static func parse(_ text: String) -> Lyrics {
        var lines: [LyricLine] = []
        let timeTag = #/\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]/#
        for raw in text.split(separator: "\n", omittingEmptySubsequences: false) {
            var remaining = Substring(raw).drop(while: \.isWhitespace)
            var times: [TimeInterval] = []
            while let match = remaining.prefixMatch(of: timeTag) {
                let minutes = Double(match.1) ?? 0
                let seconds = Double(match.2) ?? 0
                let fraction = Double(match.3 ?? "") ?? 0
                let fractionSeconds = fraction / pow(10, Double(match.3?.count ?? 0))
                times.append(minutes * 60 + seconds + fractionSeconds)
                remaining = remaining[match.range.upperBound...].drop(while: \.isWhitespace)
            }
            let content = remaining.replacing(timeTag, with: "").trimmingCharacters(in: .whitespaces)
            guard !content.isEmpty, !content.hasPrefix("[") else { continue }
            if times.isEmpty {
                lines.append(LyricLine(time: nil, text: content))
            } else {
                for time in times {
                    lines.append(LyricLine(time: time, text: content))
                }
            }
        }
        return Lyrics(lines: lines)
    }
}
