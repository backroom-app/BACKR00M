import Foundation
import UIKit

// The native, key-free catalog APIs the app always searches.
//
// These live in Swift rather than as downloadable 8SPINE modules on purpose.
// Every community lossless source (squid.wtf, qqdl.site, the Monochrome/HiFi
// mirrors, musicdl) died the same way: one host, one URL, one day gone — and
// the modern replacement modules are `8SM1.` encrypted blobs the engine cannot
// even read. A provider here instead talks to a vendor's *published public
// API*, and because there are several of them a bad day at one vendor thins a
// single section instead of emptying the whole Search tab.

/// One searchable catalog. Identifiers are persisted inside `TrackSource`,
/// so raw values are stable API surface — don't rename them.
enum SearchProviderID: String, CaseIterable, Sendable, Codable {
    case itunes
    case deezer
    case youtube
    case audius

    var displayName: String {
        switch self {
        case .itunes: return "Apple Music"
        case .deezer: return "Deezer"
        case .youtube: return "YouTube Music"
        case .audius: return "Audius"
        }
    }

    /// Shown under the name so the durability story is visible in the UI.
    var subtitle: String {
        switch self {
        case .itunes: return "Apple's public search API — no key, no account"
        case .deezer: return "Deezer's public API — no key, no account"
        case .youtube: return "Full-length audio via the bundled source module"
        case .audius: return "Independent artists — free, full-length playback"
        }
    }

    /// Which source *describes* a recording best. Used only to break ties
    /// between rows that are otherwise equal in audio quality — Apple's
    /// metadata (canonical title, album, artwork, duration, year) beats
    /// YouTube's, which frequently has no album and a zero duration.
    var metadataPriority: Int {
        switch self {
        case .itunes: return 0
        case .deezer: return 1
        case .youtube: return 2
        case .audius: return 3
        }
    }
}

/// How good the *audio* behind a row actually is. This is the ranking used
/// when the same recording is available from more than one source.
///
/// The lossy tiers are not decoration — they are measured, and they are far
/// apart in practice:
///
/// * YouTube through the bundled module serves audio-only AAC-LC at **131,328
///   bps** (itag 140), or HE-AAC at 32,481 bps if asked for `LOW`. The muxed
///   progressive fallback is worse than either: a 142 kbps file that is mostly
///   video, with roughly 96 kbps of AAC inside it.
/// * Audius serves the uploader's own MP3, measured at **320 kbps** across a
///   sample of tracks.
///
/// So Audius wins on audio by a wide margin, which is why row selection and
/// audio selection are separate concerns: the best-described source supplies
/// the metadata, the best-sounding one supplies the audio (see
/// `CatalogMerge.audioOrder` and `PlaybackResolver`).
///
/// Nothing lossless is reachable today. The case exists so that a lossless
/// provider outranks every lossy one the moment it is added.
enum AudioQuality: Int, Comparable, Sendable {
    /// 30-second sample. Nothing rates this low today: a catalog row that
    /// cannot be matched to a full-length source reports an error rather than
    /// quietly playing a preview.
    case preview = 0
    /// The whole song at AAC rates — YouTube, and anything that plays through
    /// the module.
    case lossyLow = 1
    /// The whole song at MP3 rates — Audius.
    case lossyHigh = 2
    /// The whole song, bit-perfect. No provider reaches this yet.
    case lossless = 3
    /// The user's own file — always wins.
    case localFile = 4

    static func < (lhs: AudioQuality, rhs: AudioQuality) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    /// Shown beside the source name so the ranking is visible rather than
    /// implied — the whole point of having tiers.
    var bitrateLabel: String {
        switch self {
        case .preview: return "preview"
        case .lossyLow: return "~130 kbps"
        case .lossyHigh: return "~320 kbps"
        case .lossless: return "lossless"
        case .localFile: return "local"
        }
    }

