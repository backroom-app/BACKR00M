import Foundation

enum SoundCloudLibrary {
    struct Playlist: Equatable {
        let id: String
        let title: String?
    }

    struct Page<Item: Equatable>: Equatable {
        var items: [Item]
        var next: URL?
    }

    enum Entry: Equatable {
        case song(ImportedSong)
        case stub(String)
    }

    struct PlaylistObject: Equatable {
        var title: String?
        var entries: [Entry]

        var stubIDs: [String] {
            entries.compactMap { if case .stub(let id) = $0 { id } else { nil } }
        }
    }

    static let host = "api-v2.soundcloud.com"
    static let batchSize = 50

    static func clientID(_ text: String) -> String? {
        text.count == 32 && text.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }) ? text : nil
    }

    static func clientID(fromAddress address: String) -> String? {
        guard let components = URLComponents(string: address), components.host == host,
              let value = components.queryItems?.first(where: { $0.name == "client_id" })?.value else { return nil }
        return clientID(value)
    }

    static func authorization(from header: String) -> String? {
        let text = header.trimmingCharacters(in: .whitespaces)
        guard text.hasPrefix("OAuth ") else { return nil }
        let token = String(text.dropFirst(6))
        guard !token.isEmpty, token.count < 1024, token.allSatisfy({ $0.isASCII && !$0.isWhitespace && !$0.isNewline }) else { return nil }
        return "OAuth " + token
    }

    static func userID(_ data: Data) -> String? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], let id = json["id"] as? Int else { return nil }
        return String(id)
    }

    private static func numeric(_ id: String) -> Bool {
        !id.isEmpty && id.allSatisfy { $0.isASCII && $0.isNumber }
    }

    static func libraryAddress(clientID: String) -> URL {
        URL(string: "https://\(host)/me/library/all?limit=100&client_id=\(clientID)")!
    }

    static func likesAddress(user: String, clientID: String) -> URL? {
        numeric(user) ? URL(string: "https://\(host)/users/\(user)/track_likes?limit=100&client_id=\(clientID)") : nil
    }

    static func playlistAddress(id: String, clientID: String) -> URL? {
        numeric(id) ? URL(string: "https://\(host)/playlists/\(id)?representation=full&client_id=\(clientID)") : nil
    }

    static func tracksAddress(ids: [String], clientID: String) -> URL? {
        guard !ids.isEmpty, ids.allSatisfy(numeric) else { return nil }
        return URL(string: "https://\(host)/tracks?ids=\(ids.joined(separator: ","))&client_id=\(clientID)")
    }

    static func batches(_ ids: [String]) -> [[String]] {
        stride(from: 0, to: ids.count, by: batchSize).map { Array(ids[$0..<min($0 + batchSize, ids.count)]) }
    }

    static func likes(_ data: Data) -> Page<ImportedSong>? {
        guard let page = collection(data) else { return nil }
        return Page(items: page.rows.compactMap { ($0["track"] as? [String: Any]).flatMap(song) }, next: page.next)
    }

    static func libraryPlaylists(_ data: Data) -> Page<Playlist>? {
        guard let page = collection(data) else { return nil }
        let items = page.rows.compactMap { row -> Playlist? in
            guard let playlist = row["playlist"] as? [String: Any], let id = playlist["id"] as? Int else { return nil }
            return Playlist(id: String(id), title: (playlist["title"] as? String).flatMap { $0.isEmpty ? nil : $0 })
        }
        return Page(items: items, next: page.next)
    }

    static func playlist(_ data: Data) -> PlaylistObject? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        let entries = (json["tracks"] as? [[String: Any]] ?? []).compactMap { track -> Entry? in
            if let found = song(track) { return .song(found) }
            return (track["id"] as? Int).map { .stub(String($0)) }
        }
        return PlaylistObject(title: (json["title"] as? String).flatMap { $0.isEmpty ? nil : $0 }, entries: entries)
    }

    static func tracksByID(_ data: Data) -> [String: ImportedSong]? {
        guard let rows = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]] else { return nil }
        var found: [String: ImportedSong] = [:]
        for row in rows {
            if let id = row["id"] as? Int, let item = song(row) { found[String(id)] = item }
        }
        return found
    }

    static func songs(_ list: PlaylistObject, resolved: [String: ImportedSong]) -> [ImportedSong] {
        list.entries.compactMap {
            switch $0 {
            case .song(let item): item
            case .stub(let id): resolved[id]
            }
        }
    }

    private static func collection(_ data: Data) -> (rows: [[String: Any]], next: URL?)? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], json["errors"] == nil,
              let rows = json["collection"] as? [[String: Any]] else { return nil }
        let next = (json["next_href"] as? String).flatMap(URL.init(string:)).flatMap { $0.scheme == "https" && $0.host == host ? $0 : nil }
        return (rows, next)
    }

    private static func song(_ track: [String: Any]) -> ImportedSong? {
        guard let title = (track["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !title.isEmpty else { return nil }
        let meta = track["publisher_metadata"] as? [String: Any]
        let artist = [meta?["artist"] as? String, (track["user"] as? [String: Any])?["username"] as? String]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.first { !$0.isEmpty }
        guard let artist else { return nil }
        let album = (meta?["album_title"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        return ImportedSong(title: title, artist: artist, album: album, storeID: nil)
    }
}
