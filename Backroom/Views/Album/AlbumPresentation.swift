import Foundation

/// Bridges backend `MediaItem`s into the traced legacy `Song`/`Album` display
/// models (AlbumDetailView / NowPlayingView were pixel-measured against those
/// shapes), so the polished screens run on real data without being redrawn.
enum AlbumPresentation {
    static func makeSong(from track: MediaItem, index: Int, albumArtists: String? = nil) -> Song {
        let row = rowTitleAndArtists(track: track, albumArtists: albumArtists)
        return Song(
            number: track.trackNumber ?? index + 1,
            title: row.title,
            durationSeconds: SongLength.whole(track.duration),
            backendIndex: index,
            sourceID: track.id,
            // Disc 0 means "unset" (see AlbumSection.groups): legacy rows in
            // the database still carry it.
            discNumber: (track.discNumber ?? 0) > 0 ? track.discNumber : nil,
            // Unnumbered = the FILE carries no track-number tag. Only local
            // files have real tags, so catalog rows keep their positional
            // fallback number (catalog albums are numbered, per the catalog API).
            unnumbered: track.source.isLocalFile && track.trackNumber == nil,
            // The row's own cover (nil for catalog rows). Only used for
            // per-disc section thumbnails — rows never draw it.
            artworkURL: track.artworkURL,
            isExplicit: track.isExplicit,
            // The reference app's feature rule: the subtitle names the track's artists
            // only when they differ from the album's (a bare album-artist
            // track shows no subtitle at all). Nil albumArtists (playlists)
            // always shows the track artist.
            artists: row.artists,
            isMusicVideo: track.listsAsMusicVideo,
            previewOnly: DownloadPlan.isPreviewOnly(track),
            // Already on disk = already downloaded. Local files are offline
            // by definition; catalog tracks are offline only once their
            // download recorded a remote->local path.
            isOffline: track.source.isLocalFile
                || AlbumDownloads.isSaved(track),
            item: track
        )
    }

    private static func pairingVideos(_ songs: [Song]) -> [Song] {
        let pairs = SongVideoPairs.partners(titles: songs.map(\.title), isVideo: songs.map(\.isMusicVideo))
        guard !pairs.isEmpty else { return songs }
        let pairedVideos = Set(pairs.values)
        return songs.indices.compactMap { index in
            guard !pairedVideos.contains(index) else { return nil }
            var song = songs[index]
            if let video = pairs[index] { song.videoBackendIndex = songs[video].backendIndex }
            return song
        }
    }

    private static func rowTitleAndArtists(track: MediaItem, albumArtists: String?)
        -> (title: String, artists: String?) {
        let split = TrackerRules.splitTitleFeature(track.title)
        let host = track.artistName.trimmingCharacters(in: .whitespacesAndNewlines)
        let credited = creditNames(host) + creditNames(split.featured ?? "")
        let album = albumArtists?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let known = Set((album.isEmpty ? creditNames(host) : creditNames(album)).map(creditKey))
        var seen = known
        let guests = credited.filter { seen.insert(creditKey($0)).inserted }
        let guestNames = guests.isEmpty ? nil : guests.joined(separator: ", ")
        guard album.isEmpty, !host.isEmpty else { return (split.title, guestNames) }
        return (split.title, guestNames.map { "\(host), \($0)" } ?? host)
    }

    private static func creditNames(_ credit: String) -> [String] {
        credit
            .replacingOccurrences(of: #"[(\[]\s*with(?=\s)|[,&;/()\[\]]"#, with: " | ",
                                  options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: #"(?:^|\s)(?:featuring|feat\.?|ft\.?)(?=\s)|(?<=\w)\s+(?:and|x|with)(?=\s)"#,
                                  with: " | ", options: [.regularExpression, .caseInsensitive])
            .components(separatedBy: "|")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private static func creditKey(_ name: String) -> String {
        name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
            .filter { !$0.isWhitespace }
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
            let lDisc = max(lhs.element.discNumber ?? 1, 1)
            let rDisc = max(rhs.element.discNumber ?? 1, 1)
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
                          placeholderCount: Int? = nil,
                          fallbackGenreYear: String? = nil) -> Album {
        // Canonical order FIRST: backendIndex — the playback index row taps
        // hand back — must point into the SAME order the rows display.
        let ordered = canonicalOrder(tracks)
        let songs = pairingVideos(ordered.enumerated().map { makeSong(from: $0.element, index: $0.offset, albumArtists: artists) })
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
            artworkURL: artworkURL,
            genreLine: genreLine(tracks: ordered, fallback: fallbackGenreYear)
        )
    }