    /// Bits per second this tier stands for, used when a particular source
    /// cannot be measured. `lossyLow` is exact rather than approximate: the
    /// bundled module requests `HIGH`, YouTube answers with itag 140 (AAC-LC),
    /// and the module reports 131,328 bps for it.
    var nominalBitrate: Int {
        switch self {
        case .preview: return 32_000
        case .lossyLow: return 131_328
        case .lossyHigh: return 320_000
        case .lossless: return 1_411_200
        case .localFile: return .max
        }
    }
}

/// Health of a single provider. Tracked so Search can explain a thin section
/// ("Unavailable") instead of silently looking broken.
struct ProviderHealth: Sendable, Equatable {
    var lastSuccess: Date?
    var lastFailure: Date?
    var consecutiveFailures = 0
    var lastError: String?
    /// While set, the provider is skipped to keep searches snappy; it is
    /// retried once the window passes (vendors recover all the time).
    var benchedUntil: Date?

    static let healthy = ProviderHealth()

    /// Provider is currently benched and will be skipped.
    var isBenched: Bool {
        guard let until = benchedUntil else { return false }
        return until > Date()
    }

    var statusLabel: String {
        if isBenched {
            return "Unavailable"
        }
        if let error = lastError, consecutiveFailures > 0 {
            return "Retrying — \(error)"
        }
        if lastSuccess != nil {
            return "OK"
        }
        return "Idle"
    }
}

/// A provider is a stateless value type; the protocol is intentionally tiny so
/// adding a new catalog (TIDAL metadata, Jamendo, Internet Archive, …) is a
/// single self-contained file plus one line in `SearchService.providers`.
/// An album from an online catalog: just enough to draw a row and open the
/// album screen. The track list is deliberately *not* carried here — a search
/// page never needs it, and fetching it for every album would be dozens of
/// requests per keystroke. `SearchService.tracks(for:)` gets it on demand.
struct OnlineAlbum: Identifiable, Hashable, Sendable {
    let provider: SearchProviderID
    /// The provider's own id for the release, used to fetch its tracks.
    let albumID: String
    let title: String
    let artistName: String
    let artworkURL: URL?
    let trackCount: Int?
    let year: Int?
    /// Apple's content advisory: the "E" badge the trace draws 36×37 px at
    /// x=423, radius 6 px, fill #8E8E8E with the E knocked out. The iTunes API
    /// reports it as `collectionExplicitness == "explicit"`; we never mapped it.
    var isExplicit: Bool = false
    /// iTunes `collectionType`: `"Album"` or `"Single"`. Splits the artist
    /// page's Albums rail from Singles & EPs; nil lands in Albums.
    var collectionType: String? = nil

    var id: String { "album.\(provider.rawValue):\(albumID)" }

    /// The leading artist, so the same release from two providers matches.
    var primaryArtistName: String { CatalogMerge.leadingArtist(artistName) }

    /// Which source describes the release best. Apple reports a real track
    /// count and release year; Deezer's is thinner, so Apple leads on ties.
    var metadataPriority: Int { provider.metadataPriority }

    /// "Artist · 2013 · 13 songs" — the subtitle under an album row.
    var subtitle: String {
        var parts = [artistName]
        if let year { parts.append(String(year)) }
        if let trackCount { parts.append("\(trackCount) song\(trackCount == 1 ? "" : "s")") }
        return parts.joined(separator: " · ")
    }
}

/// An artist from an online catalog: just enough to draw a row and open the
/// artist screen. Songs and albums load on demand via
/// `SearchService.artistContent(for:)`, the same way album tracks do.
struct OnlineArtist: Identifiable, Hashable, Sendable {
    let provider: SearchProviderID
    /// The provider's own id for the artist (the iTunes artistId), used to
    /// fetch top songs and albums.
    let artistID: String
    let name: String
    let artworkURL: URL?
    /// Apple's own subtitle for the row ("Artist", "Deezer Artist", …).
    let subtitle: String

    var id: String { "artist.\(provider.rawValue):\(artistID)" }
}

/// A music video from an online catalog: art, title, year, and Apple's page
/// for it. Playback stays out of scope — the card opens Apple Music.
struct OnlineVideo: Identifiable, Hashable, Sendable {
    let provider: SearchProviderID
    let videoID: String
    let title: String
    let artworkURL: URL?
    let year: Int?
    let url: URL?

