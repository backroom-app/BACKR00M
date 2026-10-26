import Foundation

/// Bridges backend `MediaItem`s into the traced legacy `Song`/`Album` display
/// models (AlbumDetailView / NowPlayingView were pixel-measured against those
/// shapes), so the polished screens run on real data without being redrawn.
enum AlbumPresentation {
    static func makeSong(from track: MediaItem, index: Int) -> Song {
        Song(
            number: track.trackNumber ?? index + 1,
            title: track.title,
            durationSeconds: Int((track.duration ?? 0).rounded()),
            backendIndex: index,
            sourceID: track.id,
            discNumber: track.discNumber,
            // Unnumbered = the FILE carries no track-number tag. Only local
            // files have real tags, so catalog rows keep their positional
            // fallback number (catalog albums are numbered, per Apple).
            unnumbered: track.source.isLocalFile && track.trackNumber == nil,
            // The row's own cover (nil for catalog rows). Only used for
            // per-disc section thumbnails — rows never draw it.
            artworkURL: track.artworkURL
        )
    }

    /// Canonical album play order: disc number, then track number, then
    /// title (Finder-style compare); unnumbered rows fall to the END of their
    /// disc (the owner's unnumbered rule) and titles break ties so equal/
    /// absent numbers never scramble. Scan order is the final tiebreak for
    /// stability. Without this the album screen follows the SCANNER's file
    /// enumeration — a fully-tagged album like I AM MUSIC showed its tagged
    /// numbers in a scrambled row order (owner device report).
    static func canonicalOrder(_ tracks: [MediaItem]) -> [MediaItem] {
        tracks.enumerated().sorted { lhs, rhs in
            let lDisc = lhs.element.discNumber ?? 1
            let rDisc = rhs.element.discNumber ?? 1
            if lDisc != rDisc { return lDisc < rDisc }
            switch (lhs.element.trackNumber, rhs.element.trackNumber) {
            case let (l?, r?) where l != r:
                return l < r
            case (nil, _?):
                return false // unnumbered sorts AFTER numbered (owner's rule)
            case (_?, nil):
                return true
            default:
                let byTitle = lhs.element.title.localizedStandardCompare(rhs.element.title)
                if byTitle != .orderedSame { return byTitle == .orderedAscending }
                return lhs.offset < rhs.offset
            }
        }
        .map { $0.element }
    }

    static func makeAlbum(title: String,
                          artists: String,
                          artworkURL: URL?,
                          tracks: [MediaItem],
                          placeholderCount: Int? = nil) -> Album {
        // Canonical order FIRST: backendIndex — the playback index row taps
        // hand back — must point into the SAME order the rows display.
        let ordered = canonicalOrder(tracks)
        let songs = ordered.enumerated().map { makeSong(from: $0.element, index: $0.offset) }
        // An online album can paint before its tracklist lands. `placeholderCount`
        // keeps the row list the height the album says it will be, so the page
        // opens at its final size instead of growing one row at a time. The
        // placeholder rows carry no backendIndex (they cannot be played, and a
        // tap must not be able to address them) and are dropped the moment the
        // real list is handed back with tracks in it.
        let placeholderSongs = (0..<(placeholderCount ?? 0)).map { index in
            Song(number: index + 1, title: "", durationSeconds: 0,
                 backendIndex: nil, sourceID: nil,
                 discNumber: nil, unnumbered: false, pending: true)
        }
        return Album(
            title: title,
            artists: artists,
            metadata: albumMetadata(tracks: ordered,
                                   placeholderCount: songs.isEmpty ? placeholderCount : nil),
            songs: songs.isEmpty ? placeholderSongs : songs,
            artworkURL: artworkURL
        )
    }

    /// A playlist is the album screen WITHOUT album semantics: rows are
    /// numbered by their position (1…n, not the file's track tag) and never
    /// show disc headers, because a playlist is an ordered list, not a tagged
    /// album. The album-detail UI is otherwise identical.
    ///
    /// `curator` is the line the album screen puts an artist in. A playlist the
    /// owner made is "By You"; one scraped from Apple names its curator ("Apple
    /// Music Hits"), which is the same thing Apple's own playlist header shows.
    static func makePlaylistAlbum(name: String,
                                  curator: String = "By You",
                                  artworkURL: URL?,
                                  tracks: [MediaItem]) -> Album {
        let songs = tracks.enumerated().map { index, track in
            Song(
                number: index + 1,
                title: track.title,
                durationSeconds: Int((track.duration ?? 0).rounded()),
                backendIndex: index,
                sourceID: track.id,
                discNumber: nil, // playlists are always a flat single list
                unnumbered: false // position-numbered 1…n, never "Unsorted"
            )
        }
        return Album(
            title: name,
            artists: curator,
            metadata: metadata(songCount: tracks.count,
                               durations: tracks.compactMap(\.duration)),
            songs: songs,
            artworkURL: artworkURL
        )
    }

    private static func metadata(songCount: Int, durations: [TimeInterval]) -> String {
        let minutes = Int(durations.reduce(0, +) / 60)
        let label = songCount == 1 ? "song" : "songs"
        return "\(songCount) \(label), \(minutes) minutes"
    }

    /// Apple Music's album subtitle is "Genre · Year" — a U+00B7 MIDDLE DOT,
    /// not a bullet. The album screen is traced against exactly that string
    /// (its ink is 322px at 11pt semibold, 311px at medium) so the separator
    /// and the trailing year are load-bearing, not cosmetic.
    ///
    /// Both halves come from the files' own tags. A library whose files carry
    /// neither falls back to the song-count/minutes line rather than showing a
    /// dangling separator, and a lone genre or year renders on its own —
    /// Apple's own treatment when only one is tagged.
    private static func albumMetadata(tracks: [MediaItem],
                                      placeholderCount: Int? = nil) -> String {
        let genre = tracks.compactMap(\.genre).first { !$0.isEmpty }
        let year = tracks.compactMap(\.year).first
        switch (genre, year) {
        case let (genre?, year?): return "\(genre) · \(year)"
        case let (genre?, nil): return genre
        case let (nil, year?): return "\(year)"
        case (nil, nil):
            // A still-loading tracklist still gets an honest count line: the
            // album's own song count if we know it, else the durations.
            if let placeholderCount, tracks.isEmpty {
                return metadata(songCount: placeholderCount, durations: [])
            }
            return metadata(songCount: tracks.count,
                            durations: tracks.compactMap(\.duration))
        }
    }
}
