import Foundation

/// A track together with the era it came from.
public struct TrackHit: Sendable, Hashable, Identifiable {
    public let eraName: String
    public let eraColor: String?
    public let track: V3Track

    public var id: String { track.stableID }

    public init(eraName: String, eraColor: String?, track: V3Track) {
        self.eraName = eraName
        self.eraColor = eraColor
        self.track = track
    }
}

/// Lightweight fuzzy search over the catalog and a loaded tracker.
///
/// The web app uses Fuse.js; this is a dependency-free approximation that scores
/// exact matches highest, then prefix, then substring, then subsequence.
public enum TrackSearch {

    // MARK: - Artists

    /// Filters and ranks artists by `query` (matched against name + credit).
    public static func artists(_ artists: [Artist], matching query: String) -> [Artist] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return artists }

        return artists
            .compactMap { artist -> (Artist, Double)? in
                let nameScore = score(query: trimmed, in: artist.name).map { $0 * 0.8 }
                let creditScore = score(query: trimmed, in: artist.credit ?? "").map { $0 * 0.2 }
                guard let best = [nameScore, creditScore].compactMap({ $0 }).max() else { return nil }
                return (artist, best)
            }
            .sorted { $0.1 > $1.1 }
            .map(\.0)
    }

    // MARK: - Tracks

    /// Ranks every track in a tracker response by `query`
    /// (matched against title, credits and notes — the same weighting as the web app).
    public static func tracks(in response: V3Response, matching query: String) -> [TrackHit] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let hits = allHits(in: response)
        guard !trimmed.isEmpty else { return hits }

        return hits
            .compactMap { hit -> (TrackHit, Double)? in
                let title = score(query: trimmed, in: hit.track.name.title).map { $0 * 0.65 }
                let credits = score(query: trimmed, in: hit.track.name.credits.joined(separator: " ")).map { $0 * 0.25 }
                let notes = score(query: trimmed, in: hit.track.notes ?? "").map { $0 * 0.10 }
                guard let best = [title, credits, notes].compactMap({ $0 }).max() else { return nil }
                return (hit, best)
            }
            .sorted { $0.1 > $1.1 }
            .map(\.0)
    }

    /// Flattens a tracker response into searchable hits (era-based or flat).
    public static func allHits(in response: V3Response) -> [TrackHit] {
        var hits: [TrackHit] = []
        for era in response.eras ?? [] {
            for track in era.tracks {
                hits.append(TrackHit(eraName: era.name, eraColor: era.color, track: track))
            }
        }
        for flat in response.tracks ?? [] {
            hits.append(TrackHit(eraName: flat.era, eraColor: flat.eraColor, track: flat.track))
        }
        return hits
    }

    // MARK: - Scoring

    /// Returns a relevance score in `0...1`, or `nil` when there is no match.
    static func score(query: String, in target: String) -> Double? {
        let q = normalize(query)
        let t = normalize(target)
        guard !q.isEmpty, !t.isEmpty else { return nil }

        if t == q { return 1.0 }
        if t.hasPrefix(q) { return 0.9 }
        if t.contains(q) { return 0.75 }

        // Any token starting with the query.
        if t.split(separator: " ").contains(where: { $0.hasPrefix(q) }) { return 0.7 }

        // Subsequence match, scaled by how tightly it packs.
        guard let span = subsequenceSpan(query: q, in: t) else { return nil }
        let density = Double(q.count) / Double(max(span, q.count))
        return 0.3 + 0.2 * density
    }

    private static func normalize(_ string: String) -> String {
        string
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
    }

    /// Returns the length of the shortest window in `target` containing `query`
    /// as an ordered subsequence, or `nil` when it is not a subsequence.
    private static func subsequenceSpan(query: String, in target: String) -> Int? {
        let queryChars = Array(query)
        let targetChars = Array(target)
        guard !queryChars.isEmpty else { return nil }

        var best: Int?
        var start = 0
        while start < targetChars.count {
            var queryIndex = 0
            var end = start
            while end < targetChars.count, queryIndex < queryChars.count {
                if targetChars[end] == queryChars[queryIndex] { queryIndex += 1 }
                end += 1
            }
            guard queryIndex == queryChars.count else { break }
            let span = end - start
            if best == nil || span < best! { best = span }
            start += 1
        }
        return best
    }
}
