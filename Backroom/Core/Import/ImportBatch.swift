import Foundation

enum ImportBatch {
    static func merge(_ batches: [[ImportedList]]) -> [ImportedList] {
        var order: [String] = []
        var lists: [String: ImportedList] = [:]
        var seen: [String: Set<String>] = [:]
        for list in batches.joined() {
            let listKey = fold(list.name)
            if lists[listKey] == nil {
                order.append(listKey)
                lists[listKey] = ImportedList(name: list.name, songs: [])
            }
            for song in list.songs where seen[listKey, default: []].insert(fold(song.title) + "\u{1F}" + fold(song.artist)).inserted {
                lists[listKey]?.songs.append(song)
            }
        }
        return order.compactMap { lists[$0] }
    }

    static func songCount(_ lists: [ImportedList]) -> Int {
        lists.reduce(0) { $0 + $1.songs.count }
    }

    private static func fold(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum DeezerProfile {
    struct Page<Item: Equatable>: Equatable {
        var items: [Item]
        var next: URL?
    }

    struct Playlist: Equatable {
        let id: String
        let title: String
    }

    static let apiHost = "api.deezer.com"

    static func userID(_ link: String) -> String? {
        let text = link.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty, text.allSatisfy(\.isASCII), text.allSatisfy(\.isNumber) { return text }
        guard let url = URL(string: text), let host = url.host?.lowercased(),
              host == "deezer.com" || host.hasSuffix(".deezer.com") else { return nil }
        let parts = url.pathComponents.filter { $0 != "/" }
        guard let at = parts.firstIndex(of: "profile"), at + 1 < parts.count else { return nil }
        let id = parts[at + 1]
        return !id.isEmpty && id.allSatisfy(\.isASCII) && id.allSatisfy(\.isNumber) ? id : nil
    }

    static func playlists(_ data: Data) -> Page<Playlist>? {
        guard let page = rows(data) else { return nil }
        let items = page.rows.compactMap { row -> Playlist? in
            guard let id = row["id"] as? Int ?? (row["id"] as? String).flatMap(Int.init),
                  let title = (row["title"] as? String)?.trimmingCharacters(in: .whitespaces), !title.isEmpty else { return nil }
            return Playlist(id: String(id), title: title)
        }
        return Page(items: items, next: page.next)
    }

    static func tracks(_ data: Data) -> Page<ImportedSong>? {
        guard let page = rows(data) else { return nil }
        let items = page.rows.compactMap { row -> ImportedSong? in
            guard let title = row["title"] as? String, !title.isEmpty,
                  let artist = (row["artist"] as? [String: Any])?["name"] as? String, !artist.isEmpty else { return nil }
            let album = (row["album"] as? [String: Any])?["title"] as? String
            return ImportedSong(title: title, artist: artist, album: album, storeID: nil)
        }
        return Page(items: items, next: page.next)
    }

    private static func rows(_ data: Data) -> (rows: [[String: Any]], next: URL?)? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let rows = json["data"] as? [[String: Any]] else { return nil }
        let next = (json["next"] as? String).flatMap(URL.init(string:)).flatMap { $0.scheme == "https" && $0.host == apiHost ? $0 : nil }
        return (rows, next)
    }
}
