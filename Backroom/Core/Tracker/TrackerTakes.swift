import Foundation

enum TrackerTakes {
    private static let minDistinctiveTokenLength = 5
    private static let parentheticalRun = try? NSRegularExpression(pattern: "\\([^)]*\\)", options: [])
    private static let singleTokenBracket = try? NSRegularExpression(pattern: "\\[[^\\s\\]]+\\]", options: [])
    private static let versionNumberRegex = try? NSRegularExpression(pattern: "(?i)\\bv\\s*(\\d+)(?:\\s*[-–]\\s*[vV]?\\s*(\\d+))?", options: [])

    static func versionBaseKey(_ title: String) -> String {
        DownloadNames.sanitizedDownloadTitle(title).lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func versionNumber(_ title: String) -> Int {
        let rx = versionNumberRegex
        if let m = rx?.firstMatch(in: title, options: [], range: NSRange(title.startIndex..., in: title)),
           m.numberOfRanges > 1,
           let r = Range(m.range(at: 1), in: title) {
            var best = Int(title[r]) ?? 0
            if m.numberOfRanges > 2, let r2 = Range(m.range(at: 2), in: title) {
                best = max(best, Int(title[r2]) ?? 0)
            }
            return best
        }
        return 0
    }

    static func filterLatestVersions(_ items: [MediaItem], latestOnly: Bool) -> [MediaItem] {
        guard latestOnly else { return items }
        return latestTrackerVersions(items)
    }

    static func latestTrackerVersions(_ items: [MediaItem]) -> [MediaItem] {
        let takes = items.filter(\.isTrackerStream)
        guard !takes.isEmpty else { return items }
        let winners = Set(winningTakes(takes).map { $0.id })
        return items.filter { !$0.isTrackerStream || winners.contains($0.id) }
    }

    static func winningTakes(_ items: [MediaItem]) -> [MediaItem] {
        let kept = items.filter { !isTrashTake($0.title) }
        guard !kept.isEmpty else { return [] }
        var order: [String] = []
        var members: [String: [Int]] = [:]
        for (idx, it) in kept.enumerated() {
            let key = versionBaseKey(it.title)
            if members[key] == nil { order.append(key) }
            members[key, default: []].append(idx)
        }
        var groupKeys: [[String]] = []
        var groupTokens: [Set<String>] = []
        var groupPrefix: [String] = []
        for key in order {
            let idxs = members[key] ?? []
            var toks = Set<String>()
            for i in idxs { toks.formUnion(titleTokens(kept[i].title)) }
            var prefix = ""
            for i in idxs {
                let p = titleArtistPrefix(kept[i].title)
                if !p.isEmpty { prefix = p; break }
            }
            var placed = false
            if !toks.isEmpty {
                for g in groupKeys.indices {
                    guard prefix.isEmpty || groupPrefix[g].isEmpty || groupPrefix[g] == prefix else { continue }
                    if toks == groupTokens[g] || toks.isSubset(of: groupTokens[g]) || groupTokens[g].isSubset(of: toks) {
                        let small = toks.count <= groupTokens[g].count ? toks : groupTokens[g]
                        if small.count > 1 || (small.count == 1 && (small.first?.count ?? 0) >= minDistinctiveTokenLength) {
                            groupKeys[g].append(key)
                            groupTokens[g].formUnion(toks)
                            if groupPrefix[g].isEmpty { groupPrefix[g] = prefix }
                            placed = true
                            break
                        }
                    }
                }
            }
            if !placed {
                groupKeys.append([key])
                groupTokens.append(toks)
                groupPrefix.append(prefix)
            }
        }
        var out: [(idx: Int, item: MediaItem)] = []
        for keys in groupKeys {
            var takes: [(item: MediaItem, ver: Int, marked: Bool, idx: Int)] = []
            for key in keys {
                for i in members[key] ?? [] {
                    let it = kept[i]
                    takes.append((it, versionNumber(it.title), hasPreferredMarker(it.title), i))
                }
            }
            takes.sort {
                if $0.marked != $1.marked { return $0.marked }
                if $0.ver != $1.ver { return $0.ver > $1.ver }
                return $0.idx < $1.idx
            }
            if let win = takes.first(where: { !isSnippetTake($0.item) }) ?? takes.first {
                out.append((win.idx, win.item))
            }
        }
        return out.sorted { $0.idx < $1.idx }.map { $0.item }
    }

    static func isSnippetTake(_ item: MediaItem) -> Bool {
        guard let d = item.duration else { return false }
        return d < 60
    }

    static func hasPreferredMarker(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x2B50 || $0.value == 0x2605 || $0.value == 0x1F3C6
                || $0.value == 0x2728 || $0.value == 0x1F3C5 || $0.value == 0x1F947
        }
    }

    static func isTrashTake(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x1F5D1 || $0.value == 0x1F916
        }
    }

    private static let matcherStopWords: Set<String> = [
        "the", "a", "an", "of", "in", "on", "and",
        "feat", "ft", "x", "og", "v", "vs"
    ]

    static func titleTokens(_ title: String) -> Set<String> {
        var key = versionBaseKey(title)
        if let rx = parentheticalRun {
            key = rx.stringByReplacingMatches(in: key, options: [], range: NSRange(key.startIndex..., in: key), withTemplate: " ")
        }
        if let rx = singleTokenBracket {
            key = rx.stringByReplacingMatches(in: key, options: [], range: NSRange(key.startIndex..., in: key), withTemplate: " ")
        }
        var out = Set<String>()
        for rawWord in key.split(separator: " ") {
            let letters = rawWord.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }
            var word = String(String.UnicodeScalarView(letters))
            guard !word.isEmpty, !matcherStopWords.contains(word) else { continue }
            if word.count > 3, word.hasSuffix("s"), !word.hasSuffix("ss") {
                word.removeLast()
            }
            out.insert(word)
        }
        return out
    }

    static func titleArtistPrefix(_ title: String) -> String {
        let key = versionBaseKey(title)
        guard let range = key.range(of: " - ") else { return "" }
        return String(key[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
    }
}
