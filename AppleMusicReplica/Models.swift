import Foundation

struct Song: Identifiable, Hashable {
    let id = UUID()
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
    /// disc tag — albums whose songs are all `nil` render as a flat list with
    /// no "Disc N" headers (Apple's rule: headers appear only when the
    /// metadata exists, lowest disc first when it does).
    var discNumber: Int?
    /// Asset-catalog name of this song's cover art (the background palette
    /// and every artwork display derive from this).
    var artworkName: String = "CoverArt"
}

struct Album: Identifiable {
    let id = UUID()
    let title: String
    let artists: String
    let metadata: String
    let songs: [Song]
    /// Real cover art (local file URL or catalog URL). `nil` falls back to
    /// the bundled "CoverArt" asset used by the samples/previews.
    var artworkURL: URL? = nil

    var footerText: String {
        let count = songs.count
        let totalMinutes = songs.reduce(0) { $0 + $1.durationSeconds } / 60
        let songLabel = count == 1 ? "song" : "songs"
        return "\(count) \(songLabel), \(totalMinutes) minutes"
    }

    /// True when the album is genuinely multi-disc (some song on disc 2+).
    /// Songs tagged disc 1 alone render as a flat list — Apple Music hides
    /// a solitary "Disc 1" header.
    var hasDiscs: Bool { songs.contains { ($0.discNumber ?? 1) > 1 } }

    /// Songs grouped by disc, lowest first. Only meaningful when `hasDiscs`.
    var discGroups: [(disc: Int, songs: [Song])] {
        Dictionary(grouping: songs) { $0.discNumber ?? 1 }
            .map { (disc: $0.key, songs: $0.value.sorted { $0.number < $1.number }) }
            .sorted { $0.disc < $1.disc }
    }
}

extension Album {
    static let sample = Album(
        title: "16*29",
        artists: "Playboi Carti, Lil Uzi Vert, Gunna",
        metadata: "Hip-Hop/Rap • 2023",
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
        metadata: "Hip-Hop/Rap • 2024",
        songs: [
            Song(number: 1, title: "Bankroll", durationSeconds: 200, discNumber: 1),
            Song(number: 2, title: "Big Bank", durationSeconds: 210, discNumber: 1),
            Song(number: 17, title: "Watch (feat. Travis Scott)", durationSeconds: 240, discNumber: 1),
            Song(number: 18, title: "Evil J0rdan", durationSeconds: 190, discNumber: 2),
            Song(number: 19, title: "OPM", durationSeconds: 185, discNumber: 2)
        ]
    )
}
