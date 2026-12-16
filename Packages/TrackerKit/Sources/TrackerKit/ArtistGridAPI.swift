import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Image formats offered by the Tracker asset CDN.
public enum AssetFormat: String, Sendable, CaseIterable {
    case webp, jpg, jxl
}

/// Async client for tracker services. It has no built-in addresses: the app configures
/// `shared` from its tracker modules: a catalog module's addresses (catalog CSV, tracker API
/// base, asset base) and every module that reads trackers itself (`sources`). Unconfigured,
/// every fetch throws `.unavailable` and images are nil.
///
/// Responses are cached with ETag revalidation (memory + disk). Tracker payloads
/// can be multiple megabytes, so prefer the per-tab / per-gid endpoints when you
/// only need one tab.
public actor TrackerAPI {
    public struct Configuration: Sendable {
        public var trackerBaseURL: URL?
        public var artistsCSVURL: URL?
        public var assetsBaseURL: URL?
        /// Modules that read trackers themselves, in the user's module order.
        public var sources: [TrackerSource]
        public var userAgent: String

        /// Seconds the artist catalog is served from cache **without any network request**.
        public var catalogFreshness: TimeInterval

        /// Seconds a tracker is served from cache **without any network request**.
        public var trackerFreshness: TimeInterval

        public init(
            trackerBaseURL: URL? = nil,
            artistsCSVURL: URL? = nil,
            assetsBaseURL: URL? = nil,
            sources: [TrackerSource] = [],
            userAgent: String = "TrackerKit/1.0 (iOS)",
            catalogFreshness: TimeInterval = 30 * 60,
            trackerFreshness: TimeInterval = 30 * 60
        ) {
            self.trackerBaseURL = trackerBaseURL
            self.artistsCSVURL = artistsCSVURL
            self.assetsBaseURL = assetsBaseURL
            self.sources = sources
            self.userAgent = userAgent
            self.catalogFreshness = catalogFreshness
            self.trackerFreshness = trackerFreshness
        }
    }

    /// Replaced by the app when a tracker module is added or removed.
    nonisolated(unsafe) public static var shared = TrackerAPI()

    public nonisolated let configuration: Configuration
    private let cache: HTTPCache
    private var read: [String: (data: Data, at: Date)] = [:]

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
        let listing = configuration.sources.filter { $0.artists != nil }
        guard configuration.artistsCSVURL != nil || !listing.isEmpty else { throw TrackerError.unavailable }
        var artists: [Artist] = []
        var failure: Error?
        if configuration.artistsCSVURL != nil {
            do { artists = try await catalogArtists(allowCache: allowCache) } catch { failure = error }
        }
        for source in listing {
            do {
                let listed = try await source.artists?() ?? []
                artists += listed.map { Self.tagged($0, source: source.id) }
            } catch {
                failure = failure ?? error
            }
        }
        if artists.isEmpty, let failure { throw failure }
        return artists
    }

    static func tagged(_ artist: Artist, source: String) -> Artist {
        Artist(name: artist.name, baseName: artist.baseName, sheetId: artist.sheetId, credit: artist.credit,
               linksWork: artist.linksWork, updated: artist.updated, isBest: artist.isBest,
               source: source, imageURL: artist.imageURL)
    }

    private func catalogArtists(allowCache: Bool) async throws -> [Artist] {
        guard let url = configuration.artistsCSVURL else { throw TrackerError.unavailable }
        let data = try await cache.data(
            for: url,
            headers: requestHeaders,
            allowCache: allowCache,
            freshness: configuration.catalogFreshness
        )
        guard let text = String(data: data, encoding: .utf8) else {
            throw TrackerError.decoding("Artists CSV was not valid UTF-8")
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
        guard let base = configuration.trackerBaseURL else { throw TrackerError.unavailable }
        guard let url = URL(string: path, relativeTo: base) else {
            throw TrackerError.invalidURL(path)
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
            throw TrackerError.decoding(String(describing: error))
        }
    }

    /// Convenience: resolve the full tracker for an `Artist` loaded from the catalog.
    public func fetchTracker(for artist: Artist, allowCache: Bool = true) async throws -> V3Response {
        if let id = artist.source {
            guard let source = configuration.sources.first(where: { $0.id == id }) else { throw TrackerError.unavailable }
            return try await read(artist.sheetId, from: source, allowCache: allowCache)
        }
        if configuration.trackerBaseURL != nil {
            return try await fetchTracker(sheetId: artist.sheetId, allowCache: allowCache)
        }
        return try await fetchTracker(link: artist.sheetId, allowCache: allowCache).response
    }

    /// Reads a tracker link (a spreadsheet link or anything a module reads) with the first
    /// module that can read it, in the user's module order.
    public func fetchTracker(link: String, allowCache: Bool = true) async throws -> (response: V3Response, source: String) {
        guard !configuration.sources.isEmpty else { throw TrackerError.unavailable }
        var failure: Error = TrackerError.unavailable
        for source in configuration.sources {
            do {
                return (try await read(link, from: source, allowCache: allowCache), source.id)
            } catch {
                failure = error
            }
        }
        throw failure
    }

    private func read(_ id: String, from source: TrackerSource, allowCache: Bool) async throws -> V3Response {
        let key = source.id + "|" + id
        let data: Data
        if allowCache, let kept = read[key], Date().timeIntervalSince(kept.at) < configuration.trackerFreshness {
            data = kept.data
        } else {
            data = try await source.read(id)
            read[key] = (data, Date())
        }
        do {
            return try Self.decoder.decode(V3Response.self, from: data)
        } catch {
            read[key] = nil
            throw TrackerError.decoding(String(describing: error))
        }
    }

    // MARK: - URLs

    public nonisolated func artistImageURL(for artist: Artist, format: AssetFormat = .webp) -> URL? {
        if let given = artist.imageURL.flatMap(URL.init(string:)), given.scheme == "https" { return given }
        guard artist.source == nil else { return nil }
        let filename = format == .webp ? artist.imageFilename : artist.imageFilename.replacingOccurrences(of: ".webp", with: ".\(format.rawValue)")
        return configuration.assetsBaseURL?
            .appendingPathComponent(format.rawValue)
            .appendingPathComponent(filename)
    }


    // MARK: - Cache control

    public func clearCache() async {
        read = [:]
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
