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
            discNumber: track.discNumber
        )
    }

    static func makeAlbum(title: String,
                          artists: String,
                          artworkURL: URL?,
                          tracks: [MediaItem]) -> Album {
        let songs = tracks.enumerated().map { makeSong(from: $0.element, index: $0.offset) }
        return Album(
            title: title,
            artists: artists,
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
}
