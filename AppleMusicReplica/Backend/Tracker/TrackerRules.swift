import TrackerKit
import Foundation

/// How an Tracker tracker row is read: which rows count as recordings,
/// which are too low quality to keep, and how a row's free-form title, date
/// and cover columns become a title, artist, year and artwork URL.
///
/// Pure functions over the kit's `V3Track` / `V3Era`: no UI and no state, so
/// the artist screen (ArtistCatalogView) and the Settings era staging apply
/// exactly the same rules. They lived as statics on ArtistCatalogView before.
enum TrackerRules {
    /// "m:ss" / "h:mm:ss" → seconds; nil when the tracker lists no length.
    static func seconds(_ length: String?) -> TimeInterval? {
        guard let length else { return nil }
        let parts = length.split(separator: ":").compactMap { Double($0) }
        guard !parts.isEmpty else { return nil }
        return parts.reduce(0) { $0 * 60 + $1 }
    }

    /// RECORDING FILTER — the tracker marks its own dead ends in the length
    /// column: "Inaudible", "Not Available", "Lost", "N/A". No link can make
    /// those playable and they are not recordings, so they are dropped where
    /// rows are built (they are never link-resolved either — a link check for
    /// them is a request spent on nothing). Anything under 20 seconds is a
    /// snippet: these are archives of leaked fragments, and a four-second loop
    /// in a list of thousands is noise.
    ///
    /// The `quality` column carries dead markings too ("Not Available",
    /// "N/A") — those rows used to PASS (markings never looked at quality)
    /// and render "Not Available" in the row subtitle, so quality is folded
    /// in as well.
    static func isRecording(_ track: V3Track) -> Bool {
        let markings = [track.trackLength, track.type, track.notes, track.quality]
            .compactMap { $0?.lowercased() }
            .joined(separator: " ")
        let dead = ["inaudible", "not available", "unavailable", "lost", "n/a", "not found"]
        if dead.contains(where: { markings.contains($0) }) { return false }
        guard let seconds = seconds(track.trackLength) else { return true }
        return seconds >= minimumRecordingSeconds
    }

    /// Row subtitle tokens with dead markings stripped, so a row that passes
    /// the recording filter can never literally render "Not Available".
    static func displayTokens(_ track: V3Track) -> [String] {
        [track.quality, track.trackLength].compactMap { $0 }.filter { token in
            let folded = token.lowercased()
            return !["inaudible", "not available", "unavailable", "lost", "n/a", "not found"]
                .contains(where: { folded.contains($0) })
        }
    }

    private static nonisolated(unsafe) let floorBitrateRegex = try? NSRegularExpression(pattern: "(?<!\\d)(64|96|128)(\\s*(kbps|kps|kb)|[^\\d/]|$)", options: [.caseInsensitive])

    /// Shortest run time a row may have and still count as a recording.
    private static let minimumRecordingSeconds: TimeInterval = 20

    /// QUALITY FILTER — drop rows whose free-form `quality` clearly indicates
    /// a low-bitrate file, keeping unknown/blank (the tracker's shorthand is
    /// inconsistent, so only unmistakable markers exclude a row):
    /// - "low" anywhere in the tag ("low", "low quality", "transcode (low)")
    /// - a bare bitrate number below the 192 kbps floor — "64", "96",
    ///   "128", optionally suffixed "kbps"/"kps"/"kb". The number must
    ///   STAND ALONE (not part of a longer digit run like "Z1116" or a
    ///   date, and not one of a dual listing like "128/320", where the
    ///   better decode wins). Unknown/blank keeps the row.
    static func isLowQuality(_ quality: String?) -> Bool {
        guard let quality else { return false }
        let folded = quality
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
            .lowercased()
        if folded.contains("low") { return true }
        // Standalone under-floor bitrate: 64|96|128 not preceded by a digit,
        // and followed by nothing, whitespace+punct, or a kbps-style suffix —
        // but NOT another digit or a "/" (that's a dual listing).
        return floorBitrateRegex?.firstMatch(in: folded, options: [], range: NSRange(folded.startIndex..., in: folded)) != nil
    }

