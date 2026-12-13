import Foundation

extension LibraryState {
    private static let shelves = VersionedMemo<[LocalAlbum]>()
    private static let artistLists = VersionedMemo<[LibraryArtistRow]>()

    private var memoKey: String { "\(ObjectIdentifier(self).hashValue)" }

    func recentlyAddedAlbums() -> [LocalAlbum] {
        Self.shelves.value(version: contentVersion, key: memoKey) { AlbumVersions.folded(recentAlbums) }
    }

    func albums(sortedBy choice: AlbumSortChoice, customOrder: String) -> [LocalAlbum] {
        let saved = choice.sort == .custom ? AlbumOrder.decode(customOrder) : []
        let plays = choice.sort == .mostListened ? PlayHistory.shared.albumPlays() : [:]
        let colors = CoverColors.shared
        return AlbumOrder.arrange(recentlyAddedAlbums(), sort: choice.sort, flipped: choice.flipped, saved: saved) { album in
            AlbumSortKeys(id: album.id, title: album.title, artist: album.artistName,
                          year: choice.sort == .year ? album.tracks.compactMap(\.year).max() : nil,
                          collaborators: choice.sort == .artist ? ArtistCredits.names(album.artistName) : [],
                          plays: plays.isEmpty ? 0 : Set(album.tracks.compactMap(Covers.albumKey(for:)))
                              .reduce(0) { $0 + (plays[$1] ?? 0) },
                          shade: choice.sort == .color ? colors.shade(for: album.artworkURL) : nil)
        }
    }

    func warmAlbumColors() {
        CoverColors.shared.warm(recentlyAddedAlbums().map(\.artworkURL))
    }

    func artists() -> [LibraryArtistRow] {
        Self.artistLists.value(version: contentVersion, key: memoKey) {
            var named: [String: [Int]] = [:]
            var position = 0
            for held in albumIDs.compactMap({ album($0) }) {
                for track in held.tracks {
                    guard let found = song(track.id) else { continue }
                    named[found.libraryArtist, default: []].append(position)
                    position += 1
                }
            }
            return LibraryLists.artistRows(named)
        }
    }
}
