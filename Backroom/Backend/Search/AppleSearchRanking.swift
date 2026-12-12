import Combine
import Foundation
import os

@MainActor
final class AppleSearchRanking {
    static let shared = AppleSearchRanking()

    struct Order: Sendable, Codable {
        var appleIDs: [String] = []
        var keys: [String] = []
        var fromSpotify: Bool? = nil

        var isEmpty: Bool { appleIDs.isEmpty && keys.isEmpty }
        var spotifyWins: Bool { fromSpotify == true }

        func preferring(_ other: [String]) -> Order {
            other.isEmpty ? self : Order(appleIDs: [], keys: other, fromSpotify: true)
        }

        struct Positions: Sendable {
            let ids: [String: Int]
            let keys: [String: Int]

            func position(appleID: String?, key: String) -> Int? {
                let byID = appleID.flatMap { ids[$0] }
                let byKey = keys[key]
                switch (byID, byKey) {
                case let (id?, key?): return min(id, key)
                case let (id?, nil): return id
                case let (nil, key?): return key
                case (nil, nil): return nil
                }
            }
        }

        var positions: Positions {
            Positions(ids: Self.firstPlaces(appleIDs), keys: Self.firstPlaces(keys))
        }

        func position(appleID: String?, key: String) -> Int? {
            positions.position(appleID: appleID, key: key)
        }

        private static func firstPlaces(_ list: [String]) -> [String: Int] {
            var places: [String: Int] = [:]
            for (index, value) in list.enumerated() where places[value] == nil { places[value] = index }
            return places
        }
    }

    struct Snapshot: Sendable, Codable {
        let order: Order
        let items: [CatalogItem]
        var shelf: [CatalogItem] = []

        var isEmpty: Bool { order.isEmpty && items.isEmpty }
    }

    private struct Empty: Error {}

    private let snapshots = Store<String, Snapshot>(StorePolicy(
        name: "SearchRanking",
        version: 1,
        memoryLimit: 30,
        isFresh: { _, _ in true },
        persistence: .memory
    ))

    private init() {}

    func snapshot(for query: String) async -> Snapshot {
        let key = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if case .fresh(let hit) = snapshots.cached(key) { return hit }
        let empty = Snapshot(order: Order(), items: [])
        return (try? await snapshots.value(key) { _ in
            guard let scraped = await self.scrape(query), !scraped.isEmpty else { throw Empty() }
            return scraped
        }) ?? empty
    }

    struct CatalogItem: Sendable, Equatable, Hashable, Codable {
        let kind: String
        let id: String
        let title: String
        let subtitle: String
        let artworkURL: URL?
        let url: URL?
        let key: String
        /// The store page's own verdict on the E badge: the SSR item carries
        /// `showExplicitBadge`, side by side with the title and subtitle, so the
        /// badge follows the payload rather than anything we infer. (There is no
        /// `contentRating` in this payload at all; `showExplicitBadge` is what
        /// the store page itself uses to decide the badge it draws.)
        let isExplicit: Bool
    }

    nonisolated static let listKinds: Set<String> = ["song", "album", "playlist", "artist", "musicVideo"]

    private nonisolated static let fillFrom: [(kind: String, section: String)] = [
        ("artist", "bubble-section"),
        ("playlist", "square-section - playlist"),
        ("musicVideo", "vertical-video-section"),
    ]

