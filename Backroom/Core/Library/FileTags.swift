import Foundation

struct FileTags: Codable, Equatable, Sendable {
    var title: String
    var artistName: String
    var albumTitle: String?
    var albumArtistName: String?
    var discNumber: Int?
    var trackNumber: Int?
    var genre: String?
    var year: Int?

    init(_ item: MediaItem) {
        title = item.title
        artistName = item.artistName
        albumTitle = item.albumTitle
        albumArtistName = item.albumArtistName
        discNumber = item.discNumber
        trackNumber = item.trackNumber
        genre = item.genre
        year = item.year
    }

    func applied(to item: MediaItem) -> MediaItem {
        var out = item
        out.title = title
        out.artistName = artistName
        out.albumTitle = albumTitle
        out.albumArtistName = albumArtistName
        out.discNumber = discNumber
        out.trackNumber = trackNumber
        out.genre = genre
        out.year = year
        return out
    }

    func restored(onto shown: MediaItem) -> MediaItem {
        var out = applied(to: shown)
        out.discNumber = MediaItem.discNumber(out.discNumber)
        return out.withCappedTags()
    }
}
