import Foundation
import os

/// Apple's search *suggestions* — the terms the Music app prints above the
/// results, which the trace draws as three rows.
///
/// These had no source for a long time. Six endpoints were probed and all were
/// dead or unauthorised: `MZSearchHints.woa/wa/hints` echoes the query back,
/// `MZStoreServices.woa/ws/search/suggestions` serves the legacy RSS generator
/// page, `music.apple.com/us/search/suggestions` is a 404, and
/// `amp-api.music.apple.com/v1/catalog/us/search/suggestions` answers **401**
/// without a token. The page's own payload carries `suggestions` only as an
/// `aria-controls` reference to an element a script fills in later.
///
/// The route that works is the one Apple's web player uses, and it explains the
/// 401. There is no `desktop-music-app/config/environment` meta tag any more;
/// the player's bearer token is a JWT embedded in the app bundle it loads:
///
///  1. `music.apple.com/{sf}/search?term=…` — the same desktop-Safari fetch
///     `AppleSearchRanking` already makes. Read the bundle URL out of it.
///  2. Fetch that bundle and take the token beside MusicKit's `developerToken`.
///     It is a 70-day JWT (`iss: "AMPWebPlay"`), so it is cached by its own
///     expiry and re-read after — never hardcoded, or the feature would die
///     silently the day the token does.
///  3. Call `amp-api.music.apple.com/v1/catalog/{sf}/search/suggestions` with
///     exactly the parameters the player sends. Two traps cost real time here:
///     the kinds list is `kinds=terms,topResults` (`types` is the separate,
///     repeated resource-kind list), and `l` is a *language* tag, not a limit —
///     `limit[results:terms]` is the limit, and the `naturalLanguage` flag the
///     bundle adds is rejected outright by the API.
///
/// Verified against the real API: for `music` it returns "music videos",
/// "musicals", "musica cristiana" — the trace's own three rows, which is how we
/// know the design was drawn from this endpoint.
///
/// Like the ranking scrape, failure is silent and safe: no token, no reachable
/// bundle, or Apple moving the markup all mean "no suggestions", never an error
/// on screen.
@MainActor
final class AppleSearchSuggestions {
    static let shared = AppleSearchSuggestions()

    /// A bearer token and when it stops being one.
    private struct Token {
        let value: String
        let source: String
        let expires: Date?

        var isUsable: Bool {
            // Treat an unreadable expiry as short-lived rather than eternal: a
            // token we cannot date is one we should be willing to re-read.
            guard let expires else { return false }
            return expires.timeIntervalSinceNow > 60
        }
    }

    private var token: Token?
    private var tokenTask: Task<Token?, Never>?
    private var cache = LRUCache<String, [String]>(limit: 20)
    private let storefront = "us"
    private let language = "en-US"

    /// The resource kinds the web player asks for, verbatim from its bundle.
    private static let suggestionTypes = [
        "activities", "artists", "albums", "editorial-items", "music-movies",
        "music-videos", "playlists", "record-labels", "songs", "stations",
        "tv-episodes",
    ]

    private static let browserUserAgent =
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 "
        + "(KHTML, like Gecko) Version/17.0 Safari/605.1.15"

    private init() {}

    // MARK: - Suggestions

    /// Terms to offer for a partial query, in Apple's order. Empty when
    /// unavailable — callers draw nothing rather than reporting a failure.
    func suggestions(for rawQuery: String) async -> [String] {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard query.count >= 2 else { return [] }
        let key = query.lowercased()
        if let hit = cache.value(for: key) { return hit }

        guard let token = await bearerToken() else { return [] }
        var terms = await fetch(query: query, token: token)
        if terms == nil {
            // A 401 means the cached token died early — Apple rotated the
            // bundle, or the expiry was optimistic. Drop it and read a fresh
            // one, once. The second failure is final: no retry loop.
            self.token = nil
            guard let fresh = await bearerToken() else { return [] }
            terms = await fetch(query: query, token: fresh)
        }
        guard let terms else { return [] }

        cache.set(terms, for: key)
        return terms
    }