    /// The artwork URL for a tracker row: its era's cover (REQ: song artwork
    /// = era cover). The tracker's `coverArt` can be absolute or relative
    /// ("covers/foo.png" against the tracker host), so resolve relative
    /// strings against the tracker base and nil out anything non-http.
    static func eraArtworkURL(_ era: V3Era) -> URL? {
        guard let cover = era.coverArt, !cover.isEmpty else { return nil }
        if let url = URL(string: cover), url.scheme != nil {
            return url.absoluteString.hasPrefix("http") ? url : nil
        }
        // Same host the tracker module serves sheets from.
        guard let base = TrackerAPI.shared.configuration.trackerBaseURL,
              let resolved = URL(string: cover, relativeTo: base) else { return nil }
        return resolved.absoluteURL.absoluteString.hasPrefix("http") ? resolved : nil
    }

    /// The artist for a tracker row: the "Artist" half of an "Artist -
    /// Title" row (the trackers file other acts' songs under each era —
    /// e.g. Carti's 16*29 lists "Lil Uzi Vert - No Mercy* [V1]"), else
    /// the tracker owner. `credits` is NOT the artist — its first entry is
    /// usually the producer ("(prod. Pi'erre Bourne)") or a feature tag.
    static func trackArtistName(_ track: V3Track, trackerArtist: String) -> String {
        let raw = track.name.title.trimmingCharacters(in: .whitespacesAndNewlines)
        var base: String?
        if let r = raw.range(of: " - ") {
            let prefix = raw[..<r.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
            let rest = raw[r.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
            if !prefix.isEmpty, !rest.isEmpty { base = String(prefix) }
        }
        let artist = base ?? trackerArtist
        // Featured artists stay in the artist tag: a row like
        // "Carti - Brand New (feat. NBA YoungBoy)" credits
        // "Playboi Carti feat. NBA YoungBoy", not just the prefix — the
        // feature would otherwise vanish from artist lines (Now Playing,
        // lock screen, scrobbles) while living only in the title.
        // `(prod. …)` is NOT a feature and never matches.
        // V3Track carries no artist field — stray credit tags live in
        // `notes` (usually "(prod. …)", sometimes "(feat. …)").
        if let feat = Self.featuredArtists(in: raw, credits: track.notes.map { [$0] } ?? []),
           !artist.localizedCaseInsensitiveContains(feat) {
            return "\(artist) feat. \(feat)"
        }
        return artist
    }

    /// Parenthesized feature tag: "(feat. X)", "(ft. X)",
    /// "(featuring X)", "(with X)". Title first, then feat-tagged credit
    /// entries, then a bare "feat. X" credit without parens.
    static func featuredArtists(in title: String, credits: [String] = []) -> String? {
        if let feat = parenFeature(title) { return feat }
        for credit in credits {
            let t = credit.trimmingCharacters(in: .whitespacesAndNewlines)
            if let feat = parenFeature(t) { return feat }
            if let rx = try? NSRegularExpression(
                pattern: #"^(?:feat\.?|ft\.?|featuring|with)\s+(.+)$"#,
                options: .caseInsensitive),
               let m = rx.firstMatch(in: t, options: [],
                                     range: NSRange(t.startIndex..., in: t)),
               m.numberOfRanges > 1,
               let r = Range(m.range(at: 1), in: t) {
                let feat = t[r].trimmingCharacters(in: .whitespacesAndNewlines)
                if !feat.isEmpty { return String(feat) }
            }
        }
        return nil
    }

    static func splitTitleFeature(_ title: String) -> (title: String, featured: String?) {
        let pattern = #"\s*(?:[\(\[]\s*(?:feat\.?|ft\.?|featuring)\s+([^)\]]+)[\)\]]|\s(?:feat\.?|ft\.?|featuring)\s+(.+))\s*$"#
        guard let rx = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let m = rx.firstMatch(in: title, options: [], range: NSRange(title.startIndex..., in: title)),
              let whole = Range(m.range, in: title) else {
            return (title, nil)
        }
        let groupRange = m.range(at: 1).location != NSNotFound ? m.range(at: 1) : m.range(at: 2)
        let featured = Range(groupRange, in: title).map {
            title[$0].trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let rest = String(title[..<whole.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
        guard let featured, !featured.isEmpty, !rest.isEmpty else { return (title, nil) }
        return (rest, featured)
    }

    private static func parenFeature(_ s: String) -> String? {
        guard let rx = try? NSRegularExpression(
            pattern: #"\((?:feat\.?|ft\.?|featuring|with)\s+([^)]+)\)"#,
            options: .caseInsensitive),
              let m = rx.firstMatch(in: s, options: [],
                                    range: NSRange(s.startIndex..., in: s)),
              m.numberOfRanges > 1,
              let r = Range(m.range(at: 1), in: s) else { return nil }
        let feat = s[r].trimmingCharacters(in: .whitespacesAndNewlines)
        return feat.isEmpty ? nil : String(feat)
    }

    /// Download/playback title: the "Artist - " prefix (see
    /// trackArtistName — it lives in the artist tag now) plus [v#] markers
    /// and emoji, via the shared sanitizer. Row UI keeps the raw title;
    /// only items (player, files) use this.
    static func cleanTrackTitle(_ title: String) -> String {
        var t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if let r = t.range(of: " - ") {
            let prefix = t[..<r.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
            let rest = t[r.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
            if !prefix.isEmpty, !rest.isEmpty { t = String(rest) }
        }
        return OfflineDownloadManager.sanitizedDownloadTitle(t)
    }

    /// Tracker dates look like "Jan 3, 2018", "Dec 6, 2017(Carti)Jan 3,
    /// 2018(Uzi)", "Jan 3-4, 2018", "2018", "??? ??, 2018" — the
    /// first parseable full date wins, else a bare year means Jan 1 of
    /// that year, else nil.
    static func trackerDate(_ s: String?) -> Date? {
        guard let s, !s.isEmpty else { return nil }
        let cal = Calendar(identifier: .gregorian)
        if let rx = try? NSRegularExpression(pattern: "(?i)\\b(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\\s+(\\d{1,2}),?\\s+(\\d{4})"),
           let m = rx.firstMatch(in: s, options: [], range: NSRange(s.startIndex..., in: s)),
           m.numberOfRanges == 4,
           let mr = Range(m.range(at: 1), in: s),
           let dr = Range(m.range(at: 2), in: s),
           let yr = Range(m.range(at: 3), in: s) {
            let months = ["jan": 1, "feb": 2, "mar": 3, "apr": 4, "may": 5, "jun": 6,
                           "jul": 7, "aug": 8, "sep": 9, "oct": 10, "nov": 11, "dec": 12]
            if let month = months[String(String(s[mr]).lowercased().prefix(3))],
               let day = Int(s[dr]), let year = Int(s[yr]),
               let date = cal.date(from: DateComponents(year: year, month: month, day: day)) {
                return date
            }
        }
        if let rx = try? NSRegularExpression(pattern: "\\b(19|20)\\d{2}\\b"),
           let m = rx.firstMatch(in: s, options: [], range: NSRange(s.startIndex..., in: s)),
           let r = Range(m.range(at: 0), in: s),
           let year = Int(s[r]) {
            return cal.date(from: DateComponents(year: year, month: 1, day: 1))
        }
        return nil
    }

    /// Release year for a tracker row: leak_date first (when it surfaced
    /// — the date fans actually mean by a leak's "year"), file_date as
    /// fallback. file_date is closer to a tracker-upload date, not the
    /// recording date. Raw leak files carry no year tags, so without this
    /// the scanner falls back to the file's creation date (download day).
    static func trackYear(_ track: V3Track) -> Int? {
        let d = trackerDate(track.leakDate) ?? trackerDate(track.fileDate)
        guard let d else { return nil }
        return Calendar(identifier: .gregorian).component(.year, from: d)
    }
}
