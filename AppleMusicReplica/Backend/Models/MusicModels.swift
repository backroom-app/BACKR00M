import Foundation

@propertyWrapper
struct DefaultFalse: Hashable, Sendable, Codable {
    var wrappedValue: Bool
    init(wrappedValue: Bool = false) { self.wrappedValue = wrappedValue }
    init(from decoder: Decoder) throws {
        wrappedValue = (try? decoder.singleValueContainer().decode(Bool.self)) ?? false
    }
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue)
    }
}

extension KeyedDecodingContainer {
    func decode(_ type: DefaultFalse.Type, forKey key: Key) throws -> DefaultFalse {
        try decodeIfPresent(type, forKey: key) ?? DefaultFalse()
    }
}

struct MediaItem: Identifiable, Hashable, Sendable, Codable {
    var id: String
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
    @DefaultFalse var isExplicit: Bool = false
    var isrc: String? = nil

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

    var isStream: Bool {
        switch self {
        case .moduleTrack, .catalogTrack: true
        case .localFile, .createTrack: false
        }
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

    static func trackerID(sheet: String, trackID: String) -> String { "tracker.\(sheet).\(trackID)" }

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

    static let unknownTitle = "Unknown Title"

    static func nonBlank(_ raw: String?) -> String? {
        let text = raw?.trimmingCharacters(in: .whitespacesAndNewlines)
        return text?.isEmpty == false ? text : nil
    }

    static func artistOrUnknown(_ raw: String?) -> String { nonBlank(raw) ?? unknownArtist }

    static func coalesce(_ values: String?...) -> String? {
        for v in values {
            if let v, !v.isEmpty { return v }
        }
        return nil
    }

    var displayTitle: String { Self.nonBlank(title) ?? Self.unknownTitle }
    var displayArtist: String { Self.artistOrUnknown(artistName) }

    var localFileURL: URL? { source.localFileURL }
    var displayAlbum: String { Self.nonBlank(albumTitle) ?? Self.unknownAlbum }
    var displayAlbumArtist: String { Self.nonBlank(albumArtistName) ?? displayArtist }
    var coverArtist: String { albumArtistName ?? artistName }

    var coverDisc: Int { max(1, discNumber ?? 1) }

    static func discNumber(_ raw: Int?) -> Int? {
        raw.flatMap { $0 >= 1 ? $0 : nil }
    }

    var remoteIDs: [String] {
        guard case .catalogTrack(_, let trackID, _) = source, trackID != id else { return [id] }
        return [id, trackID]
    }
}

struct LyricWord: Identifiable, Hashable, Sendable, Codable {
    private enum CodingKeys: String, CodingKey { case start, end, text }
    let id = UUID()
    let start: TimeInterval
    let end: TimeInterval
    let text: String
}

struct LyricLine: Identifiable, Hashable, Sendable, Codable {
    private enum CodingKeys: String, CodingKey { case time, text, words, meaning, translation }
    let id = UUID()
    let time: TimeInterval?
    let text: String
    var words: [LyricWord] = []
    var meaning: String? = nil
    var translation: String? = nil
}

struct Lyrics: Hashable, Sendable, Codable {
    var lines: [LyricLine]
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
