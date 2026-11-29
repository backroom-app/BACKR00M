import Foundation
import UIKit

enum SearchQuery {
    static let minimumLength = 2
}

enum SearchProviderID: String, CaseIterable, Sendable, Codable {
    case itunes
    case deezer
    case youtube

    var displayName: String {
        switch self {
        case .itunes: return "Apple Music"
        case .deezer: return "Deezer"
        case .youtube: return "YouTube Music"
        }
    }

    var metadataPriority: Int {
        switch self {
        case .itunes: return 0
        case .deezer: return 1
        case .youtube: return 2
        }
    }
}

enum AudioQuality: Int, Comparable, Sendable {
    case preview = 0
    case lossyLow = 1
    case localFile = 4

    static func < (lhs: AudioQuality, rhs: AudioQuality) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

struct ProviderHealth: Sendable, Equatable {
    var lastSuccess: Date?
    var lastFailure: Date?
    var consecutiveFailures = 0
    var lastError: String?
    var benchedUntil: Date?

    static let healthy = ProviderHealth()

    var isBenched: Bool { isBenched(at: Date()) }

    func isBenched(at now: Date) -> Bool {
        guard let until = benchedUntil else { return false }
        return until > now
    }

    static let failuresBeforeBench = 3
    static let benchSeconds: TimeInterval = 60

    mutating func recordFailure(_ error: String, at now: Date) {
        lastFailure = now
        consecutiveFailures += 1
        lastError = error
        if consecutiveFailures >= Self.failuresBeforeBench {
            benchedUntil = now.addingTimeInterval(Self.benchSeconds)
            consecutiveFailures = 0
        }
    }
}

struct OnlineAlbum: Identifiable, Hashable, Sendable, Codable {
    let provider: SearchProviderID
    let albumID: String
    let title: String
    let artistName: String
    let artworkURL: URL?
    let trackCount: Int?
    let year: Int?
    var isExplicit: Bool = false
    var collectionType: String? = nil
    var artistID: String? = nil
    var versions: [OnlineAlbum]? = nil

    var id: String { "album.\(provider.rawValue):\(albumID)" }

    var metadataPriority: Int { provider.metadataPriority }

    var subtitle: String {
        var parts = [artistName]
        if let year { parts.append(String(year)) }
        if let trackCount { parts.append("\(trackCount) song\(trackCount == 1 ? "" : "s")") }
        return parts.joined(separator: " · ")
    }

    static func editions(_ albums: [OnlineAlbum]) -> [OnlineAlbum] {
        let distinct = AlbumEditions.distinct(albums, title: \.title, artist: \.artistName, isExplicit: \.isExplicit,
                                              source: \.provider.rawValue)
        return AlbumEditions.group(distinct, title: \.title, artists: { LibraryAlbumIndex.artistKeys($0.artistName) },
                                   trackCount: \.trackCount, id: \.id, editionKey: AlbumEditionKey.key).map { list in
            var kept = list[0]
            kept.versions = list.count > 1 ? list.map { var plain = $0; plain.versions = nil; return plain } : nil
            return kept
        }
    }
}

struct OnlineArtist: Identifiable, Hashable, Sendable {
    let provider: SearchProviderID
    let artistID: String
    let name: String
    let artworkURL: URL?
    let subtitle: String

    var id: String { "artist.\(provider.rawValue):\(artistID)" }
}

struct OnlineVideo: Identifiable, Hashable, Sendable, Codable {
    let provider: SearchProviderID
    let videoID: String
    let title: String
    let artworkURL: URL?
    let year: Int?
    let url: URL?

    var id: String { "video.\(provider.rawValue):\(videoID)" }
}

enum ArtistLogo {
    static let bundled: [String: String] = [:]

    static func imageName(for artistName: String) -> String? {
        bundled[CatalogMerge.matchKey(title: artistName, artist: "")]
    }

    private static let fallbackLogoHeight = 314

    private static var cacheDir: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ArtistLogos", isDirectory: true)
    }

    static func cachedFile(artistID: String) -> URL? {
        let url = cacheDir.appendingPathComponent("\(artistID).png")
        return (try? url.checkResourceIsReachable()) == true ? url : nil
    }

    static func fetchPNG(from template: URL,
                         sourceHeight: Int?,
                         artistID: String) async -> URL? {
        guard template.host?.hasSuffix("mzstatic.com") == true else { return nil }
        let height = max(1, sourceHeight ?? fallbackLogoHeight)
        guard let url = SearchHTTP.filled(template.absoluteString, width: 1200, height: height, format: "png") else { return nil }
        guard let (data, response) = try? await URLSession.shared.data(from: url),
              let http = response as? HTTPURLResponse,
              http.statusCode == 200,
              UIImage(data: data) != nil else {
            return nil
        }
        try? FileManager.default.createDirectory(at: cacheDir, withIntermediateDirectories: true)
        let file = cacheDir.appendingPathComponent("\(artistID).png")
        guard (try? data.write(to: file, options: .atomic)) != nil else { return nil }
        return file
    }
}

protocol SearchProvider: Sendable {
    var id: SearchProviderID { get }

