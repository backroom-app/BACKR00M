import Foundation

enum AlbumCoverChoice {
    static func albumKey(title: String?, albumArtist: String?, artist: String) -> String? {
        guard let title = title?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return nil }
        let owner = albumArtist?.trimmingCharacters(in: .whitespacesAndNewlines)
        return CatalogMerge.matchKey(title: title, artist: owner?.isEmpty == false ? owner! : artist)
    }

    static func tall(shown: URL?, shownAlbum: String?, album: String?, found: URL?) -> URL? {
        if let found { return found }
        guard let album, album == shownAlbum else { return nil }
        return shown
    }
}
