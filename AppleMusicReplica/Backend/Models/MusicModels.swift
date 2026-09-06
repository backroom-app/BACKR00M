import Foundation

// Backend domain models. Plain `Sendable` values on purpose: UI and every
// service talk to these, never to MusicKit or AVFoundation types directly.

/// A track playable by the app. Local files only (Apple Music was scrapped).
/// Codable so the metadata database can persist it between launches.
struct MediaItem: Identifiable, Hashable, Sendable, Codable {
    /// Stable identifier: "catalog.<id>" for Apple Music, path hash for local.
    let id: String
    let title: String
    let artistName: String
    let albumTitle: String?
    let albumArtistName: String?
    /// Seconds. `nil` when the source could not report a duration.
    let duration: TimeInterval?
    let artworkURL: URL?
    let source: TrackSource
    /// Disc/track numbers read from local-file tags (m4a/ID3). Catalog items
    /// keep these nil; local albums sort their tracks by them.
    var discNumber: Int? = nil
    var trackNumber: Int? = nil
}

/// Where a track's audio comes from. Apple Music catalog streaming was
/// scrapped — everything plays from a local file now.
enum TrackSource: Hashable, Sendable, Codable {
    case localFile(fileURL: URL)
}

// MARK: - Lyrics

struct LyricLine: Identifiable, Hashable, Sendable {
    let id = UUID()
    /// `nil` = unsynced (static) line, e.g. embedded plain-text lyrics.
    let time: TimeInterval?
    let text: String
}

struct Lyrics: Hashable, Sendable {
    let lines: [LyricLine]
    var isSynced: Bool { lines.contains { $0.time != nil } }
}

// MARK: - Last.fm

/// One play that may be submitted to Last.fm. `timestamp` = play session start.
struct ScrobbleItem: Codable, Equatable, Sendable {
    let artist: String
    let track: String
    let album: String?
    let albumArtist: String?
    let timestamp: Date
    /// Seconds (used for the optional `duration` param on updateNowPlaying).
    let duration: TimeInterval?
}
