import Foundation

enum DeezerGateway {
    struct Playlist: Equatable {
        let id: String
        let title: String
    }

    static let userMethod = "deezer.getUserData"
    static let favoritesMethod = "song.getFavoriteIds"
    static let profileMethod = "deezer.pageProfile"
    static let songsMethod = "song.getListData"
    static let playlistSongsMethod = "playlist.getSongs"
    static let batchSize = 100
    static let likedName = "Favorite Tracks"

    private static func numeric(_ text: String) -> Bool {
        !text.isEmpty && text.allSatisfy { $0.isASCII && $0.isNumber }
    }

    private static func text(_ value: Any?) -> String? {
        if let string = value as? String { return string }
        if let number = value as? Int { return String(number) }
        return nil
    }

    private static func results(_ data: Data) -> [String: Any]? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        if let array = json["error"] as? [Any], !array.isEmpty { return nil }
        if let object = json["error"] as? [String: Any], !object.isEmpty { return nil }
        return json["results"] as? [String: Any]
    }

    static func user(_ data: Data) -> (id: String, token: String)? {
        guard let results = results(data), let token = results["checkForm"] as? String, !token.isEmpty,
              let id = text((results["USER"] as? [String: Any])?["USER_ID"]), numeric(id), id != "0" else { return nil }
        return (id, token)
    }

    static func favoriteIDs(_ data: Data) -> [String]? {
        guard let rows = results(data)?["data"] as? [[String: Any]] else { return nil }
        return rows.compactMap { text($0["SNG_ID"]).flatMap { numeric($0) ? $0 : nil } }
    }

    static func batches(_ ids: [String]) -> [[String]] {
        stride(from: 0, to: ids.count, by: batchSize).map { Array(ids[$0..<min($0 + batchSize, ids.count)]) }
    }

    static func playlists(_ data: Data) -> [Playlist]? {
        guard let rows = (((results(data)?["TAB"] as? [String: Any])?["playlists"]) as? [String: Any])?["data"] as? [[String: Any]] else { return nil }
        return rows.compactMap { row in
            guard let id = text(row["PLAYLIST_ID"]), numeric(id),
                  let title = (row["TITLE"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return nil }
            return Playlist(id: id, title: title)
        }
    }

    static func songs(_ data: Data) -> [ImportedSong]? {
        guard let rows = results(data)?["data"] as? [[String: Any]] else { return nil }
        return rows.compactMap { row in
            guard let title = (row["SNG_TITLE"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return nil }
            var names = (row["ARTISTS"] as? [[String: Any]] ?? []).compactMap { $0["ART_NAME"] as? String }.filter { !$0.isEmpty }
            if names.isEmpty, let single = row["ART_NAME"] as? String, !single.isEmpty { names = [single] }
            guard !names.isEmpty else { return nil }
            let album = (row["ALB_TITLE"] as? String).flatMap { $0.isEmpty ? nil : $0 }
            return ImportedSong(title: title, artist: names.joined(separator: ", "), album: album, storeID: nil)
        }
    }

    static func body(_ arguments: [String: Any]) -> String? {
        (try? JSONSerialization.data(withJSONObject: arguments, options: [.sortedKeys])).flatMap { String(data: $0, encoding: .utf8) }
    }

    static func playlistsArgs(user: String) -> String? {
        numeric(user) ? body(["USER_ID": user, "nb": 100, "tab": "playlists"]) : nil
    }

    static func playlistArgs(id: String) -> String? {
        numeric(id) ? body(["PLAYLIST_ID": id, "nb": -1]) : nil
    }

    static func songsArgs(ids: [String]) -> String? {
        ids.allSatisfy(numeric) ? body(["SNG_IDS": ids]) : nil
    }

    static var favoritesArgs: String? { body(["nb": 10000, "start": 0, "checksum": NSNull()]) }
}
