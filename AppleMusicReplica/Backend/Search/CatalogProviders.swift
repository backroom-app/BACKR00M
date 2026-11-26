import Foundation

/// Apple's long-lived public search API. No key, no account, ~20 req/min.
/// Rows carry a public 30-second preview (`previewUrl`), so every result is
/// playable even with zero modules installed.
struct ITunesProvider: SearchProvider {
    let id = SearchProviderID.itunes

    enum Endpoint: String {
        case search, lookup
    }

    static func results(_ endpoint: Endpoint, _ query: [String: String],
                                what: String) async throws -> [[String: Any]] {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "itunes.apple.com"
        components.path = "/" + endpoint.rawValue
        components.queryItems = query.merging(["country": AppleStorefront.code]) { mine, _ in mine }
            .sorted { $0.key < $1.key }.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = components.plusSafeURL else { throw SearchError.malformed(what) }
        guard let root = try await SearchHTTP.jsonObject(url) as? [String: Any],
              let results = root["results"] as? [[String: Any]] else {
            throw SearchError.malformed("itunes \(what)")
        }
        return results
    }

    private static func artwork(_ entry: [String: Any]) -> URL? {
        SearchHTTP.artworkSized(entry.string("artworkUrl100"), to: 1400)
    }

    private static func year(_ entry: [String: Any]) -> Int? {
        entry.string("releaseDate").flatMap { Int($0.prefix(4)) }
    }

    private static func streamURL(_ entry: [String: Any]) -> URL? {
        entry.string("previewUrl").flatMap(URL.init(string:))
    }

    func search(_ query: String, limit: Int) async throws -> [MediaItem] {
        try await Self.results(.search, ["term": query, "media": "music", "entity": "song",
                                         "limit": String(max(1, min(limit, 50)))], what: "results")
            .compactMap(Self.item(from:))
    }

    static func item(from entry: [String: Any]) -> MediaItem? {
        guard let trackID = entry.int("trackId"),
              let title = entry.string("trackName"),
              let streamURL = streamURL(entry) else { return nil }
        return MediaItem.catalog(
            provider: .itunes,
            trackID: String(trackID),
            title: title,
            artist: MediaItem.artistOrUnknown(entry.string("artistName")),
            album: entry.string("collectionName"),
            albumArtist: entry.string("collectionArtistName"),
            duration: entry.int("trackTimeMillis").map { TimeInterval($0) / 1000 },
            artworkURL: artwork(entry),
            streamURL: streamURL,
            genre: entry.string("primaryGenreName"),
            year: year(entry)
        )
    }

    private func album(from entry: [String: Any]) -> OnlineAlbum? {
        guard let albumID = entry.int("collectionId"),
              let title = entry.string("collectionName") else { return nil }
        return OnlineAlbum(
            provider: id,
            albumID: String(albumID),
            title: title,
            artistName: MediaItem.artistOrUnknown(entry.string("artistName")),
            artworkURL: Self.artwork(entry),
            trackCount: entry.int("trackCount"),
            year: Self.year(entry),
            isExplicit: entry.string("collectionExplicitness") == "explicit",
            collectionType: Self.collectionType(title: title, declared: entry.string("collectionType"))
        )
    }

    static func collectionType(title: String, declared: String?) -> String? {
        if title.hasSuffix(" - Single") { return "Single" }
        if title.hasSuffix(" - EP") { return "EP" }
        return declared
    }

