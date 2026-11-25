import Foundation
import os

/// Apple's search suggestions, album facts and artist facts. The app makes no Apple
/// request itself: pages and catalog-API calls go through an added web module
/// (`ModuleRegistry.webPage` / `ampGet`); without one, everything here is empty.
@MainActor
final class AppleSearchSuggestions {
    static let shared = AppleSearchSuggestions()


    private struct Refused: Error {}

    private let terms = Store<String, [String]>(StorePolicy(
        name: "SearchSuggestions",
        version: 1,
        memoryLimit: 20,
        isFresh: { _, _ in true },
        shouldSave: { _ in false }
    ))
    private let storefront = "us"
    private let language = "en-US"

    /// The resource kinds the web player asks for, verbatim from its bundle.
    private nonisolated static let suggestionTypes = [
        "activities", "artists", "albums", "editorial-items", "music-movies",
        "music-videos", "playlists", "record-labels", "songs", "stations",
        "tv-episodes",
    ]


    private init() {}

    // MARK: - Suggestions

    /// Terms to offer for a partial query, in Apple's order. Empty when
    /// unavailable — callers draw nothing rather than reporting a failure.
    func suggestions(for rawQuery: String) async -> [String] {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard query.count >= 2 else { return [] }
        let key = query.lowercased()
        if case .fresh(let hit) = terms.cached(key) { return hit }
        return (try? await terms.value(key) { _ in
            guard let fetched = await self.fetch(query: query) else { throw Refused() }
            return fetched
        }) ?? []
    }

    /// `nil` means "the token was refused" (worth a refresh); `[]` means the
    /// call worked and Apple had nothing to suggest.
    private func fetch(query: String) async -> [String]? {
        var components = URLComponents()
        components.queryItems = Self.queryItems(for: query, language: language)
        guard let q = components.percentEncodedQuery,
              let data = await ModuleRegistry.shared.ampGet("\(storefront)/search/suggestions?\(q)") else { return nil }
        return Self.terms(in: data)
    }

    /// The exact parameter set the web player sends. Built by hand rather than
    /// with `URLQueryItem` because the bracketed keys (`limit[results:terms]`)
    /// must reach Apple as written; only the term itself is escaped.
    nonisolated static func queryItems(for query: String, language: String) -> [URLQueryItem] {
        var pairs = [
            "term=\(query)",
            "l=\(language)",
            "platform=web",
            "kinds=terms,topResults",
            "omit[resource]=autos",
            "art[url]=c,f",
            "limit[results:terms]=5",
            "limit[results:topResults]=10",
            "fields[albums]=artistName,artwork,contentRating,name,playParams,url",
            "fields[artists]=url,name,artwork",
        ]
        pairs += suggestionTypes.map { "types=\($0)" }
        // `URLComponents` re-escapes the brackets, which Apple accepts; the
        // values are already safe, so this only has to reproduce the query.
        return pairs.map { pair in
            let parts = pair.split(separator: "=", maxSplits: 1).map(String.init)
            return URLQueryItem(name: parts.first ?? "", value: parts.count > 1 ? parts[1] : nil)
        }
    }


    /// The `terms` entries of a suggestions payload, in Apple's order.
    nonisolated static func terms(in data: Data) -> [String] {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let results = root["results"] as? [String: Any],
              let suggestions = results["suggestions"] as? [[String: Any]] else { return [] }
        return suggestions
            .filter { $0["kind"] as? String == "terms" }
            .compactMap { ($0["displayTerm"] as? String) ?? ($0["searchTerm"] as? String) }
            .filter { !$0.isEmpty }
    }

    private func text(at address: String, timeout: TimeInterval) async -> String? {
        guard address.hasPrefix("https://music.apple.com/") else { return nil }
        return await ModuleRegistry.shared.webPage(String(address.dropFirst("https://music.apple.com/".count)))
    }

    // MARK: - Artist facts (the ⓘ panel)

    /// Born / From exactly as the web player's ⓘ panel shows them. The panel
    /// is hydrated client-side from one amp-api call —
    /// `v1/catalog/{sf}/artists/{id}?extend=bornOrFormed,origin` — which the
    /// static artist page HTML never contains (verified against the live
    /// page: pressing ⓘ fires this exact request). Shares the suggestions
    /// pipeline's bearer token; silent nils on any failure, like everything
    /// else here.
    func artistFacts(artistID: String) async -> (born: String?, from: String?) {
        guard let data = await ampData("artists/\(artistID)?extend=bornOrFormed,origin") else { return (nil, nil) }
        return Self.facts(in: data)
    }

    /// One authed amp-api GET under `v1/catalog/{sf}/`; nil on any failure.
    private func ampData(_ pathAndQuery: String) async -> Data? {
        let sep = pathAndQuery.contains("?") ? "&" : "?"
        return await ModuleRegistry.shared.ampGet("\(storefront)/\(pathAndQuery)\(sep)l=\(language)&platform=web")
    }

    // MARK: - Album facts (header line + description)

    /// What Apple's album page shows that the iTunes lookup does not carry:
    /// the "Genre · Year · Lossless" line and the editorial description.
    struct AlbumFacts: Sendable, Codable {
        var headerLine: String?
        var notes: String?
        /// The album page's own cover, full-size (og:image with the crop undone).
        var artworkURL: String?
        /// Basename of the saved cover in the Artwork folder (set once applied).
        var artworkFile: String?
    }

