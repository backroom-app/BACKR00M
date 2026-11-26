import Foundation

enum CatalogMerge {
    struct Result: Sendable {
        let rows: [MediaItem]
        let alternates: [String: [MediaItem]]
    }

    static func merge(_ items: [MediaItem], query: String) -> Result {
        var groups: [String: [(index: Int, item: MediaItem)]] = [:]
        var keyOrder: [String] = []

        for (index, item) in items.enumerated() {
            let key = matchKey(item)
            if groups[key] == nil { keyOrder.append(key) }
            groups[key, default: []].append((index, item))
        }

        var rows: [MediaItem] = []
        var alternates: [String: [MediaItem]] = [:]

        for key in keyOrder {
            guard let group = groups[key] else { continue }

            let ordered = group.sorted { lhs, rhs in
                let leftMeta = lhs.item.metadataPriority
                let rightMeta = rhs.item.metadataPriority
                if leftMeta != rightMeta { return leftMeta < rightMeta }
                return lhs.index < rhs.index
            }

            var seenSources = Set<String>()
            var unique: [MediaItem] = []
            for entry in ordered where seenSources.insert(entry.item.sourceLabel).inserted {
                unique.append(entry.item)
            }

            guard let primary = unique.first else { continue }
            rows.append(primary)

            let others = audioOrder(unique.filter { $0.id != primary.id })
            if !others.isEmpty { alternates[primary.id] = others }
        }

        return Result(rows: rows, alternates: alternates)
    }

    static func audioOrder(_ items: [MediaItem]) -> [MediaItem] {
        items.enumerated().sorted { lhs, rhs in
            let leftQuality = lhs.element.audioQuality.rawValue
            let rightQuality = rhs.element.audioQuality.rawValue
            if leftQuality != rightQuality { return leftQuality > rightQuality }
            let leftMeta = lhs.element.metadataPriority
            let rightMeta = rhs.element.metadataPriority
            if leftMeta != rightMeta { return leftMeta < rightMeta }
            return lhs.offset < rhs.offset
        }.map(\.element)
    }

    static func matchKey(_ item: MediaItem) -> String {
        matchKey(title: item.title, artist: item.artistName)
    }

    static func matchKey(title: String, artist: String) -> String {
        "\(normalizedTitle(title))|\(normalizedArtist(leadingArtist(artist)))"
    }

    static func leadingArtist(_ raw: String) -> String {
        let markers = [" & ", ", ", " feat. ", " feat ", " ft. ", " ft ",
                       " featuring ", " with ", " x "]
        let lowered = raw.lowercased()
        let earliest = markers.compactMap { lowered.range(of: $0)?.lowerBound }.min()
        guard let earliest else { return raw.trimmingCharacters(in: .whitespaces) }
        let offset = lowered.distance(from: lowered.startIndex, to: earliest)
        return String(raw.prefix(offset)).trimmingCharacters(in: .whitespaces)
    }

    private static let qualifiers: Set<String> = [
        "the", "a", "an", "and", "of",
        "feat", "ft", "featuring", "with",
        "remaster", "remastered", "remastering", "version", "edit", "mix",
        "mono", "stereo", "explicit", "deluxe", "bonus",
        "official", "video", "audio", "lyric", "lyrics", "hd", "hq", "mv",
    ]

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
        let parts = suffix.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .map { $0.lowercased() }
        return parts.contains { releaseMarkers.contains($0) }
            && !parts.contains { variationMarkers.contains($0) }
    }

    private static func namesAnotherRecording(_ inner: Substring) -> Bool {
        inner.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .contains { variationMarkers.contains($0.lowercased()) }
    }

    private static func normalizedArtist(_ raw: String) -> String {
        words(raw.lowercased()).joined(separator: " ")
    }

    private static func words(_ text: String) -> [String] {
        text.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .map(String.init)
            .filter { !qualifiers.contains($0) }
    }
}