    var id: String { "video.\(provider.rawValue):\(videoID)" }
}

/// Where an artist's own logo lettering lives. Apple Music replaces the
/// profile name with the artist's text-based logo for big names and keeps the
/// plain title for everyone else — this is that slot. Two layers:
///
/// 1. `bundled` — hand-added transparent PNGs keyed by normalized artist name
///    (the original mechanism; drop a 3000×1200 PNG in Assets and add its
///    name here).
/// 2. The Apple artist page's own `artistLogo` asset — the same lettering
///    Apple Music shows — scraped by `AppleArtistPageFetch` (big names only;
///    absence means the plain title). The PNG is downloaded once into Caches
///    and reused for the life of the cache; the page itself is never
///    re-fetched for the logo (the view passes the page it already has).
enum ArtistLogo {
    // Add entries as transparent 3000x1200 PNGs land in Assets, e.g.
    // "taylor swift": "ArtistLogo-TaylorSwift".
    static let bundled: [String: String] = [:]

    static func imageName(for artistName: String) -> String? {
        bundled[CatalogMerge.matchKey(title: artistName, artist: "")]
    }

    // MARK: - Remote logos (Apple artist pages)

    /// Caches/ArtistLogos/<artistID>.png — the downloaded lettering.
    private static var cacheDir: URL {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ArtistLogos", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }

    /// Instant disk hit for an artist's already-downloaded logo PNG.
    static func cachedFile(artistID: String) -> URL? {
        let url = cacheDir.appendingPathComponent("\(artistID).png")
        return (try? url.checkResourceIsReachable()) == true ? url : nil
    }

    /// Download the page's logo template as a transparent PNG and cache it.
    /// Template fill: `1200x{h}bb.png` — `bb` preserves the declared source
    /// aspect (crop is height-derived from the page's own number, not
    /// guessed), `.png` keeps the alpha channel the lettering needs. Returns
    /// the local file URL; nil on any failure (the view keeps the plain
    /// title — this feature never blocks or errors on screen).
    static func fetchPNG(from template: URL,
                         sourceHeight: Int?,
                         artistID: String) async -> URL? {
        guard template.host?.hasSuffix("mzstatic.com") == true else { return nil }
        let height = max(1, sourceHeight ?? 314) // 1200:314 ≈ the real 4826:1264
        // URL(string:) percent-encodes the template's braces (%7Bw%7D…) —
        // decode back BEFORE the fill or the brace literal never matches.
        let raw = template.absoluteString.removingPercentEncoding ?? template.absoluteString
        let filled = raw
            .replacingOccurrences(of: "{w}x{h}{c}.{f}", with: "1200x\(height)bb.png")
        guard let url = URL(string: filled) else { return nil }
        guard let (data, response) = try? await URLSession.shared.data(from: url),
              let http = response as? HTTPURLResponse,
              http.statusCode == 200,
              let image = UIImage(data: data) else {
            return nil
        }
        let file = cacheDir.appendingPathComponent("\(artistID).png")
        guard (try? data.write(to: file, options: .atomic)) != nil else { return nil }
        return file
    }
}

/// A single provider's index. Implementations must be side-effect free and
/// fast: callers fan them out concurrently behind a short timeout, and one
/// slow vendor must never be able to stall the aggregated search.
protocol SearchProvider: Sendable {
    var id: SearchProviderID { get }

    /// Track-level index search.
    func search(_ query: String, limit: Int) async throws -> [MediaItem]

    /// Album-level search. Providers that only know about tracks inherit the
    /// empty implementation below rather than having to opt out explicitly.
    func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum]

    /// The full track list behind an album row, as ordinary catalog rows — so
    /// album tracks merge, resolve and play through exactly the path a search
    /// hit does.
    func albumTracks(_ album: OnlineAlbum) async throws -> [MediaItem]

    /// Top songs behind an artist row, as ordinary catalog rows — so they
    /// play through exactly the path a search hit does.
    func artistSongs(_ artistID: String) async throws -> [MediaItem]

