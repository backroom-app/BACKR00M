import Foundation

// The three native catalog providers. Each one is a self-contained file that
// talks to a published public API with no key and no account, which is what
// makes the Search tab survive the death of any single community endpoint.

// MARK: - Apple Music catalog (iTunes Search API)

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

    /// One API entry → one playable row. Shared with `AppleStoreLookup` so both
    /// Apple surfaces produce identical rows, including the rule that a song
    /// with no preview is not a result at all.
    static func item(from entry: [String: Any]) -> MediaItem? {
        guard let trackID = entry.int("trackId"),
              let title = entry.string("trackName"),
              // No preview = nothing to play; drop it rather than show a
              // dead row. Apple leaves these on unavailable releases.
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
            // Disc/track numbers make the album screen number its rows the way
            // the release does, including disc headers on multi-disc sets.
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

    /// One music video by store id, ready to play.
    ///
    /// Apple's public lookup answers a music-video id with the **whole video**,
    /// not a preview: `kind: music-video`, `previewUrl` on
    /// `video-ssl.itunes.apple.com` as an m4v (1920w h264lc — measured 124 s on
    /// `EVIL J0RDAN` and 174 s on `4 Tspoon`, where a song's preview is 30 s).
    /// That makes a video row playable exactly like a song row, which is what
    /// lets the app play videos in its own player instead of handing the user
    /// to the Music app. `MediaItem.isMusicVideo` reads the host off the row.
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
        // `item(from:)` already enforces the app's rule that a row with nothing
        // to play is not a row at all, which for a video means no m4v → nil.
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

/// Tapping a music video card plays it **in this app**.
///
/// The card used to be a `Link`, so a tap threw the user out to Apple Music.
/// Apple's lookup serves the whole video (see `ITunesProvider.musicVideo(id:)`),
/// so instead the id is resolved and handed to the ordinary player — whose
/// now-playing art slot draws the frames, letterboxed on black.
enum MusicVideoPlayer {
    /// A card has no spinner, so a second tap while the first is still resolving
    /// must not queue a second lookup.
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

/// Artist header art straight from Apple: the artist page's `og:image` is a
/// 1200×630 banner from Apple's own artist-images bucket — the same picture
/// the Music app headers with. No API, no token: the same Safari-UA page
/// fetch the search ranking already uses. Falls back to nil (callers keep
/// the catalog thumb) when the page has none, e.g. Ye's blank identity.
///
/// NOTE: the app's *video* headers (Uzi's motion banner) never appear in this
/// HTML — they stream through Apple's private API after launch. The still is
/// all any key-free source carries.
enum AppleArtistArtwork {
    static func bannerURL(artistID: String) async -> URL? {
        guard let html = await AppleArtistPageFetch.html(artistID: artistID) else { return nil }
        guard let range = html.range(of: "property=\"og:image\" content=\"") else { return nil }
        let rest = html[range.upperBound...]
        guard let end = rest.firstIndex(of: "\"") else { return nil }
        return URL(string: String(rest[..<end]))
    }
}

/// One card scraped from an artist page shelf: album, playlist, video, or
/// artist. Taps resolve internally when the URL carries a store ID, else open
/// the Apple URL (playlists, videos, appears-on have no lookup API).
struct ApplePageCard: Sendable, Hashable {
    var title: String
    var subtitle: String?
    var artworkURL: URL?
    var url: URL?
    var isExplicit: Bool = false
    /// Trailing numeric path component (`/album/x/123`, `/artist/x/456`).
    var storeID: String? = nil
}

/// The parsed artist page: banner + shelves in page order + Top Songs order.
/// One fetch feeds nearly the whole artist screen (see OnlineArtistView).
struct AppleArtistPage: Sendable {
    var bannerURL: URL? = nil
    /// (heading, cards) in page order. Headings are the page's own:
    /// Latest Release, Top Songs*, Essential Albums, Albums, Music Videos,
    /// Artist Playlists, Singles & EPs, Appears On, More To Hear, Similar
    /// Artists. (*Top Songs titles are also in `topSongOrder`.)
    var shelves: [(heading: String, cards: [ApplePageCard])] = []
    /// Track titles in the page's Top Songs order (document order of `?i=`).
    var topSongOrder: [String] = []
    /// Apple's own editorial bio (`"bio"` in the page JSON-LD) — the same
    /// text the ⓘ popover shows. Genius only backs it up when missing.
    var bio: String? = nil
    /// Structured `"genre"` array from the page JSON-LD (e.g. Hip-Hop/Rap).
    var genres: [String] = []
    /// The ⓘ panel's own facts (amp-api `bornOrFormed` / `origin`), e.g.
    /// "July 31, 1994" / "US". Nil when the token pipeline came up empty.
    var bornDate: String? = nil
    var origin: String? = nil
    /// Square motion header (`motionArtistSquare1x1` HLS) + poster, when the
    /// artist has one. Plain mvod HLS — no auth, AVPlayer plays it direct.
    var headerVideoURL: URL? = nil
    var headerVideoPoster: URL? = nil
    /// The site's own **page backdrop**, straight off the artist header in the
    /// SSR payload: the panoramic hero image Apple paints behind the top of an
    /// artist page (`wideArtwork` — measured 4320×2160 on Drake, Lil Uzi Vert
    /// and The Weeknd, null on artists Apple has not shot wide), falling back to
    /// the square artist image. The view uses this as the page's background, so
    /// the app gets the backdrop the site shows instead of a black rectangle.
    var backdropURL: URL? = nil
    /// The colour Apple paints *under* that image — the header artwork's
    /// `bgColor` (Drake `fafafa`, Lil Uzi Vert `8e9599`, Playboi Carti
    /// `222222`). It is the page's base tone, and the reason a dark screenshot
    /// of a light-palette artist still reads as that artist.
    var backdropTintHex: String? = nil
    /// `textColor1` — the colour the site draws the artist's name in over that
    /// backdrop. Captured so the name and the backdrop can never disagree.
    var backdropTextHex: String? = nil
    /// The artist's own text logo, straight from the page's
    /// `artistLogo.dictionary` (verified live: Taylor Swift's page ships
    /// 4826×1264 with `cropStyle: "bb"`). Template URL — `{w}x{h}{c}.{f}`
    /// must be filled by the renderer (`1200x{h}bb.png`). Absent for most
    /// artists: Apple's logo program is for big names only, and absence
    /// means the plain-text name, never an invented substitute.
    var artistLogoTemplate: URL? = nil
    /// Declared pixel height of `artistLogoTemplate`'s full-res source.
    /// Drives the fill suffix: a 1200-wide crop of a 1264-tall source is
    /// `1200x314bb` (aspect preserved), not a guessed square.
    var artistLogoHeight: Int? = nil

    func cards(for heading: String) -> [ApplePageCard] {
        shelves.first { $0.heading.lowercased() == heading.lowercased() }?.cards ?? []
    }

    /// Born/From fact rows. The ⓘ panel's structured values first (amp-api
    /// `bornOrFormed` / `origin`); the "Born <name> in <place> in <year>" bio
    /// opener stays as the fallback for artists the token pipeline missed.
    /// Nil pieces stay out of the footer rather than invented.
    var bornFacts: (born: String?, from: String?) {
        if bornDate != nil || origin != nil { return (bornDate, origin) }
        guard let bio else { return (nil, nil) }
        let pattern = "Born\\s+(.+?)\\s+in\\s+(.+?)\\s+in\\s+(\\d{4})"
        guard let r = bio.range(of: pattern, options: .regularExpression) else { return (nil, nil) }
        let m = String(bio[r])
        // Re-split the matched opener for the pieces.
        let parts = m.components(separatedBy: " in ")
        guard parts.count == 3, let year = parts[2].split(separator: " ").first else { return (nil, nil) }
        return (String(year), parts[1])
    }
}

enum AppleArtistPageFetch {
    static let safariUA =
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"

    static func html(artistID: String) async -> String? {
        var components = URLComponents(string: "https://music.apple.com/us/artist/x/\(artistID)")!
        components.queryItems = [URLQueryItem(name: "uo", value: "4")]
        guard let url = components.url else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 12
        request.setValue(safariUA, forHTTPHeaderField: "User-Agent")
        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let html = String(data: data, encoding: .utf8),
              html.count > 50_000 else { return nil }
        return html
    }

    /// Fetch + parse + bio in one pass. Never throws — nil page means the
    /// caller falls back to iTunes-only data.
    static func fetch(artistID: String, artistName: String) async -> AppleArtistPage {
        async let html = html(artistID: artistID)
        async let geniusBio = GeniusBio.fetch(artistName: artistName)
        var page = AppleArtistPage()
        guard let html = await html else {
            page.bio = await geniusBio
            return page
        }
        if let range = html.range(of: "property=\"og:image\" content=\"") {
            let rest = html[range.upperBound...]
            if let end = rest.firstIndex(of: "\"") {
                page.bannerURL = URL(string: String(rest[..<end]))
            }
        }
        // The site's own backdrop rides in the SSR payload, next to the bio and
        // the logo: the header's panoramic image plus the colour beneath it.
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
        // ?? is an autoclosure — an async let can't be awaited inside it, so
        // branch instead. Genius only blocks the page when Apple has no bio.
        if let appleBio {
            page.bio = appleBio
        } else {
            page.bio = await geniusBio
        }
        page.genres = parseGenres(html)
        // The ⓘ facts ride on one amp-api call — Born/From only exist there,
        // the page HTML carries just the bio sentence.
        let facts = await AppleSearchSuggestions.shared.artistFacts(artistID: artistID)
        page.bornDate = facts.born
        page.origin = facts.from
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

    /// The motion variant's preview frame, `{w}x{h}{c}.{f}` filled square.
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
            // `…marker.ArtistDetailHeader-ArtistDetailHeader` — matched by the
            // section's own id, which carries the storefront and marker path.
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

    /// Fill one artwork's `{w}x{h}{c}.{f}` template. Percent-decoded first: a
    /// round trip through `URL(string:)` turns the braces into `%7B…%7D`, which
    /// would never match the literal slot the other fillers look for.
    static func filled(_ raw: Any?, size: String) -> URL? {
        guard let dictionary = (raw as? [String: Any])?["dictionary"] as? [String: Any],
              let template = dictionary["url"] as? String else { return nil }
        let decoded = template.removingPercentEncoding ?? template
        return URL(string: decoded.replacingOccurrences(of: "{w}x{h}{c}.{f}", with: size))
    }

    /// `bgColor` / `textColor1` off an artwork dictionary — hex without the `#`,
    /// exactly as Apple ships it.
    static func palette(_ raw: Any?) -> (bg: String?, text: String?) {
        guard let dictionary = (raw as? [String: Any])?["dictionary"] as? [String: Any] else {
            return (nil, nil)
        }
        return (dictionary["bgColor"] as? String, dictionary["textColor1"] as? String)
    }

    /// The artist's own text logo from the page JSON:
    /// `"artistLogo":{"dictionary":{"url":"https://is1-ssl.mzstatic.com/
    /// image/thumb/<asset>/{w}x{h}{c}.{f}","height":1264,...}}`. The
    /// renderer fills the template (`1200x{h}bb.png`), the same convention
    /// motionPoster uses for its `{w}x{h}{c}.{f}` fill. Only some artists
    /// carry the key (Apple's logo program) — absent means absent.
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

    /// `"bio":"..."` editorial text (`\u003Cbr>` separators) — the ⓘ copy.
    static func parseBio(_ html: String) -> String? {
        guard let b = html.range(of: "\"bio\":\"") else { return nil }
        var rest = String(html[b.upperBound...].prefix(20000))
        // JSON-escaped quotes end the value; find the closing `","` by scan.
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
        out = out.replacingOccurrences(of: "<br>", with: "\n\n")
        let clean = out.trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.isEmpty ? nil : clean
    }

    /// `"genre":["Hip-Hop/Rap"]` from the page JSON-LD.
    static func parseGenres(_ html: String) -> [String] {
        guard let g = html.range(of: "\"genre\":[") else { return [] }
        let rest = String(html[g.upperBound...].prefix(300))
        guard let end = rest.firstIndex(of: "]") else { return [] }
        return String(rest[..<end]).split(separator: ",").compactMap { token in
            let t = token.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "\"")))
            return t.isEmpty ? nil : t
        }
    }

    // MARK: - Parsing (string scans; class names rotate, hrefs don't)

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

    static func parseShelves(_ html: String) -> [(heading: String, cards: [ApplePageCard])] {
        let heads = headings(in: html)
        var out: [(String, [ApplePageCard])] = []
        for (n, h) in heads.enumerated() {
            let l = h.name.lowercased()
            // Footer locale links, not shelves.
            if l.contains("africa") || l.contains("asia pacific") || l.contains("europe")
                || l.contains("latin america") || l.contains("united states") { continue }
            if h.name.count > 40 { continue }
            let segStart = html.index(html.startIndex, offsetBy: h.end)
            let segEnd: String.Index
            if n + 1 < heads.count {
                segEnd = html.index(html.startIndex, offsetBy: heads[n + 1].pos)
            } else { segEnd = html.endIndex }
            let seg = String(html[segStart..<segEnd])
            if l == "top songs" { continue } // order-only shelf; see parseTopSongs
            let cards = parseCards(seg)
            if !cards.isEmpty { out.append((h.name, cards)) }
        }
        return out
    }

    /// `?i=` track links in document order — the page's Top Songs ranking.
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
            // Empty-text links (artwork anchors) carry the title nearby.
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
            // The card's own markup, for the shelves that put the art INSIDE
            // the anchor (Similar Artists: one <a> wrapping the avatar and the
            // name). Album/playlist cards keep the art in a *sibling* anchor
            // before the title, where the window below already lands on the
            // right image — so the card is preferred, the window the fallback.
            //
            // Without this, a rail whose art follows its anchor showed each
            // entry wearing the PREVIOUS one's face: the window reaches 4000
            // bytes back, and the first srcset in it is the card before this
            // one. (Two identical avatars, then one that matched the second —
            // exactly the reported bug.)
            let card = String(seg[a.lowerBound..<linkEnd])
            // Forward slice: THIS card through `hi`, with nothing before the
            // <a>. Subtitle lookups use this instead of `window`.
            //
            // Why: `window` reaches 4000 bytes BACK, across the previous
            // card, so a `product-lockup__subtitle` match there belongs to
            // that card. The reported "Whole Lotta Red says 2025" bug is
            // exactly this — a neighbouring release's year bled forward.
            // Artwork got that fix; the subtitle never did.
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
        // Playlists carry Apple's own non-numeric id (`pl.…`) as the last path
        // component — `/playlist/todays-hits/pl.f4d106…`. Rows key on it the
        // same way they key on a numeric album/artist id, and the two guards
        // that consume `storeID` both stay honest: `album(for:)` requires all
        // digits, so a playlist can never be mistaken for an album.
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
        // The markup names whichever size the SITE needed at that spot. The app
        // draws the same card as an album header / playlist cover / 322 pt
        // Essential, so the crop is rewritten to 1400 before anything fetches
        // it — see `SearchHTTP.artworkSized`.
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

/// Best-effort artist bio from Genius's unofficial browser-UA endpoints (the
/// same ones the lyrics-meaning study uses). No token. Nil on any miss.
enum GeniusBio {
    static let ua = "Mozilla/5.0 (iPhone; CPU iPhone OS 26_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148"

    static func fetch(artistName: String) async -> String? {
        guard let id = await artistID(for: artistName) else { return nil }
        guard let url = URL(string: "https://genius.com/api/artists/\(id)?text_format=plain") else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 10
        request.setValue(ua, forHTTPHeaderField: "User-Agent")
        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let response = json["response"] as? [String: Any],
              let artist = response["artist"] as? [String: Any],
              let desc = artist["description"] as? [String: Any],
              let plain = desc["plain"] as? String, !plain.isEmpty else { return nil }
        return plain
    }

    static func artistID(for name: String) async -> Int? {
        var components = URLComponents(string: "https://genius.com/api/search/multi")!
        components.queryItems = [URLQueryItem(name: "q", value: name),
                                 URLQueryItem(name: "per_page", value: "5")]
        guard let url = components.url else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = 10
        request.setValue(ua, forHTTPHeaderField: "User-Agent")
        guard let (data, _) = try? await URLSession.shared.data(for: request),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let response = json["response"] as? [String: Any],
              let sections = response["sections"] as? [[String: Any]] else { return nil }
        let target = name.lowercased()
        for section in sections {
            guard let hits = section["hits"] as? [[String: Any]] else { continue }
            for hit in hits {
                guard let result = hit["result"] as? [String: Any] else { continue }
                if let artist = result["primary_artist"] as? [String: Any],
                   let artistName = artist["name"] as? String,
                   let id = artist["id"] as? Int,
                   artistName.lowercased() == target { return id }
            }
        }
        // Fallback: first artist hit of any kind.
        for section in sections {
            guard let hits = section["hits"] as? [[String: Any]] else { continue }
            for hit in hits {
                guard let result = hit["result"] as? [String: Any],
                      let artist = result["primary_artist"] as? [String: Any],
                      let id = artist["id"] as? Int else { continue }
                return id
            }
        }
        return nil
    }
}

// MARK: - Audius

/// Audius is a real platform with a public, key-free API serving full-length
/// streams of independent music. It will not have major-label catalog, but it
/// is the one provider that plays a track start-to-finish without an account,
/// which makes it the safety net when YouTube modules break.
struct AudiusProvider: SearchProvider {
    let id = SearchProviderID.audius

    private static let appName = "AppleMusicReplica"
    /// Verified live 2026-10: `api.audius.co` fronts every discovery node, so
    /// there is no host-discovery round trip to get wrong.
    private static let base = "https://api.audius.co/v1"

    func search(_ query: String, limit: Int) async throws -> [MediaItem] {
        var components = URLComponents(string: "\(Self.base)/tracks/search")!
        components.queryItems = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "limit", value: String(max(1, min(limit, 50)))),
            URLQueryItem(name: "app_name", value: Self.appName),
        ]
        guard let url = components.url else { throw SearchError.malformed("query") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let tracks = root["data"] as? [[String: Any]] else {
            throw SearchError.malformed("audius data")
        }

        return tracks.compactMap { entry in
            guard let trackID = entry.string("id"),
                  let title = entry.string("title"),
                  let streamURL = URL(string: "\(Self.base)/tracks/\(trackID)/stream?app_name=\(Self.appName)") else {
                return nil
            }

            let artwork = (entry["artwork"] as? [String: Any])
                .flatMap { $0.string("1000x1000") ?? $0.string("480x480") }
                .flatMap(URL.init(string:))
            let artist = (entry["user"] as? [String: Any])?.string("name")

            return MediaItem.catalog(
                provider: id,
                trackID: trackID,
                title: title,
                artist: MediaItem.artistOrUnknown(artist),
                album: entry.string("album_name"),
                duration: entry.double("duration"),
                artworkURL: artwork,
                streamURL: streamURL,
                genre: entry.string("genre"),
                year: entry.string("release_date").flatMap { Int($0.prefix(4)) }
            )
        }
    }
}