    func search(_ query: String, limit: Int) async throws -> [MediaItem]

    func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum]

    func albumTracks(_ album: OnlineAlbum) async throws -> [MediaItem]

    func artistSongs(_ artistID: String) async throws -> [MediaItem]

    func artistAlbums(_ artistID: String) async throws -> [OnlineAlbum]

    func artistVideos(_ artistID: String) async throws -> [OnlineVideo]
}

enum SearchError: LocalizedError {
    case badStatus(Int)
    case malformed(String)
    case timedOut
    case unavailable(String)

    var errorDescription: String? {
        switch self {
        case .badStatus: return "The music service sent back an error. Try again later."
        case .malformed: return "The music service sent an answer the app couldn't read."
        case .timedOut: return "The music service took too long to answer."
        case .unavailable(let what): return "\(what) isn't available right now."
        }
    }

    var logDetail: String {
        switch self {
        case .badStatus(let code): return "HTTP \(code)"
        case .malformed(let what): return "unexpected response (\(what))"
        case .timedOut: return "timed out"
        case .unavailable(let what): return "\(what) unavailable"
        }
    }
}

extension URLComponents {
    var plusSafeQuery: String? { percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B") }

    var plusSafeURL: URL? {
        var copy = self
        copy.percentEncodedQuery = plusSafeQuery
        return copy.url
    }
}

enum SearchHTTP {
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 8
        configuration.timeoutIntervalForResource = 12
        configuration.httpAdditionalHeaders = ["User-Agent": "Backroom/1.0 (iOS)"]
        return URLSession(configuration: configuration)
    }()

    static func jsonObject(_ url: URL) async throws -> Any {
        var request = URLRequest(url: url)
        request.timeoutInterval = 8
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

    static func filled(_ template: String, width: Int, height: Int, format: String = "jpg") -> URL? {
        let decoded = template.removingPercentEncoding ?? template
        return URL(string: decoded
            .replacingOccurrences(of: "{w}", with: String(width))
            .replacingOccurrences(of: "{h}", with: String(height))
            .replacingOccurrences(of: "{c}", with: "bb")
            .replacingOccurrences(of: "{f}", with: format))
    }

    static func artworkSized(_ raw: String?, to size: Int) -> URL? {
        guard var text = raw, !text.isEmpty else { return nil }
        if let decoded = text.removingPercentEncoding, decoded.contains("{w}") || decoded.contains("{h}") {
            return filled(decoded, width: size, height: size)
        }
        let token = #/([0-9]{1,5})x([0-9]{1,5})([a-z]{2}(?:-[0-9]{1,3})?\.(?:jpg|jpeg|png|webp))/#
        guard let match = text.matches(of: token).last,
              let width = Double(match.1), let height = Double(match.2),
              width > 0, height > 0 else { return URL(string: text) }
        let factor = Double(size) / max(width, height)
        guard factor > 1 else { return URL(string: text) }
        let grown = "\(Int((width * factor).rounded()))x\(Int((height * factor).rounded()))\(match.3)"
        text.replaceSubrange(match.range, with: grown)
        return URL(string: text)
    }
}

extension MediaItem {
    static func catalog(
        provider: SearchProviderID,
        trackID: String,
        title: String,
        artist: String,
        album: String?,
        albumArtist: String? = nil,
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
            albumArtistName: albumArtist ?? artist,
            duration: duration,
            artworkURL: artworkURL,
            source: .catalogTrack(provider: provider.rawValue,
                                  trackID: trackID,
                                  streamURL: streamURL),
            genre: genre,
            year: year
        )
    }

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

    var audioQuality: AudioQuality {
        switch source {
        case .localFile, .createTrack:
            return .localFile
        case .moduleTrack:
            return .lossyLow
        case .catalogTrack(let provider, _, _):
            return isMusicVideo || MediaItem.isTrackerProvider(provider) ? .lossyLow : .preview
        }
    }

    var sourceIdentity: String {
        switch source {
        case .localFile: return "local"
        case .createTrack: return "create"
        case .moduleTrack(let moduleID, _): return "module.\(moduleID)"
        case .catalogTrack(let provider, _, _): return "catalog.\(provider)"
        }
    }

    static func moduleLabel(_ moduleID: String, names: [String: String]) -> String {
        let lowered = moduleID.lowercased()
        if lowered.contains("youtube") || lowered.contains("ytm") {
            return SearchProviderID.youtube.displayName
        }
        return names[moduleID] ?? moduleID
    }

    @MainActor
    var sourceLabel: String {
        switch source {
        case .localFile:
            return "Library"
        case .createTrack:
            return "Create"
        case .moduleTrack(let moduleID, _):
            let names = Dictionary(ModuleRegistry.shared.installed.map { ($0.moduleID, $0.name) }) { first, _ in first }
            return Self.moduleLabel(moduleID, names: names)
        case .catalogTrack(let provider, _, _):
            return SearchProviderID(rawValue: provider)?.displayName ?? provider
        }
    }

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

    var primaryArtistName: String { CatalogMerge.leadingArtist(artistName) }
}

enum SearchRelevance {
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
}
