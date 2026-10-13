import Foundation

/// Image formats offered by the ArtistGrid asset CDN.
public enum AssetFormat: String, Sendable, CaseIterable {
    case webp, jpg, jxl
}

/// Async client for the (unofficial) ArtistGrid / TrackerHub HTTP services.
///
/// - Catalog: `https://artists.artistgrid.cx/artists.csv`
/// - Tracker: `https://trackerapi.artistgrid.cx/sh/{sheetId}/…`
/// - Assets:  `https://assets.artistgrid.cx/{format}/{filename}`
///
/// Responses are cached with ETag revalidation (memory + disk). Tracker payloads
/// can be multiple megabytes, so prefer the per-tab / per-gid endpoints when you
/// only need one tab.
public actor ArtistGridAPI {
    public struct Configuration: Sendable {
        public var trackerBaseURL: URL
        public var artistsCSVURL: URL
        public var assetsBaseURL: URL
        public var userAgent: String

        /// Seconds the artist catalog is served from cache **without any network request**.
        public var catalogFreshness: TimeInterval

        /// Seconds a tracker is served from cache **without any network request**.
        public var trackerFreshness: TimeInterval

        public init(
            trackerBaseURL: URL = URL(string: "https://trackerapi.artistgrid.cx")!,
            artistsCSVURL: URL = URL(string: "https://artists.artistgrid.cx/artists.csv")!,
            assetsBaseURL: URL = URL(string: "https://assets.artistgrid.cx")!,
            userAgent: String = "ArtistGridKit/1.0 (iOS)",
            catalogFreshness: TimeInterval = 30 * 60,
            trackerFreshness: TimeInterval = 30 * 60
        ) {
            self.trackerBaseURL = trackerBaseURL
            self.artistsCSVURL = artistsCSVURL
            self.assetsBaseURL = assetsBaseURL
            self.userAgent = userAgent
            self.catalogFreshness = catalogFreshness
            self.trackerFreshness = trackerFreshness
        }
    }

    public static let shared = ArtistGridAPI()

    public let configuration: Configuration
    private let cache: HTTPCache

    public init(configuration: Configuration = Configuration(), session: URLSession = .shared) {
        self.configuration = configuration
        self.cache = HTTPCache(session: session)
    }

    private var requestHeaders: [String: String] {
        ["User-Agent": configuration.userAgent]
    }

    // MARK: - Catalog

    /// Fetches and parses the full artist catalog.
    ///
    /// The list is small (a few hundred KB) and ETag-revalidated, so it's cheap
    /// to call on launch and then search locally.
    public func fetchArtists(allowCache: Bool = true) async throws -> [Artist] {
        let url = configuration.artistsCSVURL
        let data = try await cache.data(
            for: url,
            headers: requestHeaders,
            allowCache: allowCache,
            freshness: configuration.catalogFreshness
        )
        guard let text = String(data: data, encoding: .utf8) else {
            throw ArtistGridError.decoding("Artists CSV was not valid UTF-8")
        }
        return Self.parseArtistsCSV(text)
    }

    // MARK: - Tracker

    /// `GET /sh/{sheetId}/` — the full tracker (all tabs + eras).
    public func fetchTracker(sheetId: String, allowCache: Bool = true) async throws -> V3Response {
        try await fetchTracker(path: "/sh/\(Self.encode(sheetId))/", allowCache: allowCache)
    }

    /// `GET /sh/{sheetId}/tab/{slug}` — a single tab by slug.
    public func fetchTracker(sheetId: String, tabSlug: String, allowCache: Bool = true) async throws -> V3Response {
        try await fetchTracker(path: "/sh/\(Self.encode(sheetId))/tab/\(Self.encode(tabSlug))", allowCache: allowCache)
    }

    /// `GET /sh/{sheetId}/gid/{gid}` — a single tab by gid.
    public func fetchTracker(sheetId: String, gid: String, allowCache: Bool = true) async throws -> V3Response {
        try await fetchTracker(path: "/sh/\(Self.encode(sheetId))/gid/\(Self.encode(gid))", allowCache: allowCache)
    }

    private func fetchTracker(path: String, allowCache: Bool) async throws -> V3Response {
        guard let url = URL(string: path, relativeTo: configuration.trackerBaseURL) else {
            throw ArtistGridError.invalidURL(path)
        }
        let data = try await cache.data(
            for: url,
            headers: requestHeaders,
            allowCache: allowCache,
            freshness: configuration.trackerFreshness
        )
        do {
            return try Self.decoder.decode(V3Response.self, from: data)
        } catch {
            throw ArtistGridError.decoding(String(describing: error))
        }
    }

    /// Convenience: resolve the full tracker for an `Artist` loaded from the catalog.
    public func fetchTracker(for artist: Artist, allowCache: Bool = true) async throws -> V3Response {
        try await fetchTracker(sheetId: artist.sheetId, allowCache: allowCache)
    }

    // MARK: - URLs

    public func artistImageURL(for artist: Artist, format: AssetFormat = .webp) -> URL? {
        let filename = format == .webp ? artist.imageFilename : artist.imageFilename.replacingOccurrences(of: ".webp", with: ".\(format.rawValue)")
        return configuration.assetsBaseURL
            .appendingPathComponent(format.rawValue)
            .appendingPathComponent(filename)
    }

    /// The public web URL for a tracker (`https://artistgrid.cx/sh/{id}`).
    public nonisolated func trackerWebURL(sheetId: String) -> URL? {
        URL(string: "https://artistgrid.cx/sh/\(Self.encode(sheetId))")
    }

    // MARK: - Cache control

    public func invalidateTracker(sheetId: String) async {
        for path in ["/sh/\(Self.encode(sheetId))/"] {
            if let url = URL(string: path, relativeTo: configuration.trackerBaseURL) {
                await cache.invalidate(url)
            }
        }
    }

    public func clearCache() async {
        await cache.removeAll()
    }

    // MARK: - Helpers

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()

    static func encode(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? value
    }

    /// Parses the `name,url,credit,links_work,updated,best` catalog CSV.
    static func parseArtistsCSV(_ text: String) -> [Artist] {
        let rows = CSV.parse(text)
        guard let header = rows.first else { return [] }

        let normalizedHeader = header.map { $0.lowercased().trimmingCharacters(in: .whitespaces) }
        guard let nameIndex = normalizedHeader.firstIndex(of: "name"),
              let urlIndex = normalizedHeader.firstIndex(of: "url") else {
            return []
        }
        let creditIndex = normalizedHeader.firstIndex(of: "credit")
        let linksWorkIndex = normalizedHeader.firstIndex(of: "links_work")
        let updatedIndex = normalizedHeader.firstIndex(of: "updated")
        let bestIndex = normalizedHeader.firstIndex(of: "best")

        func value(_ fields: [String], _ index: Int?) -> String? {
            guard let index, fields.indices.contains(index) else { return nil }
            return fields[index]
        }

        var artists: [Artist] = []
        var nameCounts: [String: Int] = [:]

        for row in rows.dropFirst() {
            guard row.contains(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) else { continue }
            guard let name = value(row, nameIndex), !name.isEmpty,
                  let rawURL = value(row, urlIndex), !rawURL.isEmpty,
                  let sheetId = TrackerID.extract(from: rawURL) else { continue }

            let count = nameCounts[name, default: 0]
            nameCounts[name] = count + 1
            let displayName = count == 0 ? name : "\(name) [Alt\(count > 1 ? " #\(count)" : "")]"

            artists.append(
                Artist(
                    name: displayName,
                    baseName: name,
                    sheetId: sheetId,
                    credit: value(row, creditIndex).flatMap { $0.isEmpty ? nil : $0 },
                    linksWork: Int(value(row, linksWorkIndex) ?? "") ?? 0,
                    updated: Int(value(row, updatedIndex) ?? "") ?? 0,
                    isBest: (value(row, bestIndex) ?? "").trimmingCharacters(in: .whitespaces).lowercased() == "true"
                )
            )
        }
        return artists
    }
}
