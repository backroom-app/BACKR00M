import Foundation

final class ArtistAlbumIndex {
    let albums: [OnlineAlbum]
    private var built: Tables?

    private struct Tables {
        var byMatchKey: [String: OnlineAlbum] = [:]
        var byStoreID: [String: OnlineAlbum] = [:]
        var byEdition: [String: OnlineAlbum] = [:]
    }

    init(_ albums: [OnlineAlbum] = []) {
        self.albums = albums
    }

    private var tables: Tables {
        if let built { return built }
        var made = Tables()
        for row in albums {
            let key = CatalogMerge.matchKey(title: row.title, artist: row.artistName)
            if made.byMatchKey[key] == nil { made.byMatchKey[key] = row }
            for version in row.versions ?? [row] where version.provider == .itunes && made.byStoreID[version.albumID] == nil {
                made.byStoreID[version.albumID] = row
            }
            let edition = AlbumEditionKey.key(row.title)
            if !edition.isEmpty, made.byEdition[edition] == nil { made.byEdition[edition] = row }
        }
        built = made
        return made
    }

    func album(of song: MediaItem) -> OnlineAlbum? {
        guard let title = song.albumTitle, !title.isEmpty else { return nil }
        return tables.byMatchKey[CatalogMerge.matchKey(title: title, artist: song.artistName)]
    }

    func group(storeID: String, title: String) -> OnlineAlbum? {
        if let row = tables.byStoreID[storeID] { return row }
        let edition = AlbumEditionKey.key(title)
        return edition.isEmpty ? nil : tables.byEdition[edition]
    }

    static func isSingle(_ album: OnlineAlbum) -> Bool {
        album.collectionType?.lowercased() == "single"
    }

    static func drawn(_ albums: [OnlineAlbum], page: AppleArtistPage?) -> [OnlineAlbum] {
        let albumShelf = !(page?.cards(for: "Albums").isEmpty ?? true)
        let singleShelf = !(page?.cards(for: "Singles & EPs").isEmpty ?? true)
        return albums.filter { isSingle($0) ? !singleShelf : !albumShelf }
    }
}
