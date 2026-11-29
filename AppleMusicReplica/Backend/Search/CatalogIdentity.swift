import Foundation

enum CatalogMerge {
    static func matchKey(title: String, artist: String) -> String {
        "\(normalizedTitle(title))|\(key(folded(leadingArtist(artist)), fallback: artist))"
    }

    static func folded(_ raw: String) -> String {
        raw.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "['\u{2019}]", with: "", options: .regularExpression)
    }

    static func leadingArtist(_ raw: String) -> String {
        let markers = [" & ", ", ", " feat. ", " feat ", " ft. ", " ft ",
                       " featuring ", " with ", " x "]
        let earliest = markers.compactMap { raw.range(of: $0, options: .caseInsensitive)?.lowerBound }.min()
        return raw[..<(earliest ?? raw.endIndex)].trimmingCharacters(in: .whitespaces)
    }

    static func guestCreditBase(of credit: String, among credits: [String]) -> String? {
        let lead = folded(leadingArtist(credit))
        guard lead != folded(credit) else { return nil }
        return credits.first { folded($0) == lead }
    }

    private static let fillerWords: Set<String> = ["the", "a", "an", "and", "of"]

    static func normalizedTitle(_ raw: String) -> String {
        var text = folded(raw)
        text = droppingReleaseParentheticals(in: text)
            .replacingOccurrences(of: #"\s+official( music)? (video|audio)\s*$"#, with: "", options: .regularExpression)
        while let dash = text.range(of: " - ", options: .backwards),
              namesOnlyARelease(text[dash.upperBound...]) {
            text = String(text[..<dash.lowerBound])
        }
        return key(text, fallback: raw)
    }

    private static func key(_ cut: String, fallback raw: String) -> String {
        let kept = words(cut)
        if !kept.isEmpty { return kept.joined(separator: " ") }
        let rest = cut.trimmingCharacters(in: .whitespacesAndNewlines)
        return rest.isEmpty ? folded(raw).trimmingCharacters(in: .whitespacesAndNewlines) : rest
    }

    private static func droppingReleaseParentheticals(in text: String) -> String {
        var output = ""
        var index = text.startIndex
        while index < text.endIndex {
            let character = text[index]
            guard character == "(" || character == "[" else {
                output.append(character)
                index = text.index(after: index)
                continue
            }
            let closing: Character = character == "(" ? ")" : "]"
            guard let end = text[index...].firstIndex(of: closing) else {
                output.append(contentsOf: text[index...])
                break
            }
            let inner = text[text.index(after: index)..<end]
            output += namesAnotherRecording(inner) ? " \(inner) " : " "
            index = text.index(after: end)
        }
        return output
    }

    static let otherVersionWords: Set<String> = [
        "remix", "remixes", "rmx", "bootleg", "mashup", "rework",
        "live", "acoustic", "unplugged", "instrumental", "karaoke", "acapella", "cappella",
        "cover", "demo", "session", "sessions", "slowed", "sped", "reverb", "nightcore", "8d", "mixed",
    ]

    private static let variationMarkers = otherVersionWords.union(["part", "parts", "pt"])

    private static let releaseMarkers: Set<String> = [
        "remaster", "remastered", "remastering", "version", "edit", "mix",
        "mono", "stereo", "explicit", "deluxe", "bonus",
        "feat", "ft", "featuring",
    ]

    private static func namesOnlyARelease(_ suffix: Substring) -> Bool {
        let parts = tokens(suffix)
        return parts.contains { releaseMarkers.contains($0) }
            && !parts.contains { variationMarkers.contains($0) }
    }

    private static func namesAnotherRecording(_ inner: Substring) -> Bool {
        tokens(inner).contains { variationMarkers.contains($0) }
    }

    private static func tokens(_ text: some StringProtocol) -> [String] {
        text.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
    }

    private static func words(_ text: String) -> [String] {
        tokens(text).filter { !fillerWords.contains($0) }
    }
}

enum AlbumArtistTarget: Equatable {
    case online(id: String, name: String)
    case library(String)
    case none

    static func resolve(tapped: String, credits: [String], artistID: String?,
                        inLibrary: (String) -> Bool) -> AlbumArtistTarget {
        let isLead = credits.count <= 1
            || credits.first.map { CatalogMerge.folded($0) == CatalogMerge.folded(tapped) } == true
        if isLead, let artistID, !artistID.isEmpty { return .online(id: artistID, name: tapped) }
        return inLibrary(tapped) ? .library(tapped) : .none
    }
}

enum SongVideoPairs {
    static func partners(titles: [String], isVideo: [Bool]) -> [Int: Int] {
        let keys = titles.map(CatalogMerge.normalizedTitle)
        var freeVideos: [String: [Int]] = [:]
        for index in titles.indices where isVideo[index] { freeVideos[keys[index], default: []].append(index) }
        var pairs: [Int: Int] = [:]
        for index in titles.indices where !isVideo[index] {
            guard var videos = freeVideos[keys[index]], !videos.isEmpty else { continue }
            pairs[index] = videos.removeFirst()
            freeVideos[keys[index]] = videos
        }
        return pairs
    }

    static func queue(titles: [String], isVideo: [Bool], videoPicked: (Int) -> Bool,
                      tapped: Int?) -> (kept: [Int], tapped: Int?) {
        let pairs = partners(titles: titles, isVideo: isVideo)
        let pairedVideos = Set(pairs.values)
        var kept: [Int] = []
        var start: Int?
        for index in titles.indices where !pairedVideos.contains(index) {
            let chosen = pairs[index].flatMap { videoPicked(index) ? $0 : nil } ?? index
            if index == tapped { start = kept.count }
            kept.append(chosen)
        }
        return (kept, start)
    }
}

enum AlbumEditions {
    struct Group<Item> {
        let kept: Item
        let versions: [Item]
    }

    static func group<Item>(_ items: [Item], title: (Item) -> String, artist: (Item) -> String,
                            trackCount: (Item) -> Int?, isExplicit: (Item) -> Bool, editionKey: (String) -> String) -> [Group<Item>] {
        var order: [String] = []
        var members: [String: [Item]] = [:]
        var seenEditions = Set<String>()
        for item in items {
            let lead = CatalogMerge.folded(CatalogMerge.leadingArtist(artist(item))).lowercased()
            let full = CatalogMerge.folded(title(item)).lowercased()
            guard seenEditions.insert(lead + "\u{1}" + full + (isExplicit(item) ? "\u{1}e" : "")).inserted else { continue }
            let family = editionKey(title(item))
            let key = lead + "\u{1}" + (family.isEmpty ? full : family)
            if members[key] == nil { order.append(key) }
            members[key, default: []].append(item)
        }
        return order.compactMap { key in
            guard let list = members[key] else { return nil }
            let regular = list.indices.min { lhs, rhs in
                let left = title(list[lhs]).count, right = title(list[rhs]).count
                if left != right { return left < right }
                return (trackCount(list[lhs]) ?? .max) < (trackCount(list[rhs]) ?? .max)
            } ?? 0
            var versions = [list[regular]]
            versions += list.indices.filter { $0 != regular }.map { list[$0] }
            return Group(kept: list[regular], versions: versions)
        }
    }
}
