import Foundation
import os

/// Turns Apple store ids into playable, fully-described rows.
///
/// `AppleSearchRanking` reads Apple's own ordering off the server-rendered
/// search page and hands back the ids in that order — but the page carries
/// nothing else. Measured on its 493 KB payload: no `previewUrl`, no `.m4a`, no
/// `playParams`, and no album, year, genre or duration for songs. Only title,
/// `"Song · Artist"`, artwork and the id.
///
/// The public lookup endpoint fills that in — one id becomes a row with album,
/// duration, genre, year, 600 px artwork and the 30-second preview — and it
/// takes comma-separated batches, so a whole search page of ids costs a single
/// request.
///
/// This is what makes Apple's *ranking* reachable as Apple's *rows*. The case
/// that proves it: Apple's page ranks `Blinding Lights` — The Weeknd first, and
/// it does so using store id `1488408568`, a pressing the search API does not
/// return at all. The API's own copies of the song sit at positions 8, 9, 13,
/// 16 and 20, behind a remix and three covers, because its relevance model is
/// not the app's. So the id Apple actually ranked can only become a row this
/// way — and its metadata then wins the merged row, because Apple describes a
/// song better than anyone else we query and `CatalogMerge` picks the row on
/// metadata. The canonical album, duration and artwork show up, while playback
/// is still chosen separately by `PlaybackResolver`.
@MainActor
final class AppleStoreLookup {
    static let shared = AppleStoreLookup()

    /// Ids repeat heavily across searches (the same song is Apple's top result
    /// for a dozen queries), so this cache is what keeps the second search free.
    private var cache: [String: MediaItem] = [:]
    private var cacheOrder: [String] = []
    private let cacheLimit = 400

    private init() {}

    /// Rows for these store ids, in the order given. Ids Apple no longer serves
    /// — pulled releases, other storefronts' exclusives — come back absent
    /// rather than as an error, and `known` skips ids we already hold a row for.
    func rows(for ids: [String], excluding known: Set<String> = []) async -> [MediaItem] {
        let wanted = ids.filter { !$0.isEmpty && !known.contains($0) }
        let missing = wanted.filter { cache[$0] == nil }
        if !missing.isEmpty {
            for (id, item) in await fetch(missing) { store(item, for: id) }
        }
        return wanted.compactMap { cache[$0] }
    }

    private func store(_ item: MediaItem, for id: String) {
        if cache[id] == nil {
            cacheOrder.append(id)
            if cacheOrder.count > cacheLimit { cache[cacheOrder.removeFirst()] = nil }
        }
        cache[id] = item
    }

    /// Look the ids up. Batched because the endpoint is happy with far more
    /// than we ever send — 60 ids in one call was measured at 200 — and because
    /// requests to Apple are a budget, not a free resource.
    private func fetch(_ ids: [String]) async -> [String: MediaItem] {
        var found: [String: MediaItem] = [:]
        for batch in stride(from: 0, to: ids.count, by: 50).map({ Array(ids[$0..<min($0 + 50, ids.count)]) }) {
            var components = URLComponents(string: "https://itunes.apple.com/lookup")!
            components.queryItems = [URLQueryItem(name: "id", value: batch.joined(separator: ","))]
            guard let url = components.url,
                  let payload = try? await SearchHTTP.jsonObject(url) as? [String: Any],
                  let results = payload["results"] as? [[String: Any]] else { continue }

            for entry in results {
                // The lookup happily returns albums and artists too; only songs
                // are rows.
                guard (entry["kind"] as? String) == "song",
                      let item = ITunesProvider.item(from: entry),
                      let storeID = item.appleStoreID else { continue }
                found[storeID] = item
            }
        }
        if found.isEmpty {
            os_log(.info, "[AppleLookup] no rows for %d id(s)", ids.count)
        }
        return found
    }
}
