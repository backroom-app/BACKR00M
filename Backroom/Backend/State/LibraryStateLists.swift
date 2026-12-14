import Foundation

extension LibraryState {
    private static let shelves = VersionedMemo<[LocalAlbum]>()
    private static let recentQueues = VersionedMemo<[MediaItem]>()
    private static let warmedColors = VersionedMemo<Bool>()
    private static let artistLookups = VersionedMemo<LibraryArtistLookup>()
    private static let artistIndexes = VersionedMemo<ArtistSongIndex>()
    private static let artistLists = VersionedMemo<[LibraryArtistRow]>()

    private var memoKey: String { "\(ObjectIdentifier(self).hashValue)" }

    func recentAlbums() -> [LocalAlbum] {
        Self.shelves.value(version: contentVersion, key: memoKey) {
            let list = albumIDs.compactMap { albums[$0] }
            return AlbumVersions.folded(LibraryLists.newestFirst(list) { $0.tracks }.map { list[$0] })
        }
    }

    func recentSongs() -> [MediaItem] {
        Self.recentQueues.value(version: contentVersion, key: memoKey) {
            recentAlbums().flatMap { AlbumPresentation.canonicalOrder($0.tracks) }
        }
    }

    func albums(sortedBy choice: AlbumSortChoice, customOrder: [String]) -> [LocalAlbum] {
        let shelf = recentAlbums()
        let colors = CoverColors.shared
        _ = Self.warmedColors.value(version: contentVersion, key: memoKey) {
            colors.warm(shelf.map(\.artworkURL))
            return true
        }
        let plays = choice.sort == .mostListened ? PlayHistory.shared.albumPlays() : [:]
        return AlbumOrder.arrange(shelf, sort: choice.sort, flipped: choice.flipped, saved: choice.sort == .custom ? customOrder : []) { album in
            AlbumSortKeys(id: album.id, title: album.title, artist: album.artistName,
                          year: choice.sort == .year ? album.tracks.compactMap(\.year).max() : nil,
                          collaborators: choice.sort == .artist ? ArtistCredits.names(album.artistName) : [],
                          plays: plays.isEmpty ? 0 : Set(album.tracks.compactMap(Covers.albumKey(for:)))
                              .reduce(0) { $0 + (plays[$1] ?? 0) },
                          shade: choice.sort == .color ? colors.shade(for: album.artworkURL) : nil)
        }
    }

    func artists() -> [LibraryArtistRow] {
        Self.artistLists.value(version: contentVersion, key: memoKey) {
            LibraryLists.artistRows(artistLookup.named)
        }
    }

    func songs(byArtist name: String) -> [MediaItem] {
        artistLookup.songs(named: name)
    }

    func songs(creditedTo artist: String) -> [(song: MediaItem, album: LocalAlbum)] {
        let lookup = artistLookup
        return artistIndex.songs(by: artist, primary: ArtistCredits.primary(artist)).map {
            (song: lookup.songs[$0], album: lookup.albums[lookup.albumOfSong[$0]])
        }
    }

    private var artistLookup: LibraryArtistLookup {
        Self.artistLookups.value(version: contentVersion, key: memoKey) { LibraryArtistLookup.make(self) }
    }

    private var artistIndex: ArtistSongIndex {
        Self.artistIndexes.value(version: contentVersion, key: memoKey) { artistLookup.matchIndex() }
    }
}
