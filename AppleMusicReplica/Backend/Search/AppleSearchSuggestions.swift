import Foundation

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
    private var storefront: String { AppleStorefront.code }
    private let language = "en-US"

    private nonisolated static let suggestionTypes = [
        "activities", "artists", "albums", "editorial-items", "music-movies",
        "music-videos", "playlists", "record-labels", "songs", "stations",
        "tv-episodes",
    ]

    private nonisolated static let siblingPagesToRead = 3

    private init() {}

    func suggestions(for rawQuery: String) async -> [String] {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard query.count >= SearchQuery.minimumLength else { return [] }
        let key = query.lowercased()
        return (try? await terms.value(key) { _ in
            guard let fetched = await self.fetch(query: query) else { throw Refused() }
            return fetched
        }) ?? []
    }

    private func fetch(query: String) async -> [String]? {
        var components = URLComponents()
        components.queryItems = Self.queryItems(for: query, language: language)
        guard let q = components.plusSafeQuery,
              let data = await ModuleRegistry.shared.ampGet("\(storefront)/search/suggestions?\(q)") else { return nil }
        return Self.terms(in: data)
    }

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

    nonisolated static func terms(in data: Data) -> [String]? {
        guard let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let results = root["results"] as? [String: Any],
              let suggestions = results["suggestions"] as? [Any] else { return nil }
        return suggestions
            .compactMap { $0 as? [String: Any] }
            .filter { $0["kind"] as? String == "terms" }
            .compactMap { ($0["displayTerm"] as? String) ?? ($0["searchTerm"] as? String) }
            .filter { !$0.isEmpty }
    }

    private func albumPage(_ id: some CustomStringConvertible) async -> String? {
        await ModuleRegistry.shared.webPage("\(storefront)/album/\(id)")
    }

    private nonisolated static func pageFacts(in html: String) async -> (notes: String?, art: String?) {
        await Work.background { (pageNotes(in: html), pageArtwork(in: html)) }
    }

    /// Born / From exactly as the web player's ⓘ panel shows them. The panel
    /// is hydrated client-side from one amp-api call —
    /// `v1/catalog/{sf}/artists/{id}?extend=bornOrFormed,origin` — which the
    /// static artist page HTML never contains (verified against the live
    /// page: pressing ⓘ fires this exact request). Shares the suggestions
    /// pipeline's bearer token; silent nils on any failure, like everything
    /// else here.
    func artistFacts(artistID: String) async -> (born: String?, from: String?) {
        guard let data = await ampData("artists/\(artistID)?extend=bornOrFormed,origin") else { return (nil, nil) }
        return Self.artistFacts(in: data)
    }

    func artistPhotoTemplate(artistID: String) async -> String? {
        guard let data = await ampData("artists/\(artistID)") else { return nil }
        return ArtistPhotoRules.template(inCatalog: data)
    }

    private func ampData(_ pathAndQuery: String) async -> Data? {
        let sep = pathAndQuery.contains("?") ? "&" : "?"
        return await ModuleRegistry.shared.ampGet("\(storefront)/\(pathAndQuery)\(sep)l=\(language)&platform=web")
    }

    struct AlbumFacts: Sendable, Codable {
        var headerLine: String?
        var notes: String?
        var artworkURL: String?
        var artworkFile: String?
    }

    func albumFacts(albumID: String) async -> AlbumFacts? {
        async let amp = ampData("albums/\(albumID)")
        // The notes and cover are on the public album page even when the
        // amp-api answers without them (or not at all).
        async let page = albumPage(albumID)
        var facts = await amp.flatMap { Self.albumFacts(in: $0) }
        if let html = await page {
            let (notes, art) = await Self.pageFacts(in: html)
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
        guard let url = AppleSearchRanking.ogImage(in: html), AddressCheck.isAppleArtwork(URL(string: url)),
              let slash = url.lastIndex(of: "/") else { return nil }
        return String(url[..<slash]) + "/1400x1400bb.jpg"
    }

    private nonisolated static let notesMarker = #"data-testid="truncate-text""#

    nonisolated static func pageNotes(in html: String) -> String? {
        var from = html.startIndex
        while let marker = html.range(of: notesMarker, range: from..<html.endIndex) {
            let before = html[from..<marker.lowerBound]
            from = marker.upperBound
            let tagStart = before.lastIndex(of: ">").map { before.index(after: $0) } ?? before.startIndex
            guard before[tagStart...].contains("<p") else { continue }
            guard let tagEnd = html[marker.upperBound...].firstIndex(of: ">") else { return nil }
            let body = html.index(after: tagEnd)
            guard let close = html.range(of: "</p>", range: body..<html.endIndex) else { return nil }
            let text = notesMarkdown(String(html[body..<close.lowerBound]))
            return text.isEmpty ? nil : text
        }
        return nil
    }

    func albumFacts(forTrackID trackID: String) async -> AlbumFacts? {
        guard let entry = (try? await ITunesProvider.results(.lookup, ["id": trackID], what: "track"))?.first,
              let collection = entry["collectionId"] as? Int else { return nil }
        var facts = Self.withTrackFallback(await albumFacts(albumID: String(collection)), entry: entry)
        // Apple writes the notes on one edition only (Pink Tape: the explicit
        // page has them, the clean one the library saved does not).
        if facts?.notes == nil,
           let name = entry["collectionName"] as? String,
           let artistID = entry["artistId"] as? Int,
           let sibling = await siblingEditionNotes(title: name, artistID: artistID, excluding: collection) {
            facts = facts ?? AlbumFacts()
            facts?.notes = sibling.notes
            if let art = sibling.art { facts?.artworkURL = art }
        }
        return facts ?? AlbumFacts()
    }

    nonisolated static func withTrackFallback(_ facts: AlbumFacts?, entry: [String: Any]) -> AlbumFacts? {
        guard facts?.headerLine == nil,
              let line = headerLine(genre: entry["primaryGenreName"] as? String, releaseDate: entry["releaseDate"] as? String)
        else { return facts }
        var filled = facts ?? AlbumFacts()
        filled.headerLine = line
        return filled
    }

    nonisolated static func headerLine(genre: String?, releaseDate: String?) -> String? {
        let parts = [genre.flatMap { $0 == "Music" ? nil : $0 }, releaseDate.map { String($0.prefix(4)) }].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// The artist's catalog lists every edition of an album; the title search
    /// does not (Pink Tape's explicit edition never comes back from it).
    private func siblingEditionNotes(title: String, artistID: Int, excluding id: Int) async -> (notes: String, art: String?)? {
        guard let results = try? await ITunesProvider.results(
            .lookup, ["id": String(artistID), "entity": "album", "limit": "200"], what: "artist editions") else { return nil }
        let editions = results.filter {
            ($0["collectionId"] as? Int).map { $0 != id } == true
                && ($0["collectionName"] as? String)?.caseInsensitiveCompare(title) == .orderedSame
        }.prefix(Self.siblingPagesToRead)
        for other in editions {
            guard let otherID = other["collectionId"] as? Int, let html = await albumPage(otherID) else { continue }
            let page = await Self.pageFacts(in: html)
            guard let notes = page.notes else { continue }
            return (notes, page.art)
        }
        return nil
    }

    private struct CatalogReply<Attributes: Decodable>: Decodable {
        struct Resource: Decodable { let attributes: Attributes? }
        let data: [Resource]?

        static func first(in json: Data) -> Attributes? {
            (try? JSONDecoder().decode(Self.self, from: json))?.data?.first?.attributes
        }
    }

    private struct AlbumAttributes: Decodable {
        struct Notes: Decodable {
            let standard: String?
            let short: String?
        }
        let genreNames: [String]?
        let releaseDate: String?
        let editorialNotes: Notes?
    }

    private struct ArtistAttributes: Decodable {
        let bornOrFormed: String?
        let origin: String?
    }

    nonisolated static func albumFacts(in data: Data) -> AlbumFacts? {
        guard let attributes = CatalogReply<AlbumAttributes>.first(in: data) else { return nil }
        let genre = attributes.genreNames?.first { $0 != "Music" }
        let raw = attributes.editorialNotes?.standard ?? attributes.editorialNotes?.short
        return AlbumFacts(headerLine: headerLine(genre: genre, releaseDate: attributes.releaseDate),
                          notes: raw.map(notesMarkdown).flatMap { $0.isEmpty ? nil : $0 })
    }

    private nonisolated static let italicMark = "\u{E000}"

    nonisolated static func notesMarkdown(_ html: String) -> String {
        let marked = html.replacingOccurrences(of: "</?(i|em)(\\s[^>]*)?>", with: italicMark, options: .regularExpression)
            .replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: .regularExpression)
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        return HTMLText.decodingEntities(marked)
            .replacingOccurrences(of: #"([\\*_\[\]`<])"#, with: #"\\$1"#, options: .regularExpression)
            .replacingOccurrences(of: italicMark, with: "*")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    nonisolated static func artistFacts(in data: Data) -> (born: String?, from: String?) {
        let attributes = CatalogReply<ArtistAttributes>.first(in: data)
        return (attributes?.bornOrFormed, attributes?.origin)
    }

}
