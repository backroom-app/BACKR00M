import Foundation

@MainActor
private enum LibraryListMemos {
    static let allSongs = VersionedMemo<[String]>()
    static let sortedSongs = VersionedMemo<[String]>()
    static let artistRows = VersionedMemo<[LibraryArtistRow]>()
    static let recentAlbums = VersionedMemo<[LocalAlbum]>()
    static let recentSongs = VersionedMemo<[MediaItem]>()
    static let lookups = VersionedMemo<LibraryArtistLookup>()
    static let indexes = VersionedMemo<ArtistSongIndex>()
}

extension LibraryState {
    private var listKey: String { "\(ObjectIdentifier(self))" }

    func recentAlbums() -> [LocalAlbum] {
        LibraryListMemos.recentAlbums.value(version: contentVersion, key: listKey) {
            let list = albumIDs.compactMap { albums[$0] }
            return AlbumVersions.folded(LibraryLists.newestFirst(list) { $0.tracks }.map { list[$0] })
        }
    }

    func recentSongs() -> [MediaItem] {
        LibraryListMemos.recentSongs.value(version: contentVersion, key: listKey) {
            recentAlbums().flatMap { AlbumPresentation.canonicalOrder($0.tracks) }
        }
    }

    func songs(sortedBy sort: LibrarySongSort) -> [MediaItem] {
        LibraryListMemos.sortedSongs.value(version: contentVersion, key: listKey + "|" + sort.rawValue) {
            LibraryLists.ordered(allSongs(), sort: sort) { albumIDs.map { album($0)?.tracks.map(\.id) ?? [] } }.map(\.id)
        }
        .compactMap { song($0) }
    }

    func artists() -> [LibraryArtistRow] {
        LibraryListMemos.artistRows.value(version: contentVersion, key: listKey) {
            LibraryLists.artistRows(artistLookup().named)
        }
    }

    func songs(byArtist name: String) -> [MediaItem] {
        artistLookup().songs(named: name)
    }

    func songs(creditedTo artist: String) -> [(song: MediaItem, album: LocalAlbum)] {
        let lookup = artistLookup()
        let index = LibraryListMemos.indexes.value(version: contentVersion, key: listKey) { lookup.matchIndex() }
        return index.songs(by: artist, primary: ArtistCredits.primary(artist)).map {
            (lookup.songs[$0], lookup.albums[lookup.albumOfSong[$0]])
        }
    }

    private func allSongs() -> [MediaItem] {
        LibraryListMemos.allSongs.value(version: contentVersion, key: listKey) {
            LibraryLists.songIDs(albumIDs: albumIDs) { album($0)?.tracks.map(\.id) }
        }
        .compactMap { song($0) }
    }

    private func artistLookup() -> LibraryArtistLookup {
        LibraryListMemos.lookups.value(version: contentVersion, key: listKey) {
            LibraryArtistLookup(albums: albumIDs.compactMap { album($0) }) { song($0.id) }
        }
    }
}
