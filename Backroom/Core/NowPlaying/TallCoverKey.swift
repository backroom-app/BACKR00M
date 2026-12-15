import Foundation

enum TallCoverKey {
    static func of(album: String?, artist: String, animated: Bool) -> String {
        guard let album, !album.isEmpty else { return "|\(animated)" }
        return "\(CatalogMerge.folded(album).lowercased())|\(CatalogMerge.folded(CatalogMerge.leadingArtist(artist)).lowercased())|\(animated)"
    }
}
