import Foundation

struct Song: Identifiable, Hashable {
    /// Stable across rebuilds (was a fresh UUID each time, so every rebuild tore
    /// down and recreated every row). The backend id when there is one.
    var id: String { rowID ?? trackKey }
    var trackKey: String { sourceID.map { "s:\($0)" } ?? "n:\(discNumber ?? 0):\(number):\(title)" }
    let number: Int
    let title: String
    let durationSeconds: Int
    /// Index of this song inside its source album/queue (set by
    /// AlbumPresentation when building from backend MediaItems) so the traced
    /// UI can map a tapped row back to a playable track.
    var backendIndex: Int? = nil
    /// Backend MediaItem id — used for per-song favorites. nil for samples.
    var sourceID: String? = nil
    /// Disc number from the file's metadata tag. `nil` = the file carries no
    /// disc tag — "Disc N" headers appear only when the album carries 2+
    /// DISTINCT real disc tags (see `AlbumSection.groups(of:)`).
    var discNumber: Int?
    /// True when the file carries NO track-number tag: the row's number
    /// column renders BLANK (the reference app never guesses a position for
    /// untagged files) and the song sorts to the end of the album — its own
    /// trailing "Unsorted" section when numbered songs exist (see
    /// `AlbumSection.groups(of:)`). The fallback `number` is still computed
    /// so ordering and sorting stay well-defined.
    var unnumbered: Bool = false
    /// True when the same song (normalized title + artist, case- and
    /// diacritic-folded) also exists in ANOTHER album — draws the small
    /// yellow warning left of the row's 3-dot menu and the duplicate entries
    /// in that menu (see MediaLibrary's duplicate queries).
    var isDuplicate: Bool = false
    /// Asset-catalog name of this song's cover art (the background palette
    /// and every artwork display derive from this).
    var artworkName: String = "CoverArt"
    /// The row's own cover (local file URL). Set for backend-backed songs;
    /// nil for catalog/sample rows. Only the disc section headers read it
    /// (per-disc thumbnails) — song rows never draw it.
    var artworkURL: URL? = nil
    /// True while an album's tracklist is still in flight. The row is drawn
    /// as an empty shell at its final height — a row the user can see but
    /// cannot tap or play, so the album opens instantly and fills in.
    var pending: Bool = false
    /// Content advisory for the row's inline [E] badge. Catalog tracks carry
    /// it (`trackExplicitness == "explicit"`); local files default false.
    var isExplicit: Bool = false
    /// Per-track artist line, shown UNDER the title only when it differs
    /// from the album's artist (the reference app's feature rule: no subtitle
    /// when the track is just the album artist, "Album Artist & Feature" when
    /// it isn't). Nil = same as album = no subtitle.
    var artists: String? = nil
    /// True when the row is a music video, not a song: draws the tv icon in
    /// the number column instead of the track number.
    var isMusicVideo: Bool = false
    var previewOnly: Bool = false
    var videoBackendIndex: Int? = nil
    /// True when this track already plays from disk — a local library file,
    /// or a streaming track that has been downloaded (the remote->local
    /// index). Draws the reference app's offline disc left of the row's dots
    /// and counts the album as downloaded in the header.
    var isOffline: Bool = false
    var coverInRow: Bool = false
    var deluxeExtra: Bool = false
    var rowID: String? = nil
    var item: MediaItem? = nil

    static func rows(_ songs: [Song]) -> [Song] {
        let ids = ListRowIDs.distinct(songs.map(\.trackKey))
        return zip(songs, ids).map { song, id in
            var row = song
            row.rowID = id == song.trackKey ? nil : id
            return row
        }
    }
}

struct Album: Identifiable {
    let id = UUID()
    let title: String
    let artists: String
    let metadata: String
    let songs: [Song]
    /// Editorial description (catalog pages). Nil = no description block.
    /// Local library albums carry none, so their header is unchanged.
    var description: String? = nil
    /// Real cover art (local file URL or catalog URL). `nil` falls back to
    /// the bundled "CoverArt" asset used by the samples/previews.
    var artworkURL: URL? = nil
    /// "Genre · Year" subtitle from the files' tags (catalog payloads).
    /// Nil = untagged: the header draws a shell in that slot until
    /// metadata exists, never the counts line (counts live in the footer).
    var genreLine: String? = nil
    /// Majority audio quality of the album's own files (nil = nothing scanned).
    var quality: AlbumQuality? = nil

    var footerText: String {
        let count = songs.count
        let totalMinutes = songs.reduce(0) { $0 + SongLength.whole(TimeInterval($1.durationSeconds)) } / 60
        let songLabel = count == 1 ? "song" : "songs"
        return "\(count) \(songLabel), \(totalMinutes) minutes"
    }

    /// The album screen's song-list sections (see `AlbumSection.groups(of:)`).
    /// Replaces the old `hasDiscs`/`discGroups` pair, which forced every
    /// unnumbered song under "Disc 1" (`discNumber ?? 1`) and re-sorted rows
    /// by their fallback number — fighting both the unnumbered rule and the
    /// backend's own ordering.
    var sections: [AlbumSection] { AlbumSection.groups(of: songs) }