    func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum] {
        try await Self.results(.search, ["term": query, "media": "music", "entity": "album",
                                         "limit": String(max(1, min(limit, 25)))], what: "albums")
            .compactMap(album(from:))
    }

    func albumTracks(_ album: OnlineAlbum) async throws -> [MediaItem] {
        try await Self.results(.lookup, ["id": album.albumID, "entity": "song", "limit": "200"], what: "lookup")
            .compactMap { entry in
                guard entry.string("wrapperType") == "track",
                      let trackID = entry.int("trackId"),
                      let title = entry.string("trackName"),
                      let streamURL = Self.streamURL(entry) else { return nil }
                var item = MediaItem.catalog(
                    provider: id,
                    trackID: String(trackID),
                    title: title,
                    artist: entry.string("artistName") ?? album.artistName,
                    album: entry.string("collectionName") ?? album.title,
                    duration: entry.int("trackTimeMillis").map { TimeInterval($0) / 1000 },
                    artworkURL: Self.artwork(entry) ?? album.artworkURL,
                    streamURL: streamURL,
                    genre: entry.string("primaryGenreName"),
                    year: Self.year(entry)
                )
                item.discNumber = entry.int("discNumber")
                item.trackNumber = entry.int("trackNumber")
                return item
            }
    }

    func artistSongs(_ artistID: String) async throws -> [MediaItem] {
        try await Self.results(.lookup, ["id": artistID, "entity": "song", "limit": "15"], what: "artist songs")
            .compactMap { entry in
                guard entry.string("wrapperType") == "track", var item = Self.item(from: entry) else { return nil }
                item.trackNumber = entry.int("trackNumber")
                item.isExplicit = entry.string("trackExplicitness") == "explicit"
                return item
            }
    }

    func artistAlbums(_ artistID: String) async throws -> [OnlineAlbum] {
        try await Self.results(.lookup, ["id": artistID, "entity": "album", "limit": "25"], what: "artist albums")
            .compactMap { $0.string("wrapperType") == "collection" ? album(from: $0) : nil }
    }

    static func musicVideo(id: String) async -> MediaItem? {
        do {
            return try await results(.lookup, ["id": id, "entity": "musicVideo"], what: "music video")
                .compactMap(item(from:)).first
        } catch {
            return nil
        }
    }

    func artistVideos(_ artistID: String) async throws -> [OnlineVideo] {
        try await Self.results(.lookup, ["id": artistID, "entity": "musicVideo", "limit": "10"], what: "artist videos")
            .compactMap { entry in
                guard let title = entry.string("trackName") else { return nil }
                let videoID: String
                if let trackID = entry.int("trackId") {
                    videoID = String(trackID)
                } else if let collectionID = entry.int("collectionId") {
                    videoID = String(collectionID)
                } else {
                    return nil
                }
                return OnlineVideo(
                    provider: id,
                    videoID: videoID,
                    title: title,
                    artworkURL: Self.artwork(entry),
                    year: Self.year(entry),
                    url: entry.string("trackViewUrl").flatMap(URL.init(string:))
                        ?? entry.string("collectionViewUrl").flatMap(URL.init(string:))
                )
            }
    }
}

enum MusicVideoPlayer {
    @MainActor private static var isResolving = false

    @MainActor
    static func play(id: String?) async {
        guard let id, !id.isEmpty, !isResolving else { return }
        isResolving = true
        defer { isResolving = false }
        guard let item = await ITunesProvider.musicVideo(id: id) else { return }
        try? await MusicBackend.shared.player.play(item, queue: [item])
    }
}

struct ApplePageCard: Sendable, Hashable, Codable {
    var title: String
    var subtitle: String?
    var artworkURL: URL?
    var url: URL?
    var isExplicit: Bool = false
    var storeID: String? = nil
}

struct ApplePageShelf: Sendable, Hashable, Codable {
    var heading: String
    var cards: [ApplePageCard]
}

struct AppleArtistPage: Sendable, Codable {
    var bannerURL: URL? = nil
    var shelves: [ApplePageShelf] = []
    var topSongOrder: [String] = []
    var bio: String? = nil
    var genres: [String] = []
    var bornDate: String? = nil
    var origin: String? = nil
    /// Square motion header (`motionArtistSquare1x1` HLS) + poster, when the
    /// artist has one. Plain mvod HLS — no auth, AVPlayer plays it direct.
    var headerVideoURL: URL? = nil
    var headerVideoPoster: URL? = nil
    var backdropURL: URL? = nil
    var artistLogoTemplate: URL? = nil
    var artistLogoHeight: Int? = nil

    func cards(for heading: String) -> [ApplePageCard] {
        shelves.first { $0.heading.lowercased() == heading.lowercased() }?.cards ?? []
    }

