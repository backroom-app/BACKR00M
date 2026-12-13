import Foundation

enum LibraryHit<Album: Identifiable & Sendable>: Identifiable, Sendable where Album.ID == String {
    case album(Album)
    case song(MediaItem)

    var id: String {
        switch self {
        case .album(let album): "album \(album.id)"
        case .song(let song): "song \(song.id)"
        }
    }
}
