import Foundation

enum TidalLibrary {
    struct Playlist: Equatable {
        let id: String
        let title: String
    }

    struct Page<Item: Equatable>: Equatable {
        var items: [Item]
        var total: Int
        var offset: Int
    }

    static let host = "api.tidal.com"
    static let sessionAddress = URL(string: "https://api.tidal.com/v1/sessions")!
    static let trackLimit = 100
    static let playlistLimit = 50

    static func session(_ data: Data) -> (user: String, country: String)? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              let user = json["userId"] as? Int, let country = json["countryCode"] as? String, validCountry(country) else { return nil }
        return (String(user), country)
    }

    private static func validCountry(_ text: String) -> Bool {
        text.count == 2 && text.allSatisfy { $0.isASCII && $0.isLetter }
    }

    private static func validUser(_ text: String) -> Bool {
        !text.isEmpty && text.allSatisfy { $0.isASCII && $0.isNumber }
    }

    private static func validPlaylist(_ text: String) -> Bool {
        !text.isEmpty && text.count <= 64 && text.allSatisfy { $0.isASCII && ($0.isHexDigit || $0 == "-") }
    }

    static func favoritesAddress(user: String, country: String, offset: Int) -> URL? {
        guard validUser(user), validCountry(country) else { return nil }
        return URL(string: "https://\(host)/v1/users/\(user)/favorites/tracks?countryCode=\(country)&limit=\(trackLimit)&offset=\(offset)")
    }

    static func playlistsAddress(user: String, country: String, offset: Int) -> URL? {
        guard validUser(user), validCountry(country) else { return nil }
        return URL(string: "https://\(host)/v1/users/\(user)/playlistsAndFavoritePlaylists?countryCode=\(country)&limit=\(playlistLimit)&offset=\(offset)")
    }

    static func itemsAddress(playlist: String, country: String, offset: Int) -> URL? {
        guard validPlaylist(playlist), validCountry(country) else { return nil }
        return URL(string: "https://\(host)/v1/playlists/\(playlist)/items?countryCode=\(country)&limit=\(trackLimit)&offset=\(offset)")
    }

    static func nextOffset(offset: Int, total: Int, limit: Int) -> Int? {
        offset + limit < total ? offset + limit : nil
    }

    static func favorites(_ data: Data) -> Page<ImportedSong>? {
        guard let page = rows(data) else { return nil }
        return Page(items: page.rows.compactMap { ($0["item"] as? [String: Any]).flatMap(song) }, total: page.total, offset: page.offset)
    }

    static func playlistTracks(_ data: Data) -> Page<ImportedSong>? {
        guard let page = rows(data) else { return nil }
        let items = page.rows.compactMap { row -> ImportedSong? in
            guard (row["type"] as? String ?? "track") == "track", let item = row["item"] as? [String: Any] else { return nil }
            return song(item)
        }
        return Page(items: items, total: page.total, offset: page.offset)
    }

    static func playlists(_ data: Data) -> Page<Playlist>? {
        guard let page = rows(data) else { return nil }
        let items = page.rows.compactMap { row -> Playlist? in
            guard let playlist = row["playlist"] as? [String: Any], let id = playlist["uuid"] as? String, validPlaylist(id),
                  let title = (playlist["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return nil }
            return Playlist(id: id, title: title)
        }
        return Page(items: items, total: page.total, offset: page.offset)
    }

    private static func rows(_ data: Data) -> (rows: [[String: Any]], total: Int, offset: Int)? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], let rows = json["items"] as? [[String: Any]] else { return nil }
        return (rows, json["totalNumberOfItems"] as? Int ?? 0, json["offset"] as? Int ?? 0)
    }

    private static func song(_ track: [String: Any]) -> ImportedSong? {
        guard let title = (track["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return nil }
        var names = (track["artists"] as? [[String: Any]] ?? []).compactMap { $0["name"] as? String }.filter { !$0.isEmpty }
        if names.isEmpty, let single = (track["artist"] as? [String: Any])?["name"] as? String, !single.isEmpty { names = [single] }
        guard !names.isEmpty else { return nil }
        let album = ((track["album"] as? [String: Any])?["title"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        return ImportedSong(title: title, artist: names.joined(separator: ", "), album: album, storeID: nil)
    }
}
