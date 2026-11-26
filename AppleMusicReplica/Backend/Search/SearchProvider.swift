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

    var subtitle: String {
        switch self {
        case .itunes: return "Apple's public search API — no key, no account"
        case .deezer: return "Deezer's public API — no key, no account"
        case .youtube: return "Full-length audio via a source module you add"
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
    case lossless = 3
    case localFile = 4

    static func < (lhs: AudioQuality, rhs: AudioQuality) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    var bitrateLabel: String {
        switch self {
        case .preview: return "preview"
        case .lossyLow: return "~130 kbps"
        case .lossless: return "lossless"
        case .localFile: return "local"
        }
    }

    var nominalBitrate: Int {
        switch self {
        case .preview: return 32_000
        case .lossyLow: return 131_328
        case .lossless: return 1_411_200
        case .localFile: return .max
        }
    }
}

struct ProviderHealth: Sendable, Equatable {
    var lastSuccess: Date?
    var lastFailure: Date?
    var consecutiveFailures = 0
    var lastError: String?
    var benchedUntil: Date?

    static let healthy = ProviderHealth()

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

    var id: String { "album.\(provider.rawValue):\(albumID)" }

    var primaryArtistName: String { CatalogMerge.leadingArtist(artistName) }

    var metadataPriority: Int { provider.metadataPriority }

    var subtitle: String {
        var parts = [artistName]
        if let year { parts.append(String(year)) }
        if let trackCount { parts.append("\(trackCount) song\(trackCount == 1 ? "" : "s")") }
        return parts.joined(separator: " · ")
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

    private static var cacheDir: URL {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ArtistLogos", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }

    static func cachedFile(artistID: String) -> URL? {
        let url = cacheDir.appendingPathComponent("\(artistID).png")
        return (try? url.checkResourceIsReachable()) == true ? url : nil
    }

    static func fetchPNG(from template: URL,
                         sourceHeight: Int?,
                         artistID: String) async -> URL? {
        guard template.host?.hasSuffix("mzstatic.com") == true else { return nil }
        let height = max(1, sourceHeight ?? 314)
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

protocol SearchProvider: Sendable {
    var id: SearchProviderID { get }

    func search(_ query: String, limit: Int) async throws -> [MediaItem]

    func searchAlbums(_ query: String, limit: Int) async throws -> [OnlineAlbum]

    func albumTracks(_ album: OnlineAlbum) async throws -> [MediaItem]

    func artistSongs(_ artistID: String) async throws -> [MediaItem]

    func artistAlbums(_ artistID: String) async throws -> [OnlineAlbum]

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

enum SearchHTTP {
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 8
        configuration.timeoutIntervalForResource = 12
        configuration.httpAdditionalHeaders = ["User-Agent": "Backroom/1.0 (iOS)"]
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

    static func upsizedArtwork(_ raw: String?, scaleUpFrom: String, to: String) -> URL? {
        guard var text = raw, !text.isEmpty else { return nil }
        if text.contains(scaleUpFrom) {
            text = text.replacingOccurrences(of: scaleUpFrom, with: to)
        }
        return URL(string: text)
    }

    static func artworkSized(_ raw: String?, to size: Int) -> URL? {
        guard var text = raw, !text.isEmpty else { return nil }
        if text.contains("{w}") || text.contains("{h}")
            || text.contains("%7Bw%7D") || text.contains("%7Bh%7D") {
            text = text.replacingOccurrences(of: "{w}", with: "\(size)")
                .replacingOccurrences(of: "{h}", with: "\(size)")
                .replacingOccurrences(of: "%7Bw%7D", with: "\(size)")
                .replacingOccurrences(of: "%7Bh%7D", with: "\(size)")
                .replacingOccurrences(of: "%7bW%7d", with: "\(size)")
            return URL(string: text)
        }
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

extension MediaItem {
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
        case .catalogTrack:
            return .lossyLow
        }
    }

    var audioSourceLabel: String {
        switch source {
        case .localFile, .moduleTrack, .createTrack:
            return sourceLabel
        case .catalogTrack:
            return SearchProviderID.youtube.displayName
        }
    }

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