    var bornFacts: (born: String?, from: String?) {
        if bornDate != nil || origin != nil { return (bornDate, origin) }
        guard let bio else { return (nil, nil) }
        let bornLine = #/^Born\s+[^.;]+?\s+in\s+(\p{Lu}[^,;.]*?(?:,\s+\p{Lu}[^,;.]*?)*)\s+in\s+(\d{4})/#
        guard let match = bio.firstMatch(of: bornLine) else { return (nil, nil) }
        return (String(match.2), String(match.1))
    }
}

enum AppleArtistPageFetch {
    static func kept(old: AppleArtistPage?, new: AppleArtistPage, scraped: Bool) -> AppleArtistPage? {
        scraped || old == nil ? new : old
    }

    static func html(artistID: String) async -> String? {
        guard let html = await ModuleRegistry.shared.webPage("\(AppleStorefront.code)/artist/x/\(artistID)?uo=4"),
              html.count > 50_000 else { return nil }
        return html
    }

    static func fetch(artistID: String, artistName: String) async -> (page: AppleArtistPage, scraped: Bool) {
        #if DEBUG
        let t0 = CFAbsoluteTimeGetCurrent()
        defer { TouchLog.log("artist page fetch total \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms") }
        #endif
        async let html = html(artistID: artistID)
        async let moduleBio = ModuleRegistry.shared.artistBio(artistName)
        async let facts = AppleSearchSuggestions.shared.artistFacts(artistID: artistID)
        var page = AppleArtistPage()
        guard let html = await html else {
            page.bio = await moduleBio
            let artistFacts = await facts
            page.bornDate = artistFacts.born
            page.origin = artistFacts.from
            return (page, false)
        }
        if let banner = AppleSearchRanking.ogImage(in: html) { page.bannerURL = URL(string: banner) }
        page.backdropURL = headerBackdrop(html) ?? page.bannerURL
        page.shelves = parseShelves(html)
        page.topSongOrder = parseTopSongs(html)
        page.headerVideoURL = motionVideoURL(html, key: "motionArtistSquare1x1")
        page.headerVideoPoster = motionPoster(html, key: "motionArtistSquare1x1")
        let logo = parseArtistLogo(html)
        page.artistLogoTemplate = logo.template
        page.artistLogoHeight = logo.height
        let appleBio = parseBio(html)
        if let appleBio {
            page.bio = appleBio
        } else {
            page.bio = await moduleBio
        }
        page.genres = parseGenres(html)
        let artistFacts = await facts
        page.bornDate = artistFacts.born
        page.origin = artistFacts.from
        return (page, true)
    }