    /// Albums behind an artist row, as ordinary album rows.
    func artistAlbums(_ artistID: String) async throws -> [OnlineAlbum]

    /// Music videos behind an artist row. Playback stays out of scope.
    func artistVideos(_ artistID: String) async throws -> [OnlineVideo]
}

extension SearchProvider {
    func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum] { [] }
    func albumTracks(_ album: OnlineAlbum) async throws -> [MediaItem] { [] }
    func artistSongs(_ artistID: String) async throws -> [MediaItem] { [] }
    func artistAlbums(_ artistID: String) async throws -> [OnlineAlbum] { [] }
    func artistVideos(_ artistID: String) async throws -> [OnlineVideo] { [] }
}

enum SearchError: LocalizedError {
    case badStatus(Int)
    case malformed(String)
    case timedOut
    /// A source exists in principle but has nothing usable to run it with
    /// (no full-length module installed, provider retired, and so on).
    case unavailable(String)

    var errorDescription: String? {
        switch self {
        case .badStatus(let code): return "HTTP \(code)"
        case .malformed(let what): return "Unexpected response (\(what))"
        case .timedOut: return "timed out"
        case .unavailable(let what): return "\(what) unavailable"
        }
    }
}

/// Conservative shared HTTP for providers. The short timeout is load-bearing:
/// one slow vendor must never stall the aggregated search.
enum SearchHTTP {
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 8
        configuration.timeoutIntervalForResource = 12
        configuration.httpAdditionalHeaders = ["User-Agent": "AppleMusicReplica/1.0 (iOS)"]
        return URLSession(configuration: configuration)
    }()

    static func jsonObject(
        _ url: URL,
        headers: [String: String] = [:],
        timeout: TimeInterval = 8
    ) async throws -> Any {
        var request = URLRequest(url: url)
        request.timeoutInterval = timeout
        for (field, value) in headers {
            request.setValue(value, forHTTPHeaderField: field)
        }
        let (data, response) = try await session.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw SearchError.badStatus(http.statusCode)
        }
        do {
            return try JSONSerialization.jsonObject(with: data)
        } catch {
            throw SearchError.malformed("not JSON")
        }
    }

    /// Providers ship artwork at a small default size; ask for a large one so
    /// the tiles stay sharp on Retina.
    static func upsizedArtwork(_ raw: String?, scaleUpFrom: String, to: String) -> URL? {
        guard var text = raw, !text.isEmpty else { return nil }
        if text.contains(scaleUpFrom) {
            text = text.replacingOccurrences(of: scaleUpFrom, with: to)
        }
        return URL(string: text)
    }

    /// Ask Apple's image service for a **big** render of any artwork URL.
    ///
    /// The service is a template: the `WxH<crop>.<ext>` segment in the path
    /// picks the size and anything up to the source's own resolution comes back
    /// sharp. `upsizedArtwork` only rewrites the literal `100x100` the lookup
    /// API hands out, which is not enough: Apple's *page markup* ships whatever
    /// size the website needed at that spot (a 296 pt rail card, say), and the
    /// app draws the same art as a 390 pt album header — 1170 px on this
    /// screen. So the crop is rewritten here, before the fetch, for every card
    /// scraped off a page. Both numbers are scaled together (and the crop code
    /// kept) so a wide `1200x630cw` stays wide instead of being squashed into a
    /// square; nothing is ever downscaled.
    static func artworkSized(_ raw: String?, to size: Int) -> URL? {
        guard var text = raw, !text.isEmpty else { return nil }
        // Vendor size templates ({w}x{h}) never match the digit rule below,
        // so without this they hit the network verbatim and die — every
        // surface fetching through here (UI, canvas, video stills) rendered
        // black for those tracks. Substitute the wanted size directly.
        if text.contains("{w}") || text.contains("{h}")
            || text.contains("%7Bw%7D") || text.contains("%7Bh%7D") {
            text = text.replacingOccurrences(of: "{w}", with: "\(size)")
                .replacingOccurrences(of: "{h}", with: "\(size)")
                .replacingOccurrences(of: "%7Bw%7D", with: "\(size)")
                .replacingOccurrences(of: "%7Bh%7D", with: "\(size)")
                .replacingOccurrences(of: "%7bW%7d", with: "\(size)")
            return URL(string: text)
        }
        // The LAST size token in the path is the render size — walking backwards
        // keeps an asset id that happens to contain digits from matching.
        guard let range = text.range(of: "[0-9]{1,5}x[0-9]{1,5}[a-z]{2}\\.(jpg|jpeg|png|webp)",
                                     options: [.regularExpression, .backwards]) else {
            return URL(string: text)
        }
        let token = String(text[range])
        let numbers = token.split(whereSeparator: { !$0.isNumber })
        let crop = token.drop(while: { $0.isNumber || $0 == "x" })
        guard numbers.count >= 2,
              let width = Double(numbers[0]), let height = Double(numbers[1]),
              width > 0, height > 0 else { return URL(string: text) }
        let factor = Double(size) / max(width, height)
        guard factor > 1 else { return URL(string: text) }
        let grown = "\(Int((width * factor).rounded()))x\(Int((height * factor).rounded()))\(crop)"
        text.replaceSubrange(range, with: grown)
        return URL(string: text)
    }
}

