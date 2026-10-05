import Foundation

/// Collapses the same recording arriving from several sources into one row.
///
/// Search used to show Apple, Deezer and YouTube as separate sections, so one
/// song could appear three times with three different sets of metadata. This
/// merges them: one row per recording, the best available source chosen
/// automatically, and the other sources kept as alternates the user can pick.
enum CatalogMerge {
    struct Result: Sendable {
        /// One row per recording. The row is the source with the best
        /// *metadata*, because the audio source is chosen separately — see
        /// `audioOrder`.
        let rows: [MediaItem]
        /// Other sources carrying the same recording, best **audio** first,
        /// keyed by `primary.id`.
        let alternates: [String: [MediaItem]]
    }

    /// Merge, choosing one row per recording.
    ///
    /// The row is picked on **metadata**, not audio: the source that describes
    /// the song best (Apple's canonical title, album, artwork, duration, year)
    /// leads — YouTube search returns a zero duration and often no album.
    /// Audio quality deliberately does *not* decide the row, because it does
    /// not have to: `audioOrder` and `PlaybackResolver` play the best-sounding
    /// source regardless of which row is on screen. Ranking on audio here
    /// would put a 320 kbps Audius row in place of Apple's cleaner one and
    /// lose the album name for a gain that playback already provides.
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

            // One row per source: a single provider can return the same
            // recording twice (Deezer ships both a radio edit and the album
            // cut of "Get Lucky", which normalise to the same key).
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

        // Order is left exactly as the providers delivered it: Apple's rows in
        // Apple's relevance order, then whatever only Deezer, the module or
        // Audius had, each in their own order. Re-sorting here scored the rows
        // with a substring test and then used that to overrule the search
        // engines that produced them, which is how "1 2 3 4 5 6" ended up
        // ranking Kalbells above Apple's own first result. Cross-provider
        // ranking is `SearchService.rank`, which is fed by an ordering
        // authority rather than by our own guess.
        return Result(rows: rows, alternates: alternates)
    }

    /// Playback order for the sources of one recording: **best audio first**,
    /// with metadata only breaking ties between equal tiers.
    ///
    /// This is where "higher quality prioritized" actually lives. The merged
    /// row keeps the best metadata while the audio comes from the best source,
    /// so a row reading "Apple Music" plays a 320 kbps Audius stream when
    /// Audius has the same recording.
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

    // MARK: - Identity

    /// Identity of the *recording*, so two releases of one song collapse while
    /// a remix by a different artist stays its own row.
    static func matchKey(_ item: MediaItem) -> String {
        matchKey(title: item.title, artist: item.artistName)
    }

    /// The same identity, built from raw strings — album rows use this too, so
    /// tracks and albums de-duplicate by one shared rule.
    static func matchKey(title: String, artist: String) -> String {
        "\(normalizedTitle(title))|\(normalizedArtist(leadingArtist(artist)))"
    }

    /// The leading artist only: "Daft Punk, Pharrell Williams & Nile Rodgers"
    /// reduces to "Daft Punk". Featured credits alone would otherwise stop
    /// Apple's row merging with Deezer's.
    static func leadingArtist(_ raw: String) -> String {
        let markers = [" & ", ", ", " feat. ", " feat ", " ft. ", " ft ",
                       " featuring ", " with ", " x "]
        let lowered = raw.lowercased()
        let earliest = markers.compactMap { lowered.range(of: $0)?.lowerBound }.min()
        guard let earliest else { return raw.trimmingCharacters(in: .whitespaces) }
        let offset = lowered.distance(from: lowered.startIndex, to: earliest)
        return String(raw.prefix(offset)).trimmingCharacters(in: .whitespaces)
    }

    /// Words that describe a *release* rather than the song. Dropping them is
    /// what lets "Get Lucky" (Apple) merge with "Get Lucky (Radio Edit - feat.
    /// Pharrell Williams and Nile Rodgers)" (Deezer).
    private static let qualifiers: Set<String> = [
        "the", "a", "an", "and", "of",
        "feat", "ft", "featuring", "with",
        "remaster", "remastered", "remastering", "version", "edit", "mix",
        "mono", "stereo", "explicit", "deluxe", "bonus",
        "official", "video", "audio", "lyric", "lyrics", "hd", "hq", "mv",
    ]

    /// Title with release qualifiers stripped, leaving the song's name words.
    static func normalizedTitle(_ raw: String) -> String {
        var text = raw.lowercased()
        // "(Remastered 2011)", "[Deluxe]", "(feat. X)" …
        text = droppingReleaseParentheticals(in: text)
        // "… - Radio Edit" — the spaced dash is a qualifier; a bare hyphen is
        // usually part of the name ("Post-Organic"), so only the padded form
        // is cut.
        if let dash = text.range(of: " - ") {
            text = String(text[text.startIndex..<dash.lowerBound])
        }
        return words(text).joined(separator: " ")
    }

    /// Parentheticals come in two kinds, and only one of them may be discarded.
    ///
    /// "(Remastered 2009)", "(Deluxe Edition)", "(feat. Pharrell Williams)"
    /// describe the *release* of one recording, so dropping them is what lets
    /// "Get Lucky" merge with "Get Lucky (Radio Edit - feat. …)".
    ///
    /// "(Remix)", "(Live)", "(Acoustic)" name a *different recording*, and
    /// discarding those was a real bug: Apple's "Blinding Lights (Remix)" then
    /// normalised onto the identical key as the original, won the row on
    /// metadata priority because Apple's metadata outranks Deezer's, and
    /// silently replaced the song with its remix. Apple lists those two as
    /// separate songs — the Music app shows both — so we do too.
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

    /// Markers that make a parenthetical part of the title rather than part of
    /// the packaging. Word-matched, so "Remix" counts and a bare "mix" does
    /// not — "(Original Mix)" is the record, "(Major Lazer Remix)" is not.
    private static let variationMarkers: Set<String> = [
        "remix", "remixes", "rmx", "bootleg", "mashup", "rework",
        "live", "acoustic", "unplugged", "instrumental", "karaoke",
        "cover", "demo", "session", "sessions", "slowed", "sped",
    ]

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
