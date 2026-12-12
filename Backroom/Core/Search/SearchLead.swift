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
        var found: [ShelfAlbum] = []
        var seen = Set<String>()
        for page in pages {
            let sections = page["sections"] as? [[String: Any]] ?? []
            for section in sections where (section["id"] as? String)?.hasPrefix("square-section - album") == true {
                for item in section["items"] as? [[String: Any]] ?? [] {
                    guard let descriptor = item["contentDescriptor"] as? [String: Any],
                          descriptor["kind"] as? String == "album",
                          let id = (descriptor["identifiers"] as? [String: Any])?["storeAdamID"] as? String,
                          AddressCheck.isStoreID(id),
                          let title = item["title"] as? String ?? firstLink(item["titleLinks"]),
                          !title.isEmpty,
                          seen.insert(id).inserted else { continue }
                    found.append(ShelfAlbum(id: id,
                                            title: title,
                                            artist: firstLink(item["subtitleLinks"]) ?? "",
                                            url: (descriptor["url"] as? String).flatMap(URL.init(string:)),
                                            isExplicit: item["showExplicitBadge"] as? Bool ?? false,
                                            artwork: item["artwork"]))
                }
            }
        }
        return found
    }

    static func artistName(songArtists: [String], query: String) -> String? {
        songArtists.first { same($0, as: query) }
    }

    static func needsAlbum(titles: [String], query: String) -> Bool {
        !plain(query).isEmpty && !titles.contains { same($0, as: query) }
    }

    static func albumArtist(songs: [(artist: String, album: String)], query: String) -> String? {
        let wanted = plain(query)
        guard !wanted.isEmpty else { return nil }
        var counts: [String: Int] = [:]
        var order: [String] = []
        for song in songs {
            let album = plain(song.album)
            guard album == wanted || album.hasPrefix(wanted + " ") else { continue }
            if counts[song.artist] == nil { order.append(song.artist) }
            counts[song.artist, default: 0] += 1
        }
        var best: String?
        for artist in order where best.map({ counts[artist, default: 0] > counts[$0, default: 0] }) ?? true {
            best = artist
        }
        return best
    }

    static func lead<Item>(_ items: [Item], artist: Item?, albums: [Item], query: String,
                           kind: (Item) -> String, title: (Item) -> String, id: (Item) -> String) -> [Item] {
        var out = items
        if let artist, !out.contains(where: { kind($0) == "artist" }) {
            out.insert(artist, at: 0)
        }
        guard !out.contains(where: { kind($0) == "album" && same(title($0), as: query) }) else { return out }
        let shown = Set(out.map(id))
        guard let album = albums.first(where: { same(title($0), as: query) && !shown.contains(id($0)) }) else {
            return out
        }
        let place = out.firstIndex { kind($0) == "album" } ?? out.prefix { kind($0) == "artist" }.count
        out.insert(album, at: place)
        return out
    }

    private static func firstLink(_ raw: Any?) -> String? {
        (raw as? [[String: Any]])?.first?["title"] as? String
    }

    private static func plain(_ text: String) -> String {
        CatalogMerge.folded(text).lowercased()
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
