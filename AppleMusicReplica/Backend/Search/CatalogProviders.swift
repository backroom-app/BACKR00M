import Foundation

/// Apple's long-lived public search API. No key, no account, ~20 req/min.
/// Rows carry a public 30-second preview (`previewUrl`), so every result is
/// playable even with zero modules installed.
struct ITunesProvider: SearchProvider {
    let id = SearchProviderID.itunes

    func search(_ query: String, limit: Int) async throws -> [MediaItem] {
        var components = URLComponents(string: "https://itunes.apple.com/search")!
        components.queryItems = [
            URLQueryItem(name: "term", value: query),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: String(max(1, min(limit, 50)))),
        ]
        guard let url = components.url else { throw SearchError.malformed("query") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let results = root["results"] as? [[String: Any]] else {
            throw SearchError.malformed("itunes results")
        }

        return results.compactMap(Self.item(from:))
    }

    static func item(from entry: [String: Any]) -> MediaItem? {
        guard let trackID = entry.int("trackId"),
              let title = entry.string("trackName"),
              let preview = entry.string("previewUrl"),
              let streamURL = URL(string: preview) else { return nil }

        let artwork = SearchHTTP.upsizedArtwork(
            entry.string("artworkUrl100"),
            scaleUpFrom: "100x100",
            to: "1400x1400"
        )

        // NOTE: iTunes payloads carry no ISRC (verified live) — those rows
        // resolve it via the Deezer fallback in LyricsService.
        return MediaItem.catalog(
            provider: .itunes,
            trackID: String(trackID),
            title: title,
            artist: MediaItem.artistOrUnknown(entry.string("artistName")),
            album: entry.string("collectionName"),
            duration: entry.int("trackTimeMillis").map { TimeInterval($0) / 1000 },
            artworkURL: artwork,
            streamURL: streamURL,
            genre: entry.string("primaryGenreName"),
            year: entry.string("releaseDate").flatMap { Int($0.prefix(4)) }
        )
    }

