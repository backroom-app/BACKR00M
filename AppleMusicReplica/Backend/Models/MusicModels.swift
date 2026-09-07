import Foundation

// Backend domain models. Plain `Sendable` values on purpose: UI and every
// service talk to these, never to MusicKit or AVFoundation types directly.

/// A track playable by the app. Local files + module-streamed tracks (8SPINE
/// sources). Codable so the metadata database can persist local rows between
/// launches (module rows are search results, never persisted).
struct MediaItem: Identifiable, Hashable, Sendable, Codable {
    /// Stable identifier: "local.<path>", "module.<moduleID>:<trackID>".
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

/// Where a track's audio comes from. Local files play straight from disk;
/// module tracks identify a track inside an installed 8SPINE source module,
/// whose stream URL the ModuleRegistry resolves right before playback.
enum TrackSource: Hashable, Sendable, Codable {
    case localFile(fileURL: URL)
    case moduleTrack(moduleID: String, trackID: String)

    var isLocalFile: Bool {
        if case .localFile = self { return true }
        return false
    }

    var isModuleTrack: Bool {
        if case .moduleTrack = self { return true }
        return false
    }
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
