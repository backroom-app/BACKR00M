import Combine
import Foundation
import os

/// Apple's own search ordering, scraped from the server-rendered search page.
///
/// This exists because the two Apple search surfaces disagree, and the one we
/// were using is the worse one:
///
/// * `itunes.apple.com/search` (the public API, our `.itunes` provider) returns
///   results ordered by a relevance model that happily puts covers above the
///   original — searching `blinding lights` yields the *Remix*, then Teddy
///   Swims, All Time Low, KIDZ BOP, Tebey. No original anywhere in the top five.
/// * `music.apple.com/us/search` is what the Music app itself shows, and it is
///   server-rendered: `serialized-server-data` holds the real ranked list, with
///   `Blinding Lights — The Weeknd` first, exactly as the app displays it.
///
/// So this is not a source of rows — it orders them. It is the same kind of
/// scrape the animated artwork service already does against Apple, and it costs
/// about 60 KB compressed and half a second per query, cached per search.
///
/// Failure is always silent and always safe: if Apple's markup moves, the
/// ranking is empty and search keeps its own order. Apple can reorder results,
/// never remove them.
///
/// Ordering source precedence: a configured Spotify key wins (it is the one the
/// user explicitly set up), otherwise this is the authority.
@MainActor
final class AppleSearchRanking {
    static let shared = AppleSearchRanking()

    /// An ordered ranking, in the two forms rows can be matched by:
    /// `appleIDs` for rows we indexed from Apple (exact, no guessing), and
    /// `keys` for rows from Deezer/YouTube/Audius (`CatalogMerge`'s identity).
    struct Order: Sendable {
        var appleIDs: [String] = []
        var keys: [String] = []

        var isEmpty: Bool { appleIDs.isEmpty && keys.isEmpty }

        /// Position used for sorting — the **best** position either form of
        /// evidence supports.
        ///
        /// Both are needed because one recording is many store ids: Apple lists
        /// the Weeknd's "Blinding Lights" at the top of the web results as
        /// `1488408568`, while the copy our provider indexed is `1499378607`,
        /// which the same page happens to list fifteenth as another pressing.
        /// Matching on the id alone would file the song under the pressing it
        /// recognised instead of the rank the recording earned; matching on the
        /// key alone would throw away an exact id. So the recording takes the
        /// better of the two.
        func position(appleID: String?, key: String) -> Int? {
            let byID = appleID.flatMap { appleIDs.firstIndex(of: $0) }
            let byKey = keys.firstIndex(of: key)
            switch (byID, byKey) {
            case let (id?, key?): return min(id, key)
            case let (id?, nil): return id
            case let (nil, key?): return key
            case (nil, nil): return nil
            }
        }
    }

    /// Everything one scrape yields: the ordering, and the mixed-kind list the
    /// one-list search UI draws.
    struct Snapshot: Sendable {
        let order: Order
        let items: [CatalogItem]
    }

    private var cache: [String: Snapshot] = [:]
    private var cacheOrder: [String] = []
    private let cacheLimit = 30

    private init() {}

    /// Ordered match keys for a query, or empty when unavailable.
    func order(for query: String) async -> Order {
        await snapshot(for: query).order
    }

    /// The ranked list, every kind, in Apple's order. Empty when unavailable.
    func list(for query: String) async -> [CatalogItem] {
        await snapshot(for: query).items
    }

    /// One page fetch per query, however many callers ask for it — the order
    /// and the list are the same response read two ways, and re-scraping for
    /// the second read would double both the latency and Apple's traffic.
    private func snapshot(for query: String) async -> Snapshot {
        let key = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if let hit = cache[key] { return hit }
        let empty = Snapshot(order: Order(), items: [])
        guard let scraped = await scrape(query), !scraped.order.isEmpty else { return empty }

        cache[key] = scraped
        cacheOrder.append(key)
        if cacheOrder.count > cacheLimit { cache[cacheOrder.removeFirst()] = nil }
        return scraped
    }

    /// One ranked result as Apple shows it — every kind, not just songs.
    ///
    /// `Order` deliberately keeps only song ids and keys, because that is all
    /// ranking and row-resolution need today. This carries the whole mixed
    /// list, which is what the one-list search UI is built from: Apple's
    /// `top-search-section` interleaves songs, albums, playlists, artists and
    /// music videos in a single order, and that order *is* the design.
    ///
    /// Nothing reads this yet — it is additive so the list refactor can be
    /// done without touching working ranking code.
    /// `Equatable` (and `Hashable`) so the rig can compare a posed row set with
    /// the live one by identity without rebuilding the arrays.
    struct CatalogItem: Sendable, Equatable, Hashable {
        /// Apple's own kind string: `song`, `album`, `playlist`, `artist`,
        /// `musicVideo`, `radioStation`, `curator`, `category` …
        let kind: String
        let id: String
        let title: String
        /// Apple's subtitle verbatim, e.g. `"Music Video · Katy Perry"`.
        let subtitle: String
        let artworkURL: URL?
        /// Apple's own page for it, so a row we cannot act on can still offer
        /// "Open in Apple Music" rather than being a dead end.
        let url: URL?
        /// Recording identity, for matching against our own merged rows.
        let key: String
        /// Apple's own verdict on the E badge: the SSR item carries
        /// `showExplicitBadge`, side by side with the title and subtitle, so the
        /// badge follows the payload rather than anything we infer. (There is no
        /// `contentRating` in this payload at all; `showExplicitBadge` is what
        /// Apple's own page uses to decide the badge it draws.)
        let isExplicit: Bool
    }

