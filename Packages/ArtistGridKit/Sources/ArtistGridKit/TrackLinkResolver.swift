import Foundation

/// The file host behind a tracker link.
public enum TrackSource: String, Sendable, CaseIterable {
    case pillows
    case pixeldrain
    case imgur
    case soundcloud
    case youtube
    case googledrive
    case exoshare
    case juicewrldapi
    case unknown
}

/// Resolves tracker `links[].url` values into playable / downloadable URLs.
///
/// This is a Swift port of the ArtistGrid web app's `resolve-url.ts`. Some hosts
/// require an extra request (imgur.gg, exoshare), hence the `async` API.
public enum TrackLinkResolver {

    /// Resolution requests must fail FAST: a dead or slow host (imgur,
    /// exoshare, the unvaulted proxies) otherwise parks a resolve worker
    /// and the whole artist screen crawls behind it. `URLSession.shared`
    /// never times out in practice (60s request). 5s is plenty for a link
    /// check — a host slower than that is useless for instant playback.
    public static let resolveSession: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 5
        config.timeoutIntervalForResource = 8
        return URLSession(configuration: config)
    }()

    /// Normalizes known aliases (e.g. `pillowcase.su` → `pillows.su`).
    public static func normalize(_ url: String) -> String {
        url.replacingOccurrences(of: "pillowcase.su", with: "pillows.su")
    }

    /// Detects which host a link points at.
    public static func source(for rawURL: String) -> TrackSource {
        let url = normalize(rawURL)
        if matches(url, #"https?://pillows\.su/f/"#) { return .pillows }
        if matches(url, #"https?://(?:www\.|music\.)?youtube\.com/|https?://youtu\.be/"#) { return .youtube }
        if matches(url, #"https?://pixeldrain\.com/[du]/"#) { return .pixeldrain }
        if matches(url, #"https?://juicewrldapi\.com/juicewrld"#) { return .juicewrldapi }
        if matches(url, #"https?://.*imgur\.gg"#) { return .imgur }
        if matches(url, #"https?://(www\.)?soundcloud\.com/"#) { return .soundcloud }
        if matches(url, #"https?://drive\.google\.com/file/d/"#) { return .googledrive }
        if matches(url, #"https?://(?:www\.)?exoshare\.org/share/"#) { return .exoshare }
        return .unknown
    }

    /// Resolves a single link to a streamable/downloadable URL, or `nil` if it can't.
    public static func resolve(_ rawURL: String, session: URLSession = resolveSession) async -> URL? {
        let url = normalize(rawURL)
        switch source(for: url) {
        case .pillows:
            guard let id = firstMatch(url, #"pillows\.su/f/([a-f0-9]+)"#) else { return nil }
            return URL(string: "https://api.pillows.su/api/download/\(id)")

        case .pixeldrain:
            guard let id = firstMatch(url, #"pixeldrain\.com/[du]/([a-zA-Z0-9]+)"#) else { return nil }
            return URL(string: "https://fuck-unvaulted.artistgrid.cx/\(id)")

        case .imgur:
            guard let id = extractImgurID(url) else { return nil }
            return await resolveImgur(id: id, session: session)

        case .soundcloud:
            guard let path = firstMatch(url, #"soundcloud\.com/([^/]+/[^/?#]+)"#) else { return nil }
            return URL(string: "https://sc.monochrome.tf/_/restream/\(path)")

        case .googledrive:
            guard let id = firstMatch(url, #"drive\.google\.com/file/d/([a-zA-Z0-9_-]+)"#) else { return nil }
            return URL(string: "https://fuck-unvaulted.artistgrid.cx/gd/\(id)")

        case .exoshare:
            guard let id = firstMatch(url, #"exoshare\.org/share/([^/?#]+)"#) else { return nil }
            return await resolveExoshare(shareID: id, session: session)

        case .juicewrldapi:
            return URL(string: rawURL)

        case .youtube, .unknown:
            return nil
        }
    }

    /// Resolves the first usable link of a track.
    ///
    /// Cheap hosts first: most links resolve by pure URL construction with
    /// no network, so they are tried before anything needing a request.
    /// The network hosts then RACE — first success wins — so one dead host
    /// can't stack its timeout behind another's. Per-track time drops from
    /// the SUM of its links to the slowest SINGLE link.
    public static func resolve(track: V3Track, session: URLSession = resolveSession) async -> URL? {
        let links = track.allLinks
        for link in links where !needsNetwork(link.url) {
            if let resolved = await resolve(link.url, session: session) {
                return resolved
            }
        }
        return await withTaskGroup(of: URL?.self) { group in
            for link in links where needsNetwork(link.url) {
                group.addTask { await resolve(link.url, session: session) }
            }
            for await resolved in group {
                if let resolved {
                    group.cancelAll()
                    return resolved
                }
            }
            return nil
        }
    }

    /// Only imgur and exoshare need a request; every other host resolves by
    /// pure URL construction.
    private static func needsNetwork(_ rawURL: String) -> Bool {
        switch source(for: rawURL) {
        case .imgur, .exoshare: return true
        default: return false
        }
    }

    // MARK: - Host-specific resolution

    private struct ImgurFile: Decodable {
        let cdnUrl: String?
        let url: String?
        let type: String?
        let mediaType: String?
        let mimeType: String?
    }

    private static func resolveImgur(id: String, session: URLSession = resolveSession) async -> URL? {
        guard let url = URL(string: "https://imgur.gg/api/file/\(id)") else { return nil }
        do {
            let (data, response) = try await session.data(from: url)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return nil }
            let file = try JSONDecoder().decode(ImgurFile.self, from: data)
            let mediaType = file.mediaType ?? file.mimeType ?? file.type ?? ""
            if mediaType.hasPrefix("image/") { return nil }
            return file.cdnUrl.flatMap(URL.init(string:)) ?? file.url.flatMap(URL.init(string:))
        } catch {
            return nil
        }
    }

    private struct ExoshareResponse: Decodable {
        struct File: Decodable { let id: String? }
        let files: [File]?
    }

    private static func resolveExoshare(shareID: String, session: URLSession = resolveSession) async -> URL? {
        guard let url = URL(string: "https://fuck-unvaulted.artistgrid.cx/exo/\(shareID)") else { return nil }
        do {
            let (data, response) = try await session.data(from: url)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else { return nil }
            let payload = try JSONDecoder().decode(ExoshareResponse.self, from: data)
            guard let fileID = payload.files?.compactMap(\.id).first(where: { !$0.isEmpty }) else { return nil }
            return URL(string: "https://fuck-unvaulted.artistgrid.cx/exo/\(shareID)/files/\(fileID)")
        } catch {
            return nil
        }
    }

    // MARK: - Helpers

    private static func extractImgurID(_ url: String) -> String? {
        if let id = firstMatch(url, #"/f/([a-zA-Z0-9]+)"#) { return id }
        return firstMatch(url, #"/([a-zA-Z0-9]+)(?:\?|$)"#)
    }

    private static func matches(_ string: String, _ pattern: String) -> Bool {
        string.range(of: pattern, options: .regularExpression) != nil
    }
}