// MARK: - Deezer

/// Deezer's public API. No key, and — importantly — its catalog overlaps
/// Apple's differently, so a track missing or mis-titled at one provider
/// usually resolves at the other. Rows carry a public 30-second preview.
struct DeezerProvider: SearchProvider {
    let id = SearchProviderID.deezer

    func search(_ query: String, limit: Int) async throws -> [MediaItem] {
        var components = URLComponents(string: "https://api.deezer.com/search/track")!
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: String(max(1, min(limit, 50)))),
        ]
        guard let url = components.url else { throw SearchError.malformed("query") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let tracks = root["data"] as? [[String: Any]] else {
            throw SearchError.malformed("deezer data")
        }

        return tracks.compactMap { entry in
            guard let trackID = entry.int("id"),
                  let title = entry.string("title"),
                  let preview = entry.string("preview"),
                  let streamURL = URL(string: preview) else { return nil }

            let album = entry["album"] as? [String: Any]
            let artwork = (album?.string("cover_xl") ?? album?.string("cover_big"))
                .flatMap(URL.init(string:))

            var item = MediaItem.catalog(
                provider: id,
                trackID: String(trackID),
                title: title,
                artist: MediaItem.artistOrUnknown((entry["artist"] as? [String: Any])?.string("name")),
                album: album?.string("title"),
                duration: entry.double("duration"),
                artworkURL: artwork,
                streamURL: streamURL
            )
            // Deezer search entries carry the ISRC; the album-tracks
            // listing does not (covered by the iTunes fallback resolver).
            item.isrc = entry.string("isrc")
            return item
        }
    }

    func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum] {
        var components = URLComponents(string: "https://api.deezer.com/search/album")!
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "limit", value: String(max(1, min(limit, 25)))),
        ]
        guard let url = components.url else { throw SearchError.malformed("query") }

        let payload = try await SearchHTTP.jsonObject(url)
        guard let root = payload as? [String: Any],
              let albums = root["data"] as? [[String: Any]] else {
            throw SearchError.malformed("deezer albums")
        }

        return albums.compactMap { entry in
            guard let albumID = entry.int("id"), let title = entry.string("title") else { return nil }
            return OnlineAlbum(
                provider: id,
                albumID: String(albumID),
                title: title,
                artistName: MediaItem.artistOrUnknown((entry["artist"] as? [String: Any])?.string("name")),
                artworkURL: (entry.string("cover_xl") ?? entry.string("cover_big"))
                    .flatMap(URL.init(string:)),
                trackCount: entry.int("nb_tracks"),
                year: entry.string("release_date").flatMap { Int($0.prefix(4)) }
            )
        }
    }

    /// Two requests, deliberately: `/album/{id}` carries the release date and
    /// genre the album header shows, while only `/album/{id}/tracks` reports
    /// the disc and track numbers the row numbering needs. They run
    /// concurrently, and only when an album is actually opened.
    func albumTracks(_ album: OnlineAlbum) async throws -> [MediaItem] {
        guard let detailURL = URL(string: "https://api.deezer.com/album/\(album.albumID)"),
              let tracksURL = URL(string: "https://api.deezer.com/album/\(album.albumID)/tracks?limit=200") else {
            throw SearchError.malformed("album id")
        }

        async let detailRequest = SearchHTTP.jsonObject(detailURL)
        async let tracksRequest = SearchHTTP.jsonObject(tracksURL)
        let detail = (try await detailRequest) as? [String: Any] ?? [:]
        let listing = (try await tracksRequest) as? [String: Any] ?? [:]

        guard let tracks = listing["data"] as? [[String: Any]] else {
            throw SearchError.malformed("deezer album tracks")
        }

        let artwork = album.artworkURL
            ?? (detail.string("cover_xl") ?? detail.string("cover_big")).flatMap(URL.init(string:))
        let title = detail.string("title") ?? album.title
        let artistName = (detail["artist"] as? [String: Any])?.string("name") ?? album.artistName
        let genre = ((detail["genres"] as? [String: Any])?["data"] as? [[String: Any]])?
            .first?.string("name")
        let year = detail.string("release_date").flatMap { Int($0.prefix(4)) }

        return tracks.compactMap { entry in
            guard let trackID = entry.int("id"),
                  let title_ = entry.string("title"),
                  let preview = entry.string("preview"),
                  let streamURL = URL(string: preview) else { return nil }

            var item = MediaItem.catalog(
                provider: id,
                trackID: String(trackID),
                title: title_,
                artist: (entry["artist"] as? [String: Any])?.string("name") ?? artistName,
                album: title,
                duration: entry.double("duration"),
                artworkURL: artwork,
                streamURL: streamURL,
                genre: genre,
                year: year
            )
            item.discNumber = entry.int("disk_number")
            item.trackNumber = entry.int("track_position")
            return item
        }
    }
}

// MARK: - Loose JSON access

// The public APIs return slightly different shapes and several numeric fields
// arrive as either Int or Double, so parsing goes through these instead of
// hand-rolled casts at every call site.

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