    /// Kinds worth putting in the list. Apple's browse containers — radio
    /// stations, shows and episodes, curators, categories — are dropped: they
    /// are not media, they lead only to more lists of playlists, and a faithful
    /// list that opened with four dead rows would be worse than the app it is
    /// copying. Everything else is either playable or navigable.
    nonisolated static let listKinds: Set<String> = ["song", "album", "playlist", "artist", "musicVideo"]

    /// Kinds we only ever show if the top section itself ranked them, and the
    /// section to borrow from when it didn't. Apple's per-kind sections each
    /// hold ~21 items, and pouring all of those into one flat list buries the
    /// results — 21 artists for the query "music". Songs and albums are not
    /// filled from here at all: our own providers and the album search already
    /// supply every one of them, deduplicated, and playable.
    private nonisolated static let fillFrom: [(kind: String, section: String)] = [
        ("artist", "bubble-section"),
        ("playlist", "square-section - playlist"),
        ("musicVideo", "vertical-video-section"),
    ]

    /// Turn one raw ranked item into a row, or drop it — a kind we do not list,
    /// a duplicate store id, or a second pressing of a recording we already
    /// hold.
    private nonisolated static func append(_ raw: [String: Any],
                                           to items: inout [CatalogItem],
                                           seen: inout Set<String>) {
        guard let descriptor = raw["contentDescriptor"] as? [String: Any],
              let kind = descriptor["kind"] as? String,
              listKinds.contains(kind),
              let identifiers = descriptor["identifiers"] as? [String: Any],
              let id = identifiers["storeAdamID"] as? String,
              let title = raw["title"] as? String, !title.isEmpty else { return }

        let subtitle = (raw["subtitle"] as? String ?? "")
            .replacingOccurrences(of: "\u{202F}", with: " ")
        let key = CatalogMerge.matchKey(title: title,
                                        artist: artist(from: raw["subtitle"] as? String))
        guard seen.insert(id).inserted,
              seen.insert("\(kind):\(key)").inserted else { return }

        items.append(CatalogItem(
            kind: kind,
            id: id,
            title: title,
            subtitle: subtitle,
            artworkURL: artwork(from: raw["artwork"]),
            url: (descriptor["url"] as? String).flatMap(URL.init(string:)),
            key: key,
            isExplicit: raw["showExplicitBadge"] as? Bool ?? false
        ))
    }

    /// The full ranked list, all kinds, in Apple's order.
    nonisolated static func catalogItems(in html: String) -> [CatalogItem] {
        guard let json = payload(in: html),
              let root = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let pages = root["data"] as? [[String: Any]] else { return [] }

        var items: [CatalogItem] = []
        var seen = Set<String>()
        for page in pages {
            guard let data = page["data"] as? [String: Any],
                  let sections = data["sections"] as? [[String: Any]] else { continue }

            // The app's primary ordering, and the only one that interleaves
            // kinds. This is the list.
            for section in sections where (section["id"] as? String)?.hasPrefix("top-search-section") == true {
                for item in (section["items"] as? [[String: Any]]) ?? [] {
                    append(item, to: &items, seen: &seen)
                }
            }

            // Only for kinds the spine never mentioned, so a query that ranks
            // no video still gets a video row rather than none at all.
            for (kind, prefix) in fillFrom where !items.contains(where: { $0.kind == kind }) {
                var taken = 0
                for section in sections where (section["id"] as? String)?.hasPrefix(prefix) == true {
                    for item in (section["items"] as? [[String: Any]]) ?? [] where taken < 6 {
                        let before = items.count
                        append(item, to: &items, seen: &seen)
                        if items.count > before { taken += 1 }
                    }
                }
            }
        }
        return items
    }

    /// Apple's artwork arrives as a template — `…/{w}x{h}bb.{f}` — so the size
    /// is ours to choose. The source's own aspect is preserved (a music video's
    /// art is 1776×918, and a square request would squash it) at roughly 600 px
    /// across, which covers a 56 pt row and a full-screen header.
    nonisolated static func artwork(from raw: Any?) -> URL? {
        guard let dictionary = (raw as? [String: Any])?["dictionary"] as? [String: Any],
              let template = dictionary["url"] as? String else { return nil }
        let width = (dictionary["width"] as? NSNumber)?.doubleValue ?? 0
        let height = (dictionary["height"] as? NSNumber)?.doubleValue ?? 0
        let target = 600.0
        let w = Int(target)
        let h = width > 0 ? Int((target * height / width).rounded()) : Int(target)
        let sized = template
            .replacingOccurrences(of: "{w}", with: String(w))
            .replacingOccurrences(of: "{h}", with: String(h))
            // `{c}` is Apple's crop slot; `bb` is the plain fit used elsewhere.
            .replacingOccurrences(of: "{c}", with: "bb")
            .replacingOccurrences(of: "{f}", with: "jpg")
        return URL(string: sized)
    }

