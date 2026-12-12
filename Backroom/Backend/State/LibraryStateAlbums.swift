import Foundation

extension LibraryState {
    func holdingAlbum(of track: MediaItem) -> LocalAlbum? {
        if let own = holdingAlbum(ofSong: track.id) { return own }
        let key = MediaLibrary.groupingKey(for: track)
        guard !key.isEmpty else { return nil }
        return albums[LocalAlbum.id(forKey: key)]
    }
}
