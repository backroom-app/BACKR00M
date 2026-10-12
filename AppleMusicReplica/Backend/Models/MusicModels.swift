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
    /// Genre tag ("Hip-Hop/Rap"). The album screen renders it as the first
    /// half of Apple Music's "Genre · Year" subtitle; nil when the file
    /// carries no tag.
    var genre: String? = nil
    /// Release year parsed from the file's date tag (©day / TDRC / TYER /
    /// Vorbis "date"). Nil when the file carries none.
    var year: Int? = nil
    /// File creation date (falls back to modification date). Drives the
    /// Library "Recently Added" rail; nil for catalog tracks and pre-v4 rows.
    var dateAdded: Date? = nil
    /// Content advisory from the catalog (`trackExplicitness == "explicit"`).
    /// Draws the E badge on artist Top Songs; false everywhere unmapped.
    var isExplicit: Bool = false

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

/// Where a track's audio comes from. Local files play straight from disk;
/// module tracks identify a track inside an installed 8SPINE source module,
/// whose stream URL the ModuleRegistry resolves right before playback.
enum TrackSource: Hashable, Sendable, Codable {
    case localFile(fileURL: URL)
    case moduleTrack(moduleID: String, trackID: String)
    /// A hit from one of the app's native catalog providers (Apple/Deezer/
    /// Audius). `streamURL` is what plays — the vendor's public 30-second
    /// preview for Apple/Deezer, the full track for Audius — so these rows are
    /// playable with no module installed and no account. `provider`/`trackID`
    /// stay attached so a later full-length resolver can upgrade the row.
    case catalogTrack(provider: String, trackID: String, streamURL: URL)

    var isLocalFile: Bool {
        if case .localFile = self { return true }
        return false
    }

    var isModuleTrack: Bool {
        if case .moduleTrack = self { return true }
        return false
    }

    var isCatalogTrack: Bool {
        if case .catalogTrack = self { return true }
        return false
    }
}

// MARK: - Lyrics

/// One timed token inside a line. Word-level files (TTML richsync) split a line
/// into these — sometimes further than words, down to syllables — and carry the
/// whitespace that followed each token, so joining a line's words reproduces the
/// line exactly and the pane can light them up one at a time.
struct LyricWord: Identifiable, Hashable, Sendable, Codable {
    let id = UUID()
    let start: TimeInterval
    let end: TimeInterval
    let text: String
}

struct LyricLine: Identifiable, Hashable, Sendable, Codable {
    let id = UUID()
    /// `nil` = unsynced (static) line, e.g. embedded plain-text lyrics.
    let time: TimeInterval?
    let text: String
    /// Empty for line-level synced and plain lyrics; populated for word-level.
    var words: [LyricWord] = []
    /// Genius annotation ("meaning") matched to this line, when the second-pass
    /// `LyricsService.GeniusMeanings` resolve found one. Never set by the
    /// parsers — lyrics render first, meanings arrive later and are stamped
    /// onto the resolved lines. `nil` = unannotated line (tap still seeks).
    var meaning: String? = nil
    /// Auto-translation for this line (QQ's `trans` payload), aligned 1:1
    /// with the lyric lines when the counts match. Shown under the line.
    var translation: String? = nil
}

struct Lyrics: Hashable, Sendable, Codable {
    let lines: [LyricLine]
    var isSynced: Bool { lines.contains { $0.time != nil } }
    /// Word-level timing is a different experience from line-level: the pane can
    /// fill each line as it's sung instead of blinking whole lines.
    var isWordSynced: Bool { lines.contains { !$0.words.isEmpty } }
    /// Which provider answered ("Unison", "QQ Music", "LRCLIB", "File").
    /// Empty for legacy/test values. Set by LyricsService on resolve.
    var source: String = ""
    /// Sibling providers whose text is near-identical (grouped, see
    /// LyricsService.groupCandidates) — "QQ Music • LRCLIB" style credit.
    var altSources: [String] = []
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