    func albumFacts(albumID: String) async -> AlbumFacts? {
        // Both at once: they are independent, and one after the other cost a
        // full extra round trip on every album opened for the first time.
        async let amp = ampData("albums/\(albumID)")
        // The notes and cover are on the public album page even when the
        // amp-api answers without them (or not at all).
        async let page = text(at: "https://music.apple.com/\(storefront)/album/\(albumID)", timeout: 10)
        var facts = await amp.flatMap { Self.albumFacts(in: $0) }
        if let html = await page {
            let notes = Self.pageNotes(in: html)
            let art = Self.pageArtwork(in: html)
            if notes != nil || art != nil {
                facts = facts ?? AlbumFacts()
                if facts?.notes == nil { facts?.notes = notes }
                facts?.artworkURL = art
            }
        }
        return facts
    }

    /// `og:image` is a 1200x630 crop (`.../1200x630wp-60.jpg`); the same path
    /// with a square size asks for the whole cover.
    nonisolated static func pageArtwork(in html: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: #"<meta property="og:image" content="([^"]+)""#),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              let range = Range(match.range(at: 1), in: html) else { return nil }
        let url = String(html[range])
        guard url.contains("mzstatic.com"), let slash = url.lastIndex(of: "/") else { return nil }
        return String(url[..<slash]) + "/1400x1400bb.jpg"
    }

    /// The album page's description: `<p data-testid="truncate-text" ...>`
    /// with `<i>` for titles and blank lines between paragraphs.
    nonisolated static func pageNotes(in html: String) -> String? {
        guard let regex = try? NSRegularExpression(
                pattern: #"<p[^>]*data-testid="truncate-text"[^>]*>(.*?)</p>"#,
                options: [.dotMatchesLineSeparators]),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              let range = Range(match.range(at: 1), in: html) else { return nil }
        let text = plainMarkdown(String(html[range]))
        return text.isEmpty ? nil : text
    }

    /// Same facts for an album saved to the library: the rows keep only the
    /// iTunes TRACK id, so one lookup finds the collection (and, if the amp-api
    /// is down, still yields iTunes' own genre + year for the line).
    func albumFacts(forTrackID trackID: String) async -> AlbumFacts? {
        guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(trackID)"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let entry = (root["results"] as? [[String: Any]])?.first,
              let collection = entry["collectionId"] as? Int else { return nil }
        var facts = await albumFacts(albumID: String(collection))
        if facts == nil {
            let parts = [entry["primaryGenreName"] as? String,
                         (entry["releaseDate"] as? String).map { String($0.prefix(4)) }].compactMap { $0 }
            facts = parts.isEmpty ? nil : AlbumFacts(headerLine: parts.joined(separator: " · "), notes: nil)
        }
        // Apple writes the notes on one edition only (Pink Tape: the explicit
        // page has them, the clean one the library saved does not).
        if facts?.notes == nil,
           let name = entry["collectionName"] as? String,
           let artistID = entry["artistId"] as? Int,
           let sibling = await siblingEditionNotes(title: name, artistID: artistID, excluding: collection) {
            facts = facts ?? AlbumFacts()
            facts?.notes = sibling.notes
            // Same album, so the edition that carries the notes also carries
            // the cover the owner expects when the saved edition's differs.
            let siblingArt = sibling.art
            if let siblingArt { facts?.artworkURL = siblingArt }
        }
        // Resolved but empty is an answer too: callers cache it so an album
        // with no notes isn't re-fetched on every open.
        return facts ?? AlbumFacts()
    }

    /// The artist's catalog lists every edition of an album; the title search
    /// does not (Pink Tape's explicit edition never comes back from it).
    private func siblingEditionNotes(title: String, artistID: Int, excluding id: Int) async -> (notes: String, art: String?)? {
        guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(artistID)&entity=album&limit=200"),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let results = root["results"] as? [[String: Any]] else { return nil }
        // Cap the page fetches: each is ~500KB.
        let editions = results.filter {
            ($0["collectionId"] as? Int).map { $0 != id } == true
                && ($0["collectionName"] as? String)?.caseInsensitiveCompare(title) == .orderedSame
        }.prefix(3)
        for other in editions {
            guard let otherID = other["collectionId"] as? Int,
                  let html = await text(at: "https://music.apple.com/\(storefront)/album/\(otherID)", timeout: 10),
                  let notes = Self.pageNotes(in: html) else { continue }
            return (notes, Self.pageArtwork(in: html))
        }
        return nil
    }


    nonisolated static func albumFacts(in data: Data) -> AlbumFacts? {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let attributes = ((root["data"] as? [[String: Any]])?.first)?["attributes"] as? [String: Any]
        else { return nil }
        let genre = (attributes["genreNames"] as? [String])?.first { $0 != "Music" }
        let year = (attributes["releaseDate"] as? String).map { String($0.prefix(4)) }
        let parts = [genre, year].compactMap { $0 }
        let editorial = attributes["editorialNotes"] as? [String: Any]
        let raw = (editorial?["standard"] as? String) ?? (editorial?["short"] as? String)
        return AlbumFacts(headerLine: parts.isEmpty ? nil : parts.joined(separator: " · "),
                          notes: raw.map(plainMarkdown).flatMap { $0.isEmpty ? nil : $0 })
    }

    /// Apple's notes are HTML (`<i>Title</i>`, `<br>`): keep italics as the
    /// markdown AlbumDescription renders, drop every other tag.
    nonisolated static func plainMarkdown(_ html: String) -> String {
        html.replacingOccurrences(of: "</?(i|em)>", with: "*", options: .regularExpression)
            .replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: .regularExpression)
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// `bornOrFormed` / `origin` out of a catalog-artists payload.
    nonisolated static func facts(in data: Data) -> (born: String?, from: String?) {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let artist = (root["data"] as? [[String: Any]])?.first,
              let attributes = artist["attributes"] as? [String: Any] else { return (nil, nil) }
        return (attributes["bornOrFormed"] as? String, attributes["origin"] as? String)
    }

}
