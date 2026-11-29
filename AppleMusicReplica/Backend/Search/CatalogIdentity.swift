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

    static func artistID(named name: String, among rows: [(id: String?, name: String?)]) -> String? {
        let wanted = folded(name).trimmingCharacters(in: .whitespaces)
        return rows.first { row in
            row.id != nil && row.name.map { folded($0).trimmingCharacters(in: .whitespaces) == wanted } == true
        }?.id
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
    static func group<Item>(_ items: [Item], title: (Item) -> String, artists: (Item) -> Set<String>,
                            trackCount: (Item) -> Int?, id: (Item) -> String,
                            editionKey: (String) -> String) -> [[Item]] {
        var groups: [[Item]] = []
        var byTitle: [String: [Int]] = [:]
        for item in items {
            let key = editionKey(title(item))
            let credits = artists(item)
            let match = key.isEmpty || credits.isEmpty ? nil : byTitle[key]?.first { index in
                !artists(groups[index][0]).isDisjoint(with: credits)
            }
            if let match {
                groups[match].append(item)
            } else {
                byTitle[key, default: []].append(groups.count)
                groups.append([item])
            }
        }
        return groups.map { list in
            list.sorted { a, b in
                let left = trackCount(a) ?? .max, right = trackCount(b) ?? .max
                if left != right { return left < right }
                if title(a).count != title(b).count { return title(a).count < title(b).count }
                return id(a) < id(b)
            }
        }
    }

    static func otherAlbums<Item>(_ items: [Item], besides album: Item, title: (Item) -> String,
                                  artists: (Item) -> Set<String>, editionKey: (String) -> String) -> [Item] {
        let key = editionKey(title(album)), credits = artists(album)
        guard !key.isEmpty, !credits.isEmpty else { return items }
        return items.filter { editionKey(title($0)) != key || artists($0).isDisjoint(with: credits) }
    }

    static func distinct<Item>(_ items: [Item], title: (Item) -> String, artist: (Item) -> String,
                               isExplicit: (Item) -> Bool, source: (Item) -> String) -> [Item] {
        var sources: [String: String] = [:]
        return items.filter { item in
            let lead = CatalogMerge.folded(CatalogMerge.leadingArtist(artist(item))).lowercased()
            let full = CatalogMerge.folded(title(item)).lowercased()
            let key = [lead, full, isExplicit(item) ? "e" : ""].joined(separator: "\u{1}")
            let from = source(item)
            if let first = sources[key] { return first == from }
            sources[key] = from
            return true
        }
    }
}
