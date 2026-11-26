import Foundation

struct MediaItem: Identifiable, Hashable, Sendable, Codable {
    let id: String
    var title: String
    var artistName: String
    var albumTitle: String?
    var albumArtistName: String?
    var duration: TimeInterval?
    var artworkURL: URL?
    var source: TrackSource
    var discNumber: Int? = nil
    var trackNumber: Int? = nil
    var genre: String? = nil
    var year: Int? = nil
    var dateAdded: Date? = nil
    var isExplicit: Bool = false
    var isrc: String? = nil

    init(
        id: String,
        title: String,
        artistName: String,
        albumTitle: String?,
        albumArtistName: String?,
        duration: TimeInterval?,
        artworkURL: URL?,
        source: TrackSource,
        discNumber: Int? = nil,
        trackNumber: Int? = nil,
        genre: String? = nil,
        year: Int? = nil,
        dateAdded: Date? = nil,
        isExplicit: Bool = false,
        isrc: String? = nil
    ) {
        self.id = id
        self.title = title
        self.artistName = artistName
        self.albumTitle = albumTitle
        self.albumArtistName = albumArtistName
        self.duration = duration
        self.artworkURL = artworkURL
        self.source = source
        self.discNumber = discNumber
        self.trackNumber = trackNumber
        self.genre = genre
        self.year = year
        self.dateAdded = dateAdded
        self.isExplicit = isExplicit
        self.isrc = isrc
    }

    enum CodingKeys: String, CodingKey {
        case id, title, artistName, albumTitle, albumArtistName, duration,
             artworkURL, source, discNumber, trackNumber, genre, year,
             dateAdded, isExplicit, isrc
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        artistName = try c.decode(String.self, forKey: .artistName)
        albumTitle = try c.decodeIfPresent(String.self, forKey: .albumTitle)
        albumArtistName = try c.decodeIfPresent(String.self, forKey: .albumArtistName)
        duration = try c.decodeIfPresent(TimeInterval.self, forKey: .duration)
        artworkURL = try c.decodeIfPresent(URL.self, forKey: .artworkURL)
        source = try c.decode(TrackSource.self, forKey: .source)
        discNumber = try c.decodeIfPresent(Int.self, forKey: .discNumber)
        trackNumber = try c.decodeIfPresent(Int.self, forKey: .trackNumber)
        genre = try c.decodeIfPresent(String.self, forKey: .genre)
        year = try c.decodeIfPresent(Int.self, forKey: .year)
        dateAdded = try c.decodeIfPresent(Date.self, forKey: .dateAdded)
        isExplicit = (try? c.decode(Bool.self, forKey: .isExplicit)) ?? false
        isrc = try c.decodeIfPresent(String.self, forKey: .isrc)
    }

    /// True when this row **is a music video**, not a song.
    ///
    /// Read off the source URL rather than stored, deliberately: `MediaItem` is
    /// Codable and persisted, and Swift's synthesized decoder *throws* on a
    /// missing key instead of falling back to the property's default — so a new
    /// stored field would make every already-saved row undecodable. The URL
    /// says it just as plainly: Apple serves music videos off
    /// `video-ssl.itunes.apple.com` (an m4v — whole video, not the 30 s a song
    /// preview is).
    var isMusicVideo: Bool {
        guard case .catalogTrack(_, _, let streamURL) = source else { return false }
        return streamURL.host?.hasPrefix("video-ssl") == true
    }
}

enum TrackSource: Hashable, Sendable, Codable {
    case localFile(fileURL: URL)
    case moduleTrack(moduleID: String, trackID: String)
    case catalogTrack(provider: String, trackID: String, streamURL: URL)
    case createTrack(trackID: String)

    var isLocalFile: Bool {
        if case .localFile = self { return true }
        return false
    }

    var localFileURL: URL? {
        if case .localFile(let url) = self { return url }
        return nil
    }

    var isModuleTrack: Bool {
        if case .moduleTrack = self { return true }
        return false
    }

    var isCatalogTrack: Bool {
        if case .catalogTrack = self { return true }
        return false
    }

    var isCreateTrack: Bool {
        if case .createTrack = self { return true }
        return false
    }
}

extension MediaItem {
    static func isTrackerProvider(_ provider: String) -> Bool {
        #if DEBUG
        if provider == "artistgrid" { return true }
        #endif
        return provider == "tracker"
    }

    var isTrackerStream: Bool {
        if case .catalogTrack(let provider, _, _) = source { return Self.isTrackerProvider(provider) }
        return false
    }

    var trackerSheetID: String? {
        guard isTrackerStream else { return nil }
        guard let dot0 = id.firstIndex(of: ".") else { return nil }
        let rest = id[id.index(after: dot0)...]
        guard let dot = rest.firstIndex(of: ".") else { return nil }
        let sheet = String(rest[..<dot])
        return sheet.isEmpty ? nil : sheet
    }

    var trackerEraName: String? {
        guard isTrackerStream else { return nil }
        return albumTitle
    }
}

extension MediaItem {
    static let unknownArtist = "Unknown Artist"
    static let unknownAlbum = "Unknown Album"

    static func artistOrUnknown(_ raw: String?) -> String {
        guard let r = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !r.isEmpty else { return unknownArtist }
        return r
    }

    static func coalesce(_ values: String?...) -> String? {
        for v in values {
            if let v, !v.isEmpty { return v }
        }
        return nil
    }

    var displayTitle: String {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? "Unknown Title" : t
    }
    var displayArtist: String { Self.artistOrUnknown(artistName) }

    var localFileURL: URL? { source.localFileURL }
    var displayAlbum: String {
        guard let a = albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines),
              !a.isEmpty else { return Self.unknownAlbum }
        return a
    }
    var displayAlbumArtist: String {
        guard let a = albumArtistName?.trimmingCharacters(in: .whitespacesAndNewlines),
              !a.isEmpty else { return displayArtist }
        return a
    }
}

struct LyricWord: Identifiable, Hashable, Sendable, Codable {
    let id = UUID()
    let start: TimeInterval
    let end: TimeInterval
    let text: String
}

struct LyricLine: Identifiable, Hashable, Sendable, Codable {
    let id = UUID()
    let time: TimeInterval?
    let text: String
    var words: [LyricWord] = []
    var meaning: String? = nil
    var translation: String? = nil
}

struct Lyrics: Hashable, Sendable, Codable {
    let lines: [LyricLine]
    var isSynced: Bool { lines.contains { $0.time != nil } }
    var isWordSynced: Bool { lines.contains { !$0.words.isEmpty } }
    var source: String = ""
    var altSources: [String] = []
}

struct ScrobbleItem: Codable, Equatable, Sendable {
    let artist: String
    let track: String
    let album: String?
    let albumArtist: String?
    let timestamp: Date
    let duration: TimeInterval?
}

extension MediaItem {
    func withArtwork(_ url: URL?) -> MediaItem {
        var copy = self
        copy.artworkURL = url
        return copy
    }
}

enum SourceState: Sendable {
    case localOnly
    case streamed

    static func downloadedPaths() -> Set<String> {
        Set(OfflineDownloadManager.loadRemap().values)
    }
}

extension MediaItem {
    func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState {
        guard let path = source.localFileURL?.path, !downloadedPaths.contains(path) else { return .streamed }
        return .localOnly
    }
}

extension LocalAlbum {
    func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState {
        guard !tracks.isEmpty,
              tracks.allSatisfy({ $0.sourceState(downloadedPaths: downloadedPaths) == .localOnly })
        else { return .streamed }
        return .localOnly
    }
}