    // MARK: - Scrape

    private func scrape(_ query: String) async -> Snapshot? {
        var components = URLComponents(string: "https://music.apple.com/us/search")
        components?.queryItems = [URLQueryItem(name: "term", value: query)]
        guard let url = components?.url else { return nil }

        var request = URLRequest(url: url)
        // Apple serves a different shell to obvious non-browsers.
        request.setValue(
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 "
            + "(KHTML, like Gecko) Version/17.0 Safari/605.1.15",
            forHTTPHeaderField: "User-Agent"
        )
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")
        request.timeoutInterval = 10

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode),
                  let html = String(data: data, encoding: .utf8) else { return nil }
            return Self.snapshot(in: html)
        } catch {
            os_log(.info, "[AppleSearch] unreachable: %{public}@", error.localizedDescription)
            return nil
        }
    }

    /// Read both the ordering and the list out of one payload.
    nonisolated static func snapshot(in html: String) -> Snapshot {
        Snapshot(order: parse(html) ?? Order(), items: catalogItems(in: html))
    }

    /// Pull the SSR payload out of the page and read the ranked song list.
    ///
    /// Deliberately tolerant: every step can fail independently and the result
    /// is simply "no order" rather than an error, because a search tab that
    /// still works beats a search tab that is precisely ranked.
    ///
    /// `nonisolated` because it is pure string work — no actor state, nothing
    /// to race — so it can be called from anywhere without a hop.
    nonisolated static func parse(_ html: String) -> Order? {
        guard let json = payload(in: html),
              let root = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let pages = root["data"] as? [[String: Any]] else { return nil }

        var appleIDs: [String] = []
        var keys: [String] = []
        var seenIDs = Set<String>()
        var seenKeys = Set<String>()

        func add(_ item: [String: Any]) {
            guard let descriptor = item["contentDescriptor"] as? [String: Any],
                  (descriptor["kind"] as? String) == "song",
                  let identifiers = descriptor["identifiers"] as? [String: Any],
                  let raw = identifiers["storeAdamID"] else { return }
            // The store id arrives as a string, but a number would be an odd
            // thing to lose the whole ranking over.
            let storeID: String
            if let text = raw as? String {
                storeID = text
            } else if let number = raw as? NSNumber {
                storeID = number.stringValue
            } else {
                return
            }

            let title = item["title"] as? String ?? ""
            guard !title.isEmpty else { return }
            let artist = Self.artist(from: item["subtitle"] as? String)
            let key = CatalogMerge.matchKey(title: title, artist: artist)

            if !storeID.isEmpty, seenIDs.insert(storeID).inserted { appleIDs.append(storeID) }
            if seenKeys.insert(key).inserted { keys.append(key) }
        }

        // The "top" section is the app's primary relevance ordering but mixes
        // songs with artists, albums and videos; the "track" section is songs
        // only. Reading top first and filling in from track afterwards gives
        // every song Apple returned a position, with the best-ranked ones
        // leading.
        for page in pages {
            guard let data = page["data"] as? [String: Any],
                  let sections = data["sections"] as? [[String: Any]] else { continue }

            for wanted in ["top-search-section", "track-section"] {
                for section in sections
                where (section["id"] as? String)?.hasPrefix(wanted) == true {
                    for item in (section["items"] as? [[String: Any]]) ?? [] { add(item) }
                }
            }
        }

        guard !keys.isEmpty else { return nil }
        return Order(appleIDs: appleIDs, keys: keys)
    }

    /// `"Song · The Weeknd"` → `"The Weeknd"`. Apple separates with a narrow
    /// no-break space (U+202F), and a plain `·` split misses it.
    nonisolated static func artist(from subtitle: String?) -> String {
        guard let subtitle, !subtitle.isEmpty else { return "" }
        for separator in ["\u{202F}\u{00B7}\u{202F}", "\u{00B7}", "·"] {
            if let range = subtitle.range(of: separator) {
                return subtitle[range.upperBound...]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
        return subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The `<script id="serialized-server-data">` JSON blob, if present.
    ///
    /// Shared beyond this file: `ApplePlaylist` reads a playlist page out of
    /// the same blob (one SSR payload shape, two readers — the reader must not
    /// drift between them).
    nonisolated static func payload(in html: String) -> Data? {
        let marker = "id=\"serialized-server-data\""
        guard let markerRange = html.range(of: marker) else { return nil }
        // The opening tag's `>` comes after any other attributes.
        guard let openEnd = html[markerRange.upperBound...].firstIndex(of: ">") else { return nil }
        let bodyStart = html.index(after: openEnd)
        guard let closeRange = html.range(of: "</script>", range: bodyStart..<html.endIndex) else {
            return nil
        }
        let body = html[bodyStart..<closeRange.lowerBound]
        return body.data(using: .utf8)
    }
}