    /// `"motionArtistSquare1x1":{... "video":"<m3u8>"}` — the header's own
    /// HLS stream, same URL the site's ambient player uses. No auth.
    static func motionVideoURL(_ html: String, key: String) -> URL? {
        guard let k = html.range(of: "\"\(key)\"") else { return nil }
        let seg = String(html[k.upperBound...].prefix(3000))
        guard let v = seg.range(of: "\"video\":\"") else { return nil }
        let rest = seg[v.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        return URL(string: String(rest[..<end]))
    }

    static func motionPoster(_ html: String, key: String) -> URL? {
        guard let k = html.range(of: "\"\(key)\"") else { return nil }
        let seg = String(html[k.upperBound...].prefix(3000))
        guard let u = seg.range(of: "\"url\":\"https://") else { return nil }
        let rest = String(seg[u.upperBound...].prefix(400))
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        return SearchHTTP.filled("https://" + String(rest[..<end]), width: 1080, height: 1080)
    }

    /// The artist page's own backdrop, read out of the SSR payload
    /// (`serialized-server-data`) rather than off the markup: the header item's
    /// `wideArtwork` (the panoramic hero Apple shoots for big artists —
    /// 4320×2160 measured on Drake, Lil Uzi Vert and The Weeknd) or
    /// `colorBackdropArtwork` (the square artist image when there is no wide
    /// one).
    ///
    /// Templates are Apple's `{w}x{h}{c}.{f}` slots; `bb` fits the source's own
    /// aspect, so a 2:1 hero filled to 1600x800 is cropped, never squashed. Nil
    /// pieces stay nil — an artist without a wide shot keeps the square banner.
    static func headerBackdrop(_ html: String) -> URL? {
        for data in AppleSearchRanking.pageData(in: html) {
            guard let sections = data["sections"] as? [[String: Any]] else { continue }
            for section in sections
            where (section["id"] as? String)?.contains("ArtistDetailHeader") == true {
                guard let item = (section["items"] as? [[String: Any]])?.first else { continue }
                let wide = filled(item["wideArtwork"], width: 1600, height: 800)
                let square = filled(item["colorBackdropArtwork"], width: 1200, height: 1200)
                    ?? filled(item["artwork"], width: 1200, height: 1200)
                return wide ?? square
            }
        }
        return nil
    }

    static func filled(_ raw: Any?, width: Int, height: Int) -> URL? {
        guard let dictionary = (raw as? [String: Any])?["dictionary"] as? [String: Any],
              let template = dictionary["url"] as? String else { return nil }
        return SearchHTTP.filled(template, width: width, height: height)
    }

    static func parseArtistLogo(_ html: String) -> (template: URL?, height: Int?) {
        guard let k = html.range(of: "\"artistLogo\":") else { return (nil, nil) }
        let seg = String(html[k.upperBound...].prefix(2000))
        guard let u = seg.range(of: "\"url\":\"https://") else { return (nil, nil) }
        let rest = String(seg[u.upperBound...].prefix(500))
        guard let end = rest.firstIndex(of: "\"") else { return (nil, nil) }
        let template = URL(string: "https://" + rest[..<end])
        var height: Int?
        if let h = seg.range(of: "\"height\":") {
            let digits = seg[h.upperBound...].prefix(while: { $0.isNumber })
            if let n = Int(digits) { height = n }
        }
        return (template, height)
    }

    static func parseBio(_ html: String) -> String? {
        guard let b = html.range(of: "\"bio\":\"") else { return nil }
        var rest = String(html[b.upperBound...].prefix(20000))
        var out = ""
        var i = rest.startIndex
        while i < rest.endIndex {
            if rest[i] == "\\" {
                let n = rest.index(after: i)
                if n < rest.endIndex {
                    switch rest[n] {
                    case "\"": out.append("\"")
                    case "n": out.append("\n")
                    case "r": break
                    case "t": out.append("\t")
                    case "u":
                        let hex = rest[rest.index(after: n)...].prefix(4)
                        if hex.count == 4, let code = UInt32(hex, radix: 16), let scalar = Unicode.Scalar(code) {
                            out.append(Character(scalar))
                            i = rest.index(n, offsetBy: 5)
                            continue
                        }
                        out.append("u")
                    default: out.append(rest[n])
                    }
                    i = rest.index(after: n)
                    continue
                }
            }
            if rest[i] == "\"" { break }
            out.append(rest[i])
            i = rest.index(after: i)
        }
        out = out.replacingOccurrences(of: "\\n", with: "\n")
            .replacingOccurrences(of: "<br>", with: "\n\n")
        let clean = out.trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.isEmpty ? nil : clean
    }

    static func parseGenres(_ html: String) -> [String] {
        guard let g = html.range(of: "\"genre\":[") else { return [] }
        let rest = String(html[g.upperBound...].prefix(300))
        guard let end = rest.firstIndex(of: "]") else { return [] }
        return String(rest[..<end]).split(separator: ",").compactMap { token in
            let t = token.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "\"")))
            return t.isEmpty ? nil : t
        }
    }

    static func headings(in html: String) -> [(pos: Int, end: Int, name: String)] {
        var out: [(Int, Int, String)] = []
        var i = html.startIndex
        while let h = html.range(of: "<h2", range: i..<html.endIndex),
              let close = html.range(of: "</h2>", range: h.lowerBound..<html.endIndex),
              let tagEnd = html.range(of: ">", range: h.lowerBound..<close.lowerBound) {
            let inner = String(html[tagEnd.upperBound..<close.lowerBound])
            let name = HTMLText.plain(inner)
            if !name.isEmpty {
                out.append((html.distance(from: html.startIndex, to: h.lowerBound),
                            html.distance(from: html.startIndex, to: close.upperBound), name))
            }
            i = close.upperBound
        }
        return out
    }

    static func parseShelves(_ html: String) -> [ApplePageShelf] {
        let heads = headings(in: html)
        var out: [ApplePageShelf] = []
        for (n, h) in heads.enumerated() {
            let l = h.name.lowercased()
            if l.contains("africa") || l.contains("asia pacific") || l.contains("europe")
                || l.contains("latin america") || l.contains("united states") { continue }
            if h.name.count > 40 { continue }
            let segStart = html.index(html.startIndex, offsetBy: h.end)
            let segEnd: String.Index
            if n + 1 < heads.count {
                segEnd = html.index(html.startIndex, offsetBy: heads[n + 1].pos)
            } else { segEnd = html.endIndex }
            let seg = String(html[segStart..<segEnd])
            if l == "top songs" { continue }
            let cards = parseCards(seg)
            if !cards.isEmpty { out.append(ApplePageShelf(heading: h.name, cards: cards)) }
        }
        return out
    }

    static func topSongsSegment(_ html: String) -> String {
        let heads = headings(in: html)
        guard let n = heads.firstIndex(where: { $0.name.lowercased() == "top songs" }) else { return html }
        let start = html.index(html.startIndex, offsetBy: heads[n].end)
        let end = n + 1 < heads.count ? html.index(html.startIndex, offsetBy: heads[n + 1].pos) : html.endIndex
        return String(html[start..<end])
    }

    static func parseTopSongs(_ page: String) -> [String] {
        let html = topSongsSegment(page)
        var out: [String] = []
        var i = html.startIndex
        while let a = html.range(of: "<a", range: i..<html.endIndex) {
            guard let tagEnd = html.range(of: ">", range: a.lowerBound..<html.endIndex) else { break }
            let tag = String(html[a.lowerBound..<tagEnd.upperBound])
            guard tag.contains("music.apple.com"), tag.contains("?i="),
                  let hrefStart = tag.range(of: "href=\"") else {
                i = tagEnd.upperBound
                continue
            }
            let hrefRest = tag[hrefStart.upperBound...]
            guard hrefRest.contains("music.apple.com") else { i = tagEnd.upperBound; continue }
            guard let close = html.range(of: "</a>", range: tagEnd.upperBound..<html.endIndex) else { break }
            let title = HTMLText.plain(String(html[tagEnd.upperBound..<close.lowerBound]))
            if !title.isEmpty, title.count < 120, !out.contains(title) { out.append(title) }
            i = close.upperBound
            if out.count >= 12 { break }
        }
        return out
    }

    static func parseCards(_ seg: String) -> [ApplePageCard] {
        var out: [ApplePageCard] = []
        var seen = Set<String>()
        let starts = cardStarts(in: seg)
        var i = seg.startIndex
        while let a = seg.range(of: "<a", range: i..<seg.endIndex) {
            guard let tagEnd = seg.range(of: ">", range: a.lowerBound..<seg.endIndex) else { break }
            let tag = String(seg[a.lowerBound..<tagEnd.upperBound])
            guard let hrefRange = tag.range(of: "href=\"https://music.apple.com") else {
                i = tagEnd.upperBound
                continue
            }
            let hrefRest = tag[hrefRange.upperBound...]
            guard let hrefEnd = hrefRest.firstIndex(of: "\"") else { i = tagEnd.upperBound; continue }
            let href = "https://music.apple.com" + String(hrefRest[..<hrefEnd])
            guard href.contains("/album/") || href.contains("/playlist/")
                || href.contains("/artist/") || href.contains("/music-video/") else {
                i = tagEnd.upperBound
                continue
            }
            if seen.contains(href) { i = tagEnd.upperBound; continue }
            guard let close = seg.range(of: "</a>", range: tagEnd.upperBound..<seg.endIndex) else { break }
            var title = HTMLText.plain(String(seg[tagEnd.upperBound..<close.lowerBound]))
            let linkEnd = close.upperBound
            let slice = cardSlice(at: a.lowerBound, starts: starts, in: seg)
            if title.isEmpty {
                let ahead = slice.endIndex > linkEnd ? String(seg[linkEnd..<slice.endIndex]) : ""
                if let t = firstMatch(ahead, start: "product-lockup__title", end: "</").map(HTMLText.plain),
                   !t.isEmpty { title = t }
                else if let t = firstMatch(ahead, start: "vertical-video-title", end: "</a>").map(HTMLText.plain),
                        !t.isEmpty { title = t }
            }
            if title.isEmpty || title == "Previous Page" || title == "Next Page" || title.count > 140 {
                i = linkEnd
                continue
            }
            seen.insert(href)
            let window = String(slice)
            let card = String(seg[a.lowerBound..<linkEnd])
            out.append(ApplePageCard(
                title: title,
                subtitle: subtitle(near: window),
                artworkURL: artwork(near: card) ?? artwork(near: window),
                url: URL(string: href),
                isExplicit: window.contains("explicit-badge") || window.lowercased().contains("aria-label=\"explicit"),
                storeID: storeID(from: href)
            ))
            i = linkEnd
        }
        return out
    }

    static func cardStarts(in seg: String) -> [String.Index] {
        let items = seg.ranges(of: #/<li class="(?:shelf-grid__list-item|grid-item)[ "]/#).map(\.lowerBound)
        return items.isEmpty ? seg.ranges(of: "<a ").map(\.lowerBound) : items
    }

    static func cardSlice(at index: String.Index, starts: [String.Index], in seg: String) -> Substring {
        let from = starts.last { $0 <= index } ?? seg.startIndex
        let to = starts.first { $0 > index } ?? seg.endIndex
        return seg[from..<to]
    }

    static func storeID(from href: String) -> String? {
        if let q = href.range(of: "?i=") {
            let tail = href[q.upperBound...].prefix(while: { $0.isNumber })
            if !tail.isEmpty { return String(tail) }
        }
        let parts = href.split(separator: "/")
        if let last = parts.last?.split(separator: "?").first {
            if last.hasPrefix("pl.") { return String(last) }
            if last.allSatisfy({ $0.isNumber }) { return String(last) }
        }
        return nil
    }

    static func artwork(near window: String) -> URL? {
        guard let s = window.range(of: "srcset=\"https://") else { return nil }
        let rest = window[s.upperBound...]
        let url = "https://" + rest.prefix(while: { $0 != " " && $0 != "\"" })
        return SearchHTTP.artworkSized(url, to: 1400)
    }

    static func subtitle(near window: String) -> String? {
        if let t = firstMatch(window, start: "product-lockup__subtitle", end: "</").map(HTMLText.plain),
           !t.isEmpty {
            return t
        }
        if let t = firstMatch(window, start: "vertical-video-subtitle", end: "</p>").map(HTMLText.plain),
           !t.isEmpty {
            return t
        }
        return nil
    }

    static func firstMatch(_ s: String, start: String, end: String) -> String? {
        guard let a = s.range(of: start) else { return nil }
        guard let b = s.range(of: end, range: a.upperBound..<s.endIndex) else { return nil }
        let seg = String(s[a.upperBound..<b.lowerBound])
        guard let gt = seg.firstIndex(of: ">") else { return seg }
        return String(seg[seg.index(after: gt)...])
    }
}

fileprivate extension Dictionary where Key == String, Value == Any {
    func string(_ key: String) -> String? {
        if let text = self[key] as? String, !text.isEmpty { return text }
        return nil
    }

    func int(_ key: String) -> Int? {
        if let number = self[key] as? Int { return number }
        if let number = self[key] as? Double { return Int(number) }
        if let text = self[key] as? String { return Int(text) }
        return nil
    }
}