    func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum] {
        var components = URLComponents(string: "https://itunes.apple.com/search")!
        components.queryItems = [
            URLQueryItem(name: "term", value: query),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "album"),
            URLQueryItem(name: "limit", value: String(max(1, min(limit, 25)))),
        ]
        guard let url = components.url else { throw SearchError.malformed("query") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let results = root["results"] as? [[String: Any]] else {
            throw SearchError.malformed("itunes albums")
        }

        return results.compactMap { entry in
            guard let albumID = entry.int("collectionId"),
                  let title = entry.string("collectionName") else { return nil }
            return OnlineAlbum(
                provider: id,
                albumID: String(albumID),
                title: title,
                artistName: MediaItem.artistOrUnknown(entry.string("artistName")),
                artworkURL: SearchHTTP.upsizedArtwork(entry.string("artworkUrl100"),
                                                      scaleUpFrom: "100x100", to: "1400x1400"),
                trackCount: entry.int("trackCount"),
                year: entry.string("releaseDate").flatMap { Int($0.prefix(4)) },
                isExplicit: entry.string("collectionExplicitness") == "explicit",
                collectionType: entry.string("collectionType")
            )
        }
    }

    /// `lookup` with `entity=song` answers with the collection itself first,
    /// then its tracks, so the collection entry is filtered out and
    /// `wrapperType` is what distinguishes them.
    func albumTracks(_ album: OnlineAlbum) async throws -> [MediaItem] {
        var components = URLComponents(string: "https://itunes.apple.com/lookup")!
        components.queryItems = [
            URLQueryItem(name: "id", value: album.albumID),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: "200"),
        ]
        guard let url = components.url else { throw SearchError.malformed("album id") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let results = root["results"] as? [[String: Any]] else {
            throw SearchError.malformed("itunes lookup")
        }

        return results.compactMap { entry in
            guard entry.string("wrapperType") == "track",
                  let trackID = entry.int("trackId"),
                  let title = entry.string("trackName"),
                  let preview = entry.string("previewUrl"),
                  let streamURL = URL(string: preview) else { return nil }

            var item = MediaItem.catalog(
                provider: id,
                trackID: String(trackID),
                title: title,
                artist: entry.string("artistName") ?? album.artistName,
                album: entry.string("collectionName") ?? album.title,
                duration: entry.int("trackTimeMillis").map { TimeInterval($0) / 1000 },
                artworkURL: SearchHTTP.upsizedArtwork(entry.string("artworkUrl100"),
                                                      scaleUpFrom: "100x100", to: "1400x1400")
                    ?? album.artworkURL,
                streamURL: streamURL,
                genre: entry.string("primaryGenreName"),
                year: entry.string("releaseDate").flatMap { Int($0.prefix(4)) }
            )
            item.discNumber = entry.int("discNumber")
            item.trackNumber = entry.int("trackNumber")
            return item
        }
    }

    func artistSongs(_ artistID: String) async throws -> [MediaItem] {
        var components = URLComponents(string: "https://itunes.apple.com/lookup")!
        components.queryItems = [
            URLQueryItem(name: "id", value: artistID),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: "15"),
        ]
        guard let url = components.url else { throw SearchError.malformed("artist id") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let results = root["results"] as? [[String: Any]] else {
            throw SearchError.malformed("itunes artist songs")
        }

        // First entry is the artist wrapper; the rest are top songs in order.
        return results.compactMap { entry in
            guard entry.string("wrapperType") == "track",
                  let trackID = entry.int("trackId"),
                  let title = entry.string("trackName"),
                  let preview = entry.string("previewUrl"),
                  let streamURL = URL(string: preview) else { return nil }
            var item = MediaItem.catalog(
                provider: id,
                trackID: String(trackID),
                title: title,
                artist: MediaItem.artistOrUnknown(entry.string("artistName")),
                album: entry.string("collectionName"),
                duration: entry.int("trackTimeMillis").map { TimeInterval($0) / 1000 },
                artworkURL: SearchHTTP.upsizedArtwork(entry.string("artworkUrl100"),
                                                      scaleUpFrom: "100x100", to: "1400x1400"),
                streamURL: streamURL,
                genre: entry.string("primaryGenreName"),
                year: entry.string("releaseDate").flatMap { Int($0.prefix(4)) }
            )
            item.trackNumber = entry.int("trackNumber")
            item.isExplicit = entry.string("trackExplicitness") == "explicit"
            return item
        }
    }

    func artistAlbums(_ artistID: String) async throws -> [OnlineAlbum] {        var components = URLComponents(string: "https://itunes.apple.com/lookup")!
        components.queryItems = [
            URLQueryItem(name: "id", value: artistID),
            URLQueryItem(name: "entity", value: "album"),
            URLQueryItem(name: "limit", value: "25"),
        ]
        guard let url = components.url else { throw SearchError.malformed("artist id") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let results = root["results"] as? [[String: Any]] else {
            throw SearchError.malformed("itunes artist albums")
        }

        return results.compactMap { entry in
            guard entry.string("wrapperType") == "collection",
                  let albumID = entry.int("collectionId"),
                  let title = entry.string("collectionName") else { return nil }
            return OnlineAlbum(
                provider: id,
                albumID: String(albumID),
                title: title,
                artistName: MediaItem.artistOrUnknown(entry.string("artistName")),
                artworkURL: SearchHTTP.upsizedArtwork(entry.string("artworkUrl100"),
                                                      scaleUpFrom: "100x100", to: "1400x1400"),
                trackCount: entry.int("trackCount"),
                year: entry.string("releaseDate").flatMap { Int($0.prefix(4)) },
                isExplicit: entry.string("collectionExplicitness") == "explicit",
                collectionType: entry.string("collectionType")
            )
        }
    }

    static func musicVideo(id: String) async -> MediaItem? {
        var components = URLComponents(string: "https://itunes.apple.com/lookup")!
        components.queryItems = [
            URLQueryItem(name: "id", value: id),
            URLQueryItem(name: "entity", value: "musicVideo"),
        ]
        guard let url = components.url,
              let payload = try? await SearchHTTP.jsonObject(url),
              let root = payload as? [String: Any],
              let results = root["results"] as? [[String: Any]] else { return nil }
        return results.compactMap(Self.item(from:)).first
    }

    func artistVideos(_ artistID: String) async throws -> [OnlineVideo] {
        var components = URLComponents(string: "https://itunes.apple.com/lookup")!
        components.queryItems = [
            URLQueryItem(name: "id", value: artistID),
            URLQueryItem(name: "entity", value: "musicVideo"),
            URLQueryItem(name: "limit", value: "10"),
        ]
        guard let url = components.url else { throw SearchError.malformed("artist id") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let results = root["results"] as? [[String: Any]] else {
            throw SearchError.malformed("itunes artist videos")
        }

        return results.compactMap { entry in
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
                artworkURL: SearchHTTP.upsizedArtwork(entry.string("artworkUrl100"),
                                                      scaleUpFrom: "100x100", to: "1400x1400"),
                year: entry.string("releaseDate").flatMap { Int($0.prefix(4)) },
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
    var backdropTintHex: String? = nil
    var backdropTextHex: String? = nil
    var artistLogoTemplate: URL? = nil
    var artistLogoHeight: Int? = nil

    func cards(for heading: String) -> [ApplePageCard] {
        shelves.first { $0.heading.lowercased() == heading.lowercased() }?.cards ?? []
    }

    var bornFacts: (born: String?, from: String?) {
        if bornDate != nil || origin != nil { return (bornDate, origin) }
        guard let bio else { return (nil, nil) }
        let pattern = "Born\\s+(.+?)\\s+in\\s+(.+?)\\s+in\\s+(\\d{4})"
        guard let r = bio.range(of: pattern, options: .regularExpression) else { return (nil, nil) }
        let m = String(bio[r])
        let parts = m.components(separatedBy: " in ")
        guard parts.count == 3, let year = parts[2].split(separator: " ").first else { return (nil, nil) }
        return (String(year), parts[1])
    }
}

enum AppleArtistPageFetch {
    static let safariUA =
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"

    static func html(artistID: String) async -> String? {
        guard let html = await ModuleRegistry.shared.webPage("us/artist/x/\(artistID)?uo=4"),
              html.count > 50_000 else { return nil }
        return html
    }

    static func fetch(artistID: String, artistName: String) async -> AppleArtistPage {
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
            return page
        }
        if let range = html.range(of: "property=\"og:image\" content=\"") {
            let rest = html[range.upperBound...]
            if let end = rest.firstIndex(of: "\"") {
                page.bannerURL = URL(string: String(rest[..<end]))
            }
        }
        let backdrop = headerBackdrop(html)
        page.backdropURL = backdrop.image ?? page.bannerURL
        page.backdropTintHex = backdrop.tint
        page.backdropTextHex = backdrop.text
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
        return page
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
        var template = "https://" + String(rest[..<end])
        template = template.replacingOccurrences(of: "{w}x{h}{c}.{f}", with: "1080x1080bb.jpg")
        return URL(string: template)
    }

    /// The artist page's own backdrop, read out of the SSR payload
    /// (`serialized-server-data`) rather than off the markup: the header item's
    /// `wideArtwork` (the panoramic hero Apple shoots for big artists —
    /// 4320×2160 measured on Drake, Lil Uzi Vert and The Weeknd) or
    /// `colorBackdropArtwork` (the square artist image when there is no wide
    /// one), plus the `bgColor` / `textColor1` Apple paints them with.
    ///
    /// Templates are Apple's `{w}x{h}{c}.{f}` slots; `bb` fits the source's own
    /// aspect, so a 2:1 hero filled to 1600x800 is cropped, never squashed. Nil
    /// pieces stay nil — an artist without a wide shot keeps the square banner.
    static func headerBackdrop(_ html: String) -> (image: URL?, tint: String?, text: String?) {
        guard let json = AppleSearchRanking.payload(in: html),
              let root = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let pages = root["data"] as? [[String: Any]] else { return (nil, nil, nil) }
        for page in pages {
            guard let data = page["data"] as? [String: Any],
                  let sections = data["sections"] as? [[String: Any]] else { continue }
            for section in sections
            where (section["id"] as? String)?.contains("ArtistDetailHeader") == true {
                guard let item = (section["items"] as? [[String: Any]])?.first else { continue }
                let wide = filled(item["wideArtwork"], size: "1600x800bb.jpg")
                let square = filled(item["colorBackdropArtwork"] ?? item["artwork"],
                                    size: "1200x1200bb.jpg")
                let colors = palette(item["colorBackdropArtwork"]
                                     ?? item["artwork"]
                                     ?? item["wideArtwork"])
                return (wide ?? square, colors.bg, colors.text)
            }
        }
        return (nil, nil, nil)
    }

    static func filled(_ raw: Any?, size: String) -> URL? {
        guard let dictionary = (raw as? [String: Any])?["dictionary"] as? [String: Any],
              let template = dictionary["url"] as? String else { return nil }
        let decoded = template.removingPercentEncoding ?? template
        return URL(string: decoded.replacingOccurrences(of: "{w}x{h}{c}.{f}", with: size))
    }

    static func palette(_ raw: Any?) -> (bg: String?, text: String?) {
        guard let dictionary = (raw as? [String: Any])?["dictionary"] as? [String: Any] else {
            return (nil, nil)
        }
        return (dictionary["bgColor"] as? String, dictionary["textColor1"] as? String)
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
                    case "<": out.append("<")
                    case ">": out.append(">")
                    case "\\": out.append("\\")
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
            let name = stripTags(inner).replacingOccurrences(of: "&amp;", with: "&").trimmingCharacters(in: .whitespacesAndNewlines)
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

    static func parseTopSongs(_ html: String) -> [String] {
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
            let title = stripTags(String(html[tagEnd.upperBound..<close.lowerBound]))
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !title.isEmpty, title.count < 120, !out.contains(title) { out.append(title) }
            i = close.upperBound
            if out.count >= 12 { break }
        }
        return out
    }

    static func parseCards(_ seg: String) -> [ApplePageCard] {
        var out: [ApplePageCard] = []
        var seen = Set<String>()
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
            var title = stripTags(String(seg[tagEnd.upperBound..<close.lowerBound]))
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let linkEnd = close.upperBound
            if title.isEmpty {
                let ahead = String(seg[linkEnd..<seg.index(linkEnd, offsetBy: min(3000, seg.distance(from: linkEnd, to: seg.endIndex)))])
                if let t = firstMatch(ahead, start: "product-lockup__title", end: "</"),
                   !t.isEmpty { title = t }
                else if let t = firstMatch(ahead, start: "vertical-video-title", end: "</a>"),
                          !stripTags(t).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    title = stripTags(t).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
            if title.isEmpty || title == "Previous Page" || title == "Next Page" || title.count > 140 {
                i = linkEnd
                continue
            }
            seen.insert(href)
            let lo = seg.index(a.lowerBound, offsetBy: -min(4000, seg.distance(from: seg.startIndex, to: a.lowerBound)))
            let hi = seg.index(linkEnd, offsetBy: min(6000, seg.distance(from: linkEnd, to: seg.endIndex)))
            let window = String(seg[lo..<hi])
            let card = String(seg[a.lowerBound..<linkEnd])
            let forwardWindow = String(seg[a.lowerBound..<hi])
            out.append(ApplePageCard(
                title: title,
                subtitle: subtitle(near: forwardWindow),
                artworkURL: artwork(near: card) ?? artwork(near: window),
                url: URL(string: href),
                isExplicit: window.contains("explicit-badge") || window.lowercased().contains("aria-label=\"explicit"),
                storeID: storeID(from: href)
            ))
            i = linkEnd
        }
        return out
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
        if let t = firstMatch(window, start: "product-lockup__subtitle", end: "</"),
           !stripTags(t).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return stripTags(t).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let t = firstMatch(window, start: "vertical-video-subtitle", end: "</p>") {
            let clean = stripTags(t).trimmingCharacters(in: .whitespacesAndNewlines)
            if !clean.isEmpty { return clean }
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

    static func stripTags(_ s: String) -> String {
        var out = s
        while let a = out.firstIndex(of: "<"), let b = out[a...].firstIndex(of: ">") {
            out.removeSubrange(a...b)
        }
        return out
    }
}

extension Dictionary where Key == String, Value == Any {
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

    func double(_ key: String) -> Double? {
        if let number = self[key] as? Double { return number }
        if let number = self[key] as? Int { return Double(number) }
        if let text = self[key] as? String { return Double(text) }
        return nil
    }
}