    /// Copy of the album whose songs carry `isDuplicate` for every source id
    /// in `sourceIDs` (the yellow row badge; see MediaLibrary's duplicate
    /// queries). All other fields pass through untouched.
    func markingDuplicates(_ sourceIDs: Set<String>) -> Album {
        var songs = self.songs
        for index in songs.indices {
            if let sourceID = songs[index].sourceID, sourceIDs.contains(sourceID) {
                songs[index].isDuplicate = true
            }
        }
        return Album(title: title, artists: artists, metadata: metadata,
                     songs: songs, description: description,
                     artworkURL: artworkURL, genreLine: genreLine, quality: quality)
    }
}

/// One renderable block of an album's song list. `header` is the section's
/// title row: `nil` for the headerless flat list, "Disc N" for a real disc
/// group, "Unsorted" for the trailing unnumbered group.
struct AlbumSection: Identifiable {
    /// Stable identity across re-renders ("flat", "disc-1", "unsorted").
    let id: String
    /// Header text; `nil` renders no header row at all.
    let header: String?
    /// The rows, in display order.
    let songs: [Song]

    /// The album screen's sections, per the reference app's rules:
    /// - Songs WITHOUT a track-number tag are unnumbered and sort to the END
    ///   of the album, title-ordered among themselves. The backend already
    ///   orders them that way; this grouping preserves whatever order it is
    ///   given (it never re-sorts).
    /// - "Disc N" headers appear ONLY when the album carries 2+ DISTINCT real
    ///   disc tags. A solitary "Disc 1" — or none at all — stays flat.
    /// - Unnumbered songs form their own LAST section, headered "Unsorted",
    ///   but only alongside numbered songs; an all-unnumbered album is a
    ///   flat, headerless list.
    static func groups(of all: [Song]) -> [AlbumSection] {
        let songs = all.filter { !$0.deluxeExtra }
        let deluxe = all.filter(\.deluxeExtra)
        let numbered = songs.filter { !$0.unnumbered }
        let unnumbered = songs.filter { $0.unnumbered }
        var groups: [AlbumSection] = []
        // Disc 0 is not a disc (taggers write 0 for "unset"). Counting it as
        // one invented a "Disc 0" section — I AM MUSIC [V3] carries two files
        // tagged 0 against one tagged 1, which used to split the album.
        let discTags = Set(numbered.compactMap { song -> Int? in
            guard let d = song.discNumber, d > 0 else { return nil }
            return d
        })
        if discTags.count >= 2 {
            // Numbered songs without a disc tag of their own join the lowest
            // tagged disc (the reference app treats an untagged disc as the first one).
            let baseDisc = discTags.min() ?? 1
            for disc in discTags.sorted() {
                groups.append(AlbumSection(
                    id: "disc-\(disc)", header: "Disc \(disc)",
                    songs: numbered.filter { max(1, $0.discNumber ?? baseDisc) == disc }))
            }
        } else if !numbered.isEmpty {
            groups.append(AlbumSection(id: "flat", header: nil, songs: numbered))
        }
        if !unnumbered.isEmpty {
            if numbered.isEmpty {
                // All-unnumbered album: one flat list, no headers anywhere.
                groups = [AlbumSection(id: "flat", header: nil, songs: unnumbered)]
            } else {
                groups.append(AlbumSection(id: "unsorted", header: "Unsorted",
                                           songs: unnumbered))
            }
        }
        if !deluxe.isEmpty {
            groups.append(AlbumSection(id: "deluxe", header: "Deluxe", songs: deluxe))
        }
        return groups
    }
}

extension Album {
    static let sample = Album(
        title: "16*29",
        artists: "Playboi Carti, Lil Uzi Vert, Gunna",
        metadata: "Hip-Hop/Rap · 2023",
        songs: [
            Song(number: 1, title: "Might (feat. Gunna)", durationSeconds: 360),
            Song(number: 2, title: "Stop Breathing", durationSeconds: 215,
                 artworkName: "CoverArt2020"),
            Song(number: 3, title: "Neon Lights", durationSeconds: 198),
            Song(number: 4, title: "Hollywood Heart", durationSeconds: 184),
            Song(number: 5, title: "Pain 1993 (feat. All Stars)", durationSeconds: 221),
            Song(number: 6, title: "No Hook", durationSeconds: 187),
            Song(number: 7, title: "Demon Time", durationSeconds: 176)
        ]
    )

    /// Multi-disc sample: songs 1-17 on Disc 1, 18-19 on Disc 2 — mirrors the
    /// "with disc" trace (Bankroll, Big Bank). All songs tagged → Disc headers.
    static let multiDiscSample = Album(
        title: "16*29",
        artists: "Playboi Carti, Lil Uzi Vert",
        metadata: "Hip-Hop/Rap · 2024",
        songs: [
            Song(number: 1, title: "Bankroll", durationSeconds: 200, discNumber: 1),
            Song(number: 2, title: "Big Bank", durationSeconds: 210, discNumber: 1),
            Song(number: 17, title: "Watch (feat. Travis Scott)", durationSeconds: 240, discNumber: 1),
            Song(number: 18, title: "Evil J0rdan", durationSeconds: 190, discNumber: 2),
            Song(number: 19, title: "OPM", durationSeconds: 185, discNumber: 2)
        ]
    )
}