// MARK: - Result shaping

extension MediaItem {
    /// A row from a native provider. `streamURL` is what actually plays: for
    /// Apple/Deezer that is the vendor's public 30-second preview, for Audius
    /// it is the full-length track. Either way the row is playable with no
    /// module installed and no account, which is the whole point of the index.
    static func catalog(
        provider: SearchProviderID,
        trackID: String,
        title: String,
        artist: String,
        album: String?,
        duration: TimeInterval?,
        artworkURL: URL?,
        streamURL: URL,
        genre: String? = nil,
        year: Int? = nil
    ) -> MediaItem {
        MediaItem(
            id: "catalog.\(provider.rawValue):\(trackID)",
            title: title,
            artistName: artist,
            albumTitle: album,
            albumArtistName: artist,
            duration: duration,
            artworkURL: artworkURL,
            source: .catalogTrack(provider: provider.rawValue,
                                  trackID: trackID,
                                  streamURL: streamURL),
            genre: genre,
            year: year
        )
    }

    // MARK: - Merged-catalog ranking

    /// The Apple store id, for rows indexed from Apple's catalog.
    ///
    /// Apple's two search surfaces agree on this number — the public API we
    /// index with (`trackId`) and the web page we rank with (`storeAdamID`) —
    /// so it identifies a row exactly, with none of the guessing that matching
    /// on title and artist needs.
    var appleStoreID: String? {
        guard case .catalogTrack(let provider, let trackID, _) = source,
              provider == SearchProviderID.itunes.rawValue else { return nil }
        return trackID
    }

    /// Best audio this row can produce. See `AudioQuality`.
    var audioQuality: AudioQuality {
        switch source {
        case .localFile, .createTrack:
            return .localFile
        case .moduleTrack:
            return .lossyLow
        case .catalogTrack(let provider, _, _):
            // Audius serves the uploader's own MP3 — measured at 320 kbps.
            // Apple and Deezer rows hold a 30-second preview, and the resolver
            // upgrades them to the module's AAC stream, so they land in the
            // same band as a direct YouTube row. The band therefore belongs to
            // the provider, not to the preview URL sitting on the row.
            return provider == SearchProviderID.audius.rawValue ? .lossyHigh : .lossyLow
        }
    }

    /// The source that will *deliver the audio*, which is not the same thing
    /// as `sourceLabel`: an Apple or Deezer row carries only a preview, so its
    /// audio is fetched from the module. Worth keeping straight, because the
    /// row reads as Apple Music while the bits come from YouTube.
    var audioSourceLabel: String {
        switch source {
        case .localFile, .moduleTrack, .createTrack:
            return sourceLabel
        case .catalogTrack(let provider, _, _):
            return provider == SearchProviderID.audius.rawValue
                ? SearchProviderID.audius.displayName
                : SearchProviderID.youtube.displayName
        }
    }