    private nonisolated static func append(_ raw: [String: Any],
                                           to items: inout [CatalogItem],
                                           seen: inout Set<String>) {
        guard let descriptor = raw["contentDescriptor"] as? [String: Any],
              let kind = descriptor["kind"] as? String,
              listKinds.contains(kind),
              let identifiers = descriptor["identifiers"] as? [String: Any],
              let id = identifiers["storeAdamID"] as? String, AddressCheck.isStoreID(id),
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

    nonisolated static func catalogItems(in html: String) -> [CatalogItem] {
        catalogItems(pages: pageData(in: html))
    }

    nonisolated static func catalogItems(pages: [[String: Any]]) -> [CatalogItem] {
        var items: [CatalogItem] = []
        var seen = Set<String>()
        for data in pages {
            guard let sections = data["sections"] as? [[String: Any]] else { continue }

            for section in sections where (section["id"] as? String)?.hasPrefix("top-search-section") == true {
                for item in (section["items"] as? [[String: Any]]) ?? [] {
                    append(item, to: &items, seen: &seen)
                }
            }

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

    nonisolated static func artwork(from raw: Any?) -> URL? {
        guard let dictionary = (raw as? [String: Any])?["dictionary"] as? [String: Any],
              let template = dictionary["url"] as? String else { return nil }
        let width = (dictionary["width"] as? NSNumber)?.doubleValue ?? 0
        let height = (dictionary["height"] as? NSNumber)?.doubleValue ?? 0
        let target = 600.0
        let w = Int(target)
        let h = width > 0 ? Int((target * height / width).rounded()) : Int(target)
        return SearchHTTP.filled(template, width: w, height: h)
    }

    private func scrape(_ query: String) async -> Snapshot? {
        var components = URLComponents()
        components.queryItems = [URLQueryItem(name: "term", value: query)]
        guard let q = components.plusSafeQuery,
              let html = await ModuleRegistry.shared.webPage("\(AppleStorefront.code)/search?\(q)") else { return nil }
        return await Work.background { Self.snapshot(in: html) }
    }

    nonisolated static func snapshot(in html: String) -> Snapshot {
        let pages = pageData(in: html)
        return Snapshot(order: parse(pages: pages) ?? Order(), items: catalogItems(pages: pages),
                        shelf: shelfAlbums(pages: pages))
    }

    nonisolated static func shelfAlbums(pages: [[String: Any]]) -> [CatalogItem] {
        SearchLead.shelfAlbums(pages: pages).map { album in
            CatalogItem(kind: "album",
                        id: album.id,
                        title: album.title,
                        subtitle: "Album · \(album.artist)",
                        artworkURL: artwork(from: album.artwork),
                        url: album.url,
                        key: CatalogMerge.matchKey(title: album.title, artist: album.artist),
                        isExplicit: album.isExplicit)
        }
    }

    nonisolated static func parse(_ html: String) -> Order? {
        parse(pages: pageData(in: html))
    }

    nonisolated static func parse(pages: [[String: Any]]) -> Order? {
        var appleIDs: [String] = []
        var keys: [String] = []
        var seenIDs = Set<String>()
        var seenKeys = Set<String>()

        func add(_ item: [String: Any]) {
            guard let descriptor = item["contentDescriptor"] as? [String: Any],
                  (descriptor["kind"] as? String) == "song",
                  let identifiers = descriptor["identifiers"] as? [String: Any],
                  let raw = identifiers["storeAdamID"] else { return }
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

        for data in pages {
            guard let sections = data["sections"] as? [[String: Any]] else { continue }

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

    nonisolated static func ogImage(in html: String) -> String? {
        guard let range = html.range(of: "property=\"og:image\" content=\"") else { return nil }
        let rest = html[range.upperBound...]
        return rest.firstIndex(of: "\"").map { String(rest[..<$0]) }
    }

    nonisolated static func pageData(in html: String) -> [[String: Any]] {
        guard let json = payload(in: html),
              let root = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let pages = root["data"] as? [[String: Any]] else { return [] }
        return pages.compactMap { $0["data"] as? [String: Any] }
    }

    private nonisolated static func payload(in html: String) -> Data? {
        let marker = "id=\"serialized-server-data\""
        guard let markerRange = html.range(of: marker) else { return nil }
        guard let openEnd = html[markerRange.upperBound...].firstIndex(of: ">") else { return nil }
        let bodyStart = html.index(after: openEnd)
        guard let closeRange = html.range(of: "</script>", range: bodyStart..<html.endIndex) else {
            return nil
        }
        let body = html[bodyStart..<closeRange.lowerBound]
        return body.data(using: .utf8)
    }
}
