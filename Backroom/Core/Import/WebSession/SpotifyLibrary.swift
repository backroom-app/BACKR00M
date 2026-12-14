import Foundation

enum SpotifyLibrary {
    struct Playlist: Equatable {
        let id: String
        let name: String
    }

    struct Page<Item: Equatable>: Equatable {
        var items: [Item]
        var next: URL?
    }

    static let likedName = "Liked Songs"
    static let host = "api.spotify.com"
    static let likedAddress = URL(string: "https://api.spotify.com/v1/me/tracks?limit=50")!
    static let playlistsAddress = URL(string: "https://api.spotify.com/v1/me/playlists?limit=50")!

    static func tracksAddress(playlist id: String) -> URL? {
        guard !id.isEmpty, id.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) else { return nil }
        return URL(string: "https://api.spotify.com/v1/playlists/\(id)/tracks?limit=100")
    }

    static func bearer(from header: String) -> String? {
        let trimmed = header.trimmingCharacters(in: .whitespaces)
        let token = trimmed.hasPrefix("Bearer ") ? String(trimmed.dropFirst(7)) : trimmed
        guard !token.isEmpty, token.count < 4096, token.allSatisfy({ $0.isASCII && !$0.isWhitespace && !$0.isNewline }) else { return nil }
        return token
    }

    static func playlists(_ data: Data) -> Page<Playlist>? {
        guard let page = rows(data) else { return nil }
        let items = page.rows.compactMap { row -> Playlist? in
            guard let id = row["id"] as? String, !id.isEmpty,
                  let name = (row["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else { return nil }
            return Playlist(id: id, name: name)
        }
        return Page(items: items, next: page.next)
    }

    static func tracks(_ data: Data) -> Page<ImportedSong>? {
        guard let page = rows(data) else { return nil }
        let items = page.rows.compactMap { row -> ImportedSong? in
            guard let track = row["track"] as? [String: Any], (track["type"] as? String ?? "track") == "track",
                  let title = track["name"] as? String, !title.isEmpty else { return nil }
            let artists = (track["artists"] as? [[String: Any]] ?? []).compactMap { $0["name"] as? String }.filter { !$0.isEmpty }
            guard !artists.isEmpty else { return nil }
            let album = (track["album"] as? [String: Any])?["name"] as? String
            return ImportedSong(title: title, artist: artists.joined(separator: ", "), album: album?.isEmpty == false ? album : nil, storeID: nil)
        }
        return Page(items: items, next: page.next)
    }

    private static func rows(_ data: Data) -> (rows: [[String: Any]], next: URL?)? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], json["error"] == nil,
              let rows = json["items"] as? [[String: Any]] else { return nil }
        let next = (json["next"] as? String).flatMap(URL.init(string:)).flatMap { $0.scheme == "https" && $0.host == host ? $0 : nil }
        return (rows, next)
    }
}
