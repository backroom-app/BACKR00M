import Foundation

// Backend domain models. Plain `Sendable` values on purpose: UI and every
// service talk to these, never to MusicKit or AVFoundation types directly.

/// A track playable by the app. Local files + module-streamed tracks (8SPINE
/// sources). Codable so the metadata database can persist local rows between
/// launches (module rows are search results, never persisted).
struct MediaItem: Identifiable, Hashable, Sendable, Codable {
    /// Stable identifier: "local.<path>", "module.<moduleID>:<trackID>".
    let id: String
    /// Mutable only for the launch migration that strips filename `NN -`
    /// debris (parsed rows are otherwise built once by the scanner).
    var title: String
    var artistName: String
    var albumTitle: String?
    var albumArtistName: String?
    /// Seconds. `nil` when the source could not report a duration.
    var duration: TimeInterval?
    var artworkURL: URL?
    var source: TrackSource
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
    /// ISRC (International Standard Recording Code) — one per recording, so
    /// it names the exact take where title+artist only names the song. Feeds
    /// the BiniLyrics fast path (`lrc.red/s/{ISRC}.ttml`), which files Apple
    /// Music's own word-timed TTML under the ISRC with no search involved.
    /// Captured from Deezer payloads (iTunes carries none, verified live),
    /// resolved via Deezer search otherwise. Nil for old rows.
    var isrc: String? = nil

    /// Memberwise init (re-declared because the custom `init(from:)` below
    /// suppresses the synthesized one; every existing call site uses this).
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

    /// Custom decoding ONLY because `isrc` postdates persisted rows: the
    /// synthesized decoder throws on a missing key, which would fail the
    /// whole library file (and `loadEntries` falls back to empty). Every
    /// other field decodes exactly as synthesized would.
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

/// Where a track's audio comes from. Local files play straight from disk;
/// module tracks identify a track inside an installed 8SPINE source module,
/// whose stream URL the ModuleRegistry resolves right before playback.
enum TrackSource: Hashable, Sendable, Codable {
    case localFile(fileURL: URL)
    case moduleTrack(moduleID: String, trackID: String)
    case catalogTrack(provider: String, trackID: String, streamURL: URL)
    /// The user's own upload in the Create tab. No URL is stored: `sign-play`
    /// hands out a fresh, short-lived one each time it plays.
    case createTrack(trackID: String)

    var isLocalFile: Bool {
        if case .localFile = self { return true }
        return false
    }

    /// The disk URL for local files, nil for module/catalog tracks.
    /// (MediaItem forwards this as its own `localFileURL`.)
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

// MARK: - Tracker linkage

/// Streaming rows built from a tracker carry their artist + era:
/// `makeItem` threads the sheet id into `id` ("tracker.<sheetId>.<stableID>")
/// and the era name into `albumTitle`. These computed props recover the link
/// so "Go to Album" can open the artist's tracker and jump to the era — no
/// stored fields, so Codable persistence is untouched.
extension MediaItem {
    /// Provider id for tracker rows. Debug builds also read the old id the owner's library was saved with.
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

// MARK: - Display (single truth for fallbacks)

/// Every screen shows missing metadata the same way. Stored fields stay
/// raw (nil/""); these computed props are what the grid, detail,
/// player, lock screen, and search display — so fallbacks can never
/// disagree again. Constructors that must STORE a non-empty artist
/// (catalog providers) use `artistOrUnknown`.
extension MediaItem {
    static let unknownArtist = "Unknown Artist"
    static let unknownAlbum = "Unknown Album"

    /// Stored-field helper: trims, falling back to "Unknown Artist".
    static func artistOrUnknown(_ raw: String?) -> String {
        guard let r = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !r.isEmpty else { return unknownArtist }
        return r
    }

    /// First non-empty string, or nil. Replaces the
    /// `(x?.isEmpty == false) ? x : y` idiom scattered across the metadata
    /// merges — one spelling, no force-unwraps.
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

    /// Forwards `source.localFileURL` so callers don't pattern-match.
    var localFileURL: URL? { source.localFileURL }
    var displayAlbum: String {
        guard let a = albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines),
              !a.isEmpty else { return Self.unknownAlbum }
        return a
    }
    /// Album-artist line: explicit album artist, else the track artist.
    var displayAlbumArtist: String {
        guard let a = albumArtistName?.trimmingCharacters(in: .whitespacesAndNewlines),
              !a.isEmpty else { return displayArtist }
        return a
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

extension MediaItem {
    /// Same row with a different cover.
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
