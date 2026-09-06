import Foundation
import MusicKit
import MusadoraKit

/// Apple Music catalog lookups through MusadoraKit, mapped onto our domain
/// models. All calls throw when the MusicKit capability/token isn't set up
/// (MusicKit surfaces that as its own error; the UI shows a friendly reason).
///
/// NOTE: our app also defines `Song`/`Album`/`MediaItem` (the old replica models),
/// so MusicKit types are written fully-qualified everywhere.
enum CatalogService {
    static func search(_ term: String, limit: Int = 25) async throws
        -> (songs: [MediaItem], albums: [AlbumRecord]) {
        let response = try await MCatalog.search(
            for: term, types: [.songs, .albums], limit: limit
        )
        return (
            songs: response.songs.map { MediaItem(song: $0) },
            albums: response.albums.map { AlbumRecord(album: $0) }
        )
    }

    /// Full album incl. its tracks (fetches the `.tracks` relationship).
    static func album(withID id: String) async throws -> AlbumRecord {
        let album = try await MCatalog.album(id: MusicItemID(id), fetch: [.tracks])
        return AlbumRecord(album: album)
    }

    /// A single catalog `Song` for handing to the MusicKit player.
    static func song(withID id: String) async throws -> MusicKit.Song {
        try await MCatalog.song(id: MusicItemID(id))
    }
}

// MARK: - Mapping (MusicKit → domain)

extension MediaItem {
    init(song: MusicKit.Song) {
        self.init(
            id: "catalog.\(song.id.rawValue)",
            title: song.title,
            artistName: song.artistName,
            albumTitle: song.albumTitle,
            albumArtistName: nil,
            duration: song.duration,
            artworkURL: song.artwork?.url(width: 600, height: 600),
            source: .appleMusic(catalogID: song.id.rawValue)
        )
    }

    /// Album `.tracks` relationships surface as `MusicKit.Track` (iOS 26).
    init(track: MusicKit.Track) {
        self.init(
            id: "catalog.\(track.id.rawValue)",
            title: track.title,
            artistName: track.artistName,
            albumTitle: track.albumTitle,
            albumArtistName: nil,
            duration: track.duration,
            artworkURL: track.artwork?.url(width: 600, height: 600),
            source: .appleMusic(catalogID: track.id.rawValue)
        )
    }
}

extension AlbumRecord {
    init(album: MusicKit.Album) {
        self.init(
            id: "catalog.\(album.id.rawValue)",
            title: album.title,
            artistName: album.artistName,
            artworkURL: album.artwork?.url(width: 600, height: 600),
            tracks: album.tracks?.map { MediaItem(track: $0) } ?? []
        )
    }
}