    /// A playlist is the album screen WITHOUT album semantics: rows are
    /// numbered by their position (1…n, not the file's track tag) and never
    /// show disc headers, because a playlist is an ordered list, not a tagged
    /// album. The album-detail UI is otherwise identical.
    ///
    /// `curator` is the line the album screen puts an artist in. A playlist the
    /// owner made is "By You"; one scraped from the store page names its curator ("Apple
    /// Music Hits"), which is the same thing the reference app's own playlist header shows.
    static func makePlaylistAlbum(name: String,
                                  curator: String = "By You",
                                  artworkURL: URL?,
                                  tracks: [MediaItem]) -> Album {
        let songs = tracks.enumerated().map { index, track in
            let row = rowTitleAndArtists(track: track, albumArtists: nil)
            let albumName = track.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let artistLine = [row.artists ?? "", albumName].filter { !$0.isEmpty }.joined(separator: " · ")
            return Song(
                number: index + 1,
                title: row.title,
                durationSeconds: SongLength.whole(track.duration),
                backendIndex: index,
                sourceID: track.id,
                discNumber: nil, // playlists are always a flat single list
                unnumbered: false, // position-numbered 1…n, never "Unsorted"
                artworkURL: track.artworkURL,
                isExplicit: track.isExplicit,
                // Playlists always name the artist (no album artist to
                // compare against).
                artists: artistLine.isEmpty ? nil : artistLine,
                isMusicVideo: track.listsAsMusicVideo,
                previewOnly: DownloadPlan.isPreviewOnly(track),
                coverInRow: true,
                item: track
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

    /// "Genre · Year" for the header subtitle slot (the reference app's album subtitle):
    /// the files' tags, else `fallback` (the iTunes catalog). Nil when there is
    /// nothing to show. Audio quality is scanned separately (AlbumQuality).
    private static func genreLine(tracks: [MediaItem], fallback: String?) -> String? {
        let genre = tracks.compactMap(\.genre).first { !$0.isEmpty }
        let year = tracks.compactMap(\.year).first
        let parts = [genre, year.map(String.init)].compactMap { $0 }
        return parts.isEmpty ? fallback : parts.joined(separator: " · ")
    }

    private static func metadata(songCount: Int, durations: [TimeInterval]) -> String {
        let minutes = Int(durations.compactMap(SongLength.usable).reduce(0, +) / 60)
        let label = songCount == 1 ? "song" : "songs"
        return "\(songCount) \(label), \(minutes) minutes"
    }

    /// The reference app's album subtitle is "Genre · Year" — a U+00B7 MIDDLE DOT,
    /// not a bullet. The album screen is traced against exactly that string
    /// (its ink is 322px at 11pt semibold, 311px at medium) so the separator
    /// and the trailing year are load-bearing, not cosmetic.
    ///
    /// Both halves come from the files' own tags. A library whose files carry
    /// neither falls back to the song-count/minutes line rather than showing a
    /// dangling separator, and a lone genre or year renders on its own —
    /// the reference app's own treatment when only one is tagged.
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
            // Loaded but untagged: no invented genre/year. The counts
            // line stays (owner call) — missing genre/year is a metadata
            // gap in the files, not a UI problem, so the line keeps
            // showing what is actually known.
            return metadata(songCount: tracks.count,
                            durations: tracks.compactMap(\.duration))
        }
    }
}
