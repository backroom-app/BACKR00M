import Foundation

enum SearchLead {
    struct ShelfAlbum {
        let id: String
        let title: String
        let artist: String
        let url: URL?
        let isExplicit: Bool
        let artwork: Any?
    }

    static func same(_ name: String, as query: String) -> Bool {
        let wanted = plain(query)
        return !wanted.isEmpty && plain(name) == wanted
    }

    static func shelfAlbums(pages: [[String: Any]]) -> [ShelfAlbum] {
        []
    }

    static func artistName(songArtists: [String], query: String) -> String? {
        nil
    }

    static func needsAlbum(titles: [String], query: String) -> Bool {
        false
    }

    static func albumArtist(songs: [(artist: String, album: String)], query: String) -> String? {
        nil
    }

    static func lead<Item>(_ items: [Item], artist: Item?, albums: [Item], query: String,
                           kind: (Item) -> String, title: (Item) -> String, id: (Item) -> String) -> [Item] {
        items
    }

    private static func plain(_ text: String) -> String {
        CatalogMerge.folded(text).lowercased()
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