    /// `nil` means "the token was refused" (worth a refresh); `[]` means the
    /// call worked and Apple had nothing to suggest.
    private func fetch(query: String, token: Token) async -> [String]? {
        var components = URLComponents(string: apiBase)
        components?.queryItems = queryItems(for: query)
        guard let url = components?.url else { return [] }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token.value)", forHTTPHeaderField: "Authorization")
        request.setValue("https://music.apple.com", forHTTPHeaderField: "Origin")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(Self.browserUserAgent, forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 10

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { return [] }
            if http.statusCode == 401 || http.statusCode == 403 { return nil }
            guard (200...299).contains(http.statusCode) else { return [] }
            return Self.terms(in: data)
        } catch {
            os_log(.info, "[AppleSearch] suggestions unreachable: %{public}@",
                   error.localizedDescription)
            return []
        }
    }

    /// The exact parameter set the web player sends. Built by hand rather than
    /// with `URLQueryItem` because the bracketed keys (`limit[results:terms]`)
    /// must reach Apple as written; only the term itself is escaped.
    private func queryItems(for query: String) -> [URLQueryItem] {
        let escaped = query.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? query
        var pairs = [
            "term=\(escaped)",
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
        pairs += Self.suggestionTypes.map { "types=\($0)" }
        // `URLComponents` re-escapes the brackets, which Apple accepts; the
        // values are already safe, so this only has to reproduce the query.
        return pairs.map { pair in
            let parts = pair.split(separator: "=", maxSplits: 1).map(String.init)
            return URLQueryItem(name: parts.first ?? "", value: parts.count > 1 ? parts[1] : nil)
        }
    }

    private var apiBase: String {
        "https://amp-api.music.apple.com/v1/catalog/\(storefront)/search/suggestions"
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

    // MARK: - Token

    /// The cached token, or a fresh read. One fetch at a time however many
    /// searches ask at once: the bundle is 3.3 MB decoded and there is exactly
    /// one of them to read.
    private func bearerToken() async -> Token? {
        if let token, token.isUsable { return token }
        if let tokenTask { return await tokenTask.value }
        let task = Task { [weak self] in await self?.readToken() }
        tokenTask = task
        let fresh = await task.value
        tokenTask = nil
        token = fresh
        return fresh
    }

    /// Page → bundle URL → token. Every step can fail on its own; the whole
    /// thing returns nil rather than throwing.
    private func readToken() async -> Token? {
        guard let page = await pageHTML() else { return nil }
        guard let bundleURL = Self.bundleURL(in: page) else {
            os_log(.info, "[AppleSearch] no bundle in the search page; token unread")
            return nil
        }
        guard let bundle = await text(at: bundleURL, timeout: 30) else { return nil }
        let candidates = Self.tokenCandidates(in: bundle)
        guard !candidates.isEmpty else {
            os_log(.info, "[AppleSearch] bundle carried no bearer token")
            return nil
        }
        // Verified by *calling*, not by inspecting: a token that answers 200 is
        // good, whatever its issuer claim says. Costs one extra request, and
        // only when a token is being read.
        for (value, source) in candidates {
            let probe = Token(value: value, source: source, expires: Self.expiry(of: value))
            if await isAccepted(probe) {
                os_log(.info, "[AppleSearch] token from %{public}@, expires %{public}@",
                       source, probe.expires.map(String.init(describing:)) ?? "unknown")
                return probe
            }
        }
        os_log(.info, "[AppleSearch] no candidate token was accepted")
        return nil
    }

    private func isAccepted(_ token: Token) async -> Bool {
        // Split deliberately: `await fetch(...) != nil` reads as comparing an
        // async expression to nil, which the compiler rejects.
        let answer = await fetch(query: "music", token: token)
        return answer != nil
    }

    private func pageHTML() async -> String? {
        // Explicit return: an implicit single-expression one still has to say
        // `await`, and leaving it out is a compile error, not a warning.
        return await text(at: "https://music.apple.com/\(storefront)/search?term=music", timeout: 10)
    }

    private func text(at address: String, timeout: TimeInterval) async -> String? {
        guard let url = URL(string: address) else { return nil }
        var request = URLRequest(url: url)
        request.setValue(Self.browserUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")
        request.timeoutInterval = timeout
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode)
            else { return nil }
            return String(data: data, encoding: .utf8)
        } catch {
            os_log(.info, "[AppleSearch] %{public}@ unreachable: %{public}@",
                   address, error.localizedDescription)
            return nil
        }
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
        guard let token = await bearerToken() else { return nil }
        let sep = pathAndQuery.contains("?") ? "&" : "?"
        guard let url = URL(string:
            "https://amp-api.music.apple.com/v1/catalog/\(storefront)/\(pathAndQuery)"
            + "\(sep)l=\(language)&platform=web") else { return nil }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token.value)", forHTTPHeaderField: "Authorization")
        request.setValue("https://music.apple.com", forHTTPHeaderField: "Origin")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(Self.browserUserAgent, forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 10
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else { return nil }
        return data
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

    // MARK: - Reading the bundle (pure, so it is testable off the main actor)

    /// The app bundle the search page's own scripts point at. The page also
    /// references a `-legacy` build; that one is a fallback shell, so it is only
    /// used when nothing else is on offer.
    nonisolated static func bundleURL(in html: String) -> String? {
        let pattern = #"<script[^>]*src="(/assets/index[^"]*\.js)""#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(html.startIndex..<html.endIndex, in: html)
        let paths = regex.matches(in: html, range: range).compactMap { match -> String? in
            guard let captured = Range(match.range(at: 1), in: html) else { return nil }
            return String(html[captured])
        }
        let modern = paths.first { !$0.contains("-legacy") } ?? paths.first
        return modern.map { "https://music.apple.com\($0)" }
    }

    /// Bearer tokens in the bundle, best guess first.
    ///
    /// Two strategies, because the bundle is not consistent about this: the
    /// player declares `developerToken:<variable>`, so follow that variable to
    /// its literal, and also take any JWT that looks like an Apple one. Which
    /// candidate actually works is settled by `isAccepted`, not here.
    nonisolated static func tokenCandidates(in bundle: String) -> [(String, String)] {
        var found: [(String, String)] = []
        var seen = Set<String>()
        func add(_ value: String, _ source: String) {
            guard value.count > 100, value.hasPrefix("eyJ"), seen.insert(value).inserted else { return }
            found.append((value, source))
        }
        if let declaration = bundle.range(of: #"developerToken:\s*(\w+)"#, options: .regularExpression) {
            let fragment = bundle[declaration]
            if let separator = fragment.firstIndex(of: ":") {
                let name = fragment[fragment.index(after: separator)...]
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                let assignment = #""# + name + #"\s*=\s*"(eyJ[A-Za-z0-9_\-\.]+)""#
                if let regex = try? NSRegularExpression(pattern: assignment) {
                    let range = NSRange(bundle.startIndex..<bundle.endIndex, in: bundle)
                    for match in regex.matches(in: bundle, range: range).prefix(2) {
                        if let value = Range(match.range(at: 1), in: bundle) {
                            add(String(bundle[value]), "bundle variable \(name)")
                        }
                    }
                }
            }
        }
        // Fallback: any JWT in the bundle. Apple's are the long ones, and the
        // first few are the app's own; the API call decides.
        if let regex = try? NSRegularExpression(pattern: #""(eyJ[A-Za-z0-9_\-\.]{150,})""#) {
            let range = NSRange(bundle.startIndex..<bundle.endIndex, in: bundle)
            for match in regex.matches(in: bundle, range: range).prefix(6) {
                if let value = Range(match.range(at: 1), in: bundle) {
                    add(String(bundle[value]), "bundle JWT scan")
                }
            }
        }
        return found
    }

    /// The token's own `exp` claim — the only trustworthy expiry we have, and
    /// the reason a read token can be cached for weeks.
    nonisolated static func expiry(of token: String) -> Date? {
        let parts = token.split(separator: ".")
        guard parts.count > 1 else { return nil }
        var payload = String(parts[1])
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while payload.count % 4 != 0 { payload += "=" }
        guard let data = Data(base64Encoded: payload),
              let claims = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let seconds = claims["exp"] as? TimeInterval else { return nil }
        return Date(timeIntervalSince1970: seconds)
    }
}