    /// Which provider this row came from, for badges and alternates.
    var sourceLabel: String {
        switch source {
        case .localFile:
            return "Library"
        case .createTrack:
            return "Create"
        case .moduleTrack(let moduleID, _):
            let lowered = moduleID.lowercased()
            if lowered.contains("youtube") || lowered.contains("ytm") {
                return SearchProviderID.youtube.displayName
            }
            return moduleID
        case .catalogTrack(let provider, _, _):
            return SearchProviderID(rawValue: provider)?.displayName ?? provider
        }
    }

    /// Metadata preference when two rows tie on audio quality.
    var metadataPriority: Int {
        switch source {
        case .localFile, .createTrack:
            return -1
        case .moduleTrack:
            return SearchProviderID.youtube.metadataPriority
        case .catalogTrack(let provider, _, _):
            return SearchProviderID(rawValue: provider)?.metadataPriority ?? Int.max
        }
    }

    /// The leading artist only. "Daft Punk, Pharrell Williams & Nile Rodgers"
    /// and "Daft Punk" both reduce to "Daft Punk", so the same recording
    /// pulled from two providers still matches itself. Without this, featured
    /// credits alone would stop Apple's row merging with Deezer's.
    var primaryArtistName: String { CatalogMerge.leadingArtist(artistName) }
}

/// Query/result relevance — now only a **tie-break**, not a ranking.
///
/// This used to be the app's ranking model. Measurement retired it: `score`
/// ties constantly (every result in the top five for "bohemian rhapsody"
/// scores 8, so the sort does nothing) and where it does fire it is worse than
/// the vendor's, because it compares literal substrings while Apple tokenises.
/// Searching "1 2 3 4 5 6" promoted Kalbells over `1-2-3-4-5-6` by Rocket
/// Juice & The Moon — Apple's first result, and the right one; hyphens are the
/// same words.
///
/// So provider order is now the source of relevance — Apple's API and the
/// Apple search page we scrape for the real thing, Deezer's own engine, the
/// module's — and this function only decides between rows that are otherwise
/// equally placed, plus keeps a row that shares no token with the query from
/// jumping ahead of one that does.
enum SearchRelevance {
    /// Token-overlap score. Kept for ordering rows the ranking authority did
    /// not return; deliberately not used to re-sort a provider's results.
    static func score(_ item: MediaItem, query: String) -> Int {
        let needle = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let tokens = needle.split(whereSeparator: { $0 == " " || $0 == "-" }).map(String.init)
        guard !tokens.isEmpty else { return 0 }

        let title = item.title.lowercased()
        let artist = item.artistName.lowercased()
        let album = (item.albumTitle ?? "").lowercased()
        let haystack = "\(title) \(artist) \(album)"

        var score = 0
        for token in tokens where haystack.contains(token) { score += 1 }
        if haystack.contains(needle) { score += 3 }
        if title.hasPrefix(needle) { score += 3 } else if title.contains(needle) { score += 1 }
        if artist.contains(needle) { score += 2 }
        return score
    }

    /// Rank by relevance, keeping the provider's own order as tie-break.
    ///
    /// No longer applied to provider output — see the type's note. Still the
    /// right tool for ordering a small local set against a query.
    static func ranked(_ items: [MediaItem], query: String) -> [MediaItem] {
        items.enumerated()
            .sorted { lhs, rhs in
                let l = score(lhs.element, query: query)
                let r = score(rhs.element, query: query)
                if l != r { return l > r }
                return lhs.offset < rhs.offset
            }
            .map(\.element)
    }

    /// Collapse the same recording returned twice by one provider.
    static func deduped(_ items: [MediaItem]) -> [MediaItem] {
        var seen = Set<String>()
        var output: [MediaItem] = []
        for item in items {
            let key = "\(item.title.lowercased())|\(item.artistName.lowercased())"
            if seen.insert(key).inserted { output.append(item) }
        }
        return output
    }
}
