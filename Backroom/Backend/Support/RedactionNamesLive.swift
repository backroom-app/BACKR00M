import Foundation

extension RedactionNames {
    @MainActor
    static func current() -> RedactionNames {
        var titles = Set<String>()
        for song in LibraryState.shared.songs.values {
            titles.insert(song.title)
            titles.insert(song.artistName)
            if let album = song.albumTitle { titles.insert(album) }
            if let albumArtist = song.albumArtistName { titles.insert(albumArtist) }
        }
        for playlist in PlaylistStore.shared.playlists {
            titles.insert(playlist.name)
        }
        var people: [String] = []
        if let lastFM = LastFMClient.storedSession()?.username { people.append(lastFM) }
        return RedactionNames(titles: Array(titles), people: people)
    }
}
