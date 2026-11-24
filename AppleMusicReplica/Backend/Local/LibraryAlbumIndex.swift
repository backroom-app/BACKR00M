import Foundation

struct LibraryAlbumIndex: Sendable {
    let version: Int
    let albums: [LocalAlbum]
    let byID: [String: LocalAlbum]
    let byArtist: [String: [LocalAlbum]]
    let byFoldedTitle: [String: [LocalAlbum]]
    let copies: [String: [MediaLibrary.DuplicateCopy]]

    static let empty = LibraryAlbumIndex(version: -1, albums: [], byID: [:], byArtist: [:],
                                         byFoldedTitle: [:], copies: [:])

    private init(version: Int, albums: [LocalAlbum], byID: [String: LocalAlbum],
                 byArtist: [String: [LocalAlbum]], byFoldedTitle: [String: [LocalAlbum]],
                 copies: [String: [MediaLibrary.DuplicateCopy]]) {
        self.version = version
        self.albums = albums
        self.byID = byID
        self.byArtist = byArtist
        self.byFoldedTitle = byFoldedTitle
        self.copies = copies
    }

    init(albums: [LocalAlbum], version: Int) {
        var byID: [String: LocalAlbum] = [:]
        var byArtist: [String: [LocalAlbum]] = [:]
        var byFoldedTitle: [String: [LocalAlbum]] = [:]
        for album in albums {
            if byID[album.id] == nil { byID[album.id] = album }
            byArtist[album.artistName, default: []].append(album)
            byFoldedTitle[Self.foldTitle(album.title), default: []].append(album)
        }
        self.version = version
        self.albums = albums
        self.byID = byID
        self.byArtist = byArtist
        self.byFoldedTitle = byFoldedTitle
        self.copies = MediaLibrary.computeDuplicateCopies(in: albums)
    }

    static func foldTitle(_ s: String) -> String {
        s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func album(id: String) -> LocalAlbum? { byID[id] }

    func sameArtist(as album: LocalAlbum) -> [LocalAlbum] {
        Array((byArtist[album.artistName] ?? []).lazy.filter { $0.id != album.id }.prefix(10))
    }

    func sameTitle(as album: LocalAlbum) -> [LocalAlbum] {
        Array((byFoldedTitle[Self.foldTitle(album.title)] ?? []).lazy.filter { $0.id != album.id }.prefix(10))
    }

    func copies(of tracks: [MediaItem]) -> [String: [MediaLibrary.DuplicateCopy]] {
        var found: [String: [MediaLibrary.DuplicateCopy]] = [:]
        for track in tracks {
            if let hit = copies[track.id] { found[track.id] = hit }
        }
        return found
    }
}
