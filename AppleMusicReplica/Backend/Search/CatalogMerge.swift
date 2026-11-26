import Foundation

enum CatalogMerge {
    struct Merged: Sendable {
        let rows: [MediaItem]
        let alternates: [String: [MediaItem]]
    }

    static func merge(_ items: [MediaItem]) -> Merged {
        var slots: [String: Int] = [:]
        var groups: [[MediaItem]] = []
        for item in items {
            let key = matchKey(item)
            if let slot = slots[key] {
                groups[slot].append(item)
            } else {
                slots[key] = groups.count
                groups.append([item])
            }
        }
        var rows: [MediaItem] = []
        var alternates: [String: [MediaItem]] = [:]
        for group in groups {
            var seenSources = Set<String>()
            let unique = bestDescribedFirst(group).filter { seenSources.insert($0.sourceLabel).inserted }
            let primary = unique[0]
            rows.append(primary)
            if unique.count > 1 { alternates[primary.id] = audioOrder(Array(unique.dropFirst())) }
        }
        return Merged(rows: rows, alternates: alternates)
    }

    private static func bestDescribedFirst(_ items: [MediaItem]) -> [MediaItem] {
        items.enumerated()
            .sorted { ($0.element.metadataPriority, $0.offset) < ($1.element.metadataPriority, $1.offset) }
            .map(\.element)
    }

    static func audioOrder(_ items: [MediaItem]) -> [MediaItem] {
        bestDescribedFirst(items).enumerated().sorted { lhs, rhs in
            let left = lhs.element.audioQuality, right = rhs.element.audioQuality
            return left != right ? left > right : lhs.offset < rhs.offset
        }.map(\.element)
    }

    static func matchKey(_ item: MediaItem) -> String {
        matchKey(title: item.title, artist: item.artistName)
    }

    static func matchKey(title: String, artist: String) -> String {
        "\(normalizedTitle(title))|\(words(leadingArtist(artist)).joined(separator: " "))"
    }

    static func leadingArtist(_ raw: String) -> String {
        let markers = [" & ", ", ", " feat. ", " feat ", " ft. ", " ft ",
                       " featuring ", " with ", " x "]
        let earliest = markers.compactMap { raw.range(of: $0, options: .caseInsensitive)?.lowerBound }.min()
        return raw[..<(earliest ?? raw.endIndex)].trimmingCharacters(in: .whitespaces)
    }

    private static let qualifiers = releaseMarkers.union([
        "the", "a", "an", "and", "of", "with",
        "official", "video", "audio", "lyric", "lyrics", "hd", "hq", "mv",
    ])

    static func normalizedTitle(_ raw: String) -> String {
        var text = raw.lowercased()
        text = droppingReleaseParentheticals(in: text)
        while let dash = text.range(of: " - ", options: .backwards),
              namesOnlyARelease(text[dash.upperBound...]) {
            text = String(text[..<dash.lowerBound])
        }
        return words(text).joined(separator: " ")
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

    private static let variationMarkers: Set<String> = [
        "remix", "remixes", "rmx", "bootleg", "mashup", "rework",
        "live", "acoustic", "unplugged", "instrumental", "karaoke",
        "cover", "demo", "session", "sessions", "slowed", "sped", "mixed",
        "part", "parts", "pt",
    ]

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
        tokens(text).filter { !qualifiers.contains($0) }
    }
}
