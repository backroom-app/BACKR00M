import Foundation

struct LibraryAlbumIndex: Sendable {
    let version: Int
    private static let railLimit = 10
    private let byID: [String: LocalAlbum]
    private let byArtist: [String: [LocalAlbum]]
    private let byFoldedTitle: [String: [LocalAlbum]]
    private let copies: [String: [MediaLibrary.DuplicateCopy]]

    static let empty = LibraryAlbumIndex(albums: [], version: -1)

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
        self.byID = byID
        self.byArtist = byArtist
        self.byFoldedTitle = byFoldedTitle
        self.copies = MediaLibrary.computeDuplicateCopies(in: albums)
    }

    private static func foldTitle(_ s: String) -> String {
        s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func album(id: String) -> LocalAlbum? { byID[id] }

    private func others(_ list: [LocalAlbum]?, than id: String) -> [LocalAlbum] {
        Array((list ?? []).lazy.filter { $0.id != id }.prefix(Self.railLimit))
    }

    func sameArtist(as album: LocalAlbum) -> [LocalAlbum] {
        others(byArtist[album.artistName], than: album.id)
    }

    func sameTitle(as album: LocalAlbum) -> [LocalAlbum] {
        others(byFoldedTitle[Self.foldTitle(album.title)], than: album.id)
    }

    func copies(of tracks: [MediaItem]) -> [String: [MediaLibrary.DuplicateCopy]] {
        var found: [String: [MediaLibrary.DuplicateCopy]] = [:]
        for track in tracks {
            if let hit = copies[track.id] { found[track.id] = hit }
        }
        return found
    }
}
