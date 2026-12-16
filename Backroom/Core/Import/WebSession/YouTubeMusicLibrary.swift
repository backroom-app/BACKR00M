import Foundation

enum YouTubeMusicLibrary {
    struct Playlist: Equatable {
        let browseID: String
        let title: String
    }

    struct Page<Item: Equatable>: Equatable {
        var items: [Item]
        var next: String?
    }

    static let likedBrowseID = "VLLM"
    static let likedName = "Liked Music"
    static let playlistsBrowseID = "FEmusic_liked_playlists"

    static func playlists(_ data: Data) -> Page<Playlist>? {
        guard let root = object(data) else { return nil }
        var items: [Playlist] = []
        walk(root) { node in
            guard let tile = node["musicTwoRowItemRenderer"] as? [String: Any],
                  let id = browseID(tile["navigationEndpoint"]), id.hasPrefix("VL"), id != "VLSE",
                  let title = text(tile["title"]) else { return }
            items.append(Playlist(browseID: id, title: title))
        }
        return Page(items: items, next: continuation(root))
    }

    static func songs(_ data: Data) -> Page<ImportedSong>? {
        guard let root = object(data) else { return nil }
        var items: [ImportedSong] = []
        walk(root) { node in
            guard let row = node["musicResponsiveListItemRenderer"] as? [String: Any], let song = song(row) else { return }
            items.append(song)
        }
        return Page(items: items, next: continuation(root))
    }

    private static func object(_ data: Data) -> [String: Any]? {
        guard let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any], root["error"] == nil else { return nil }
        return root
    }

    private static func walk(_ node: Any, _ visit: ([String: Any]) -> Void) {
        if let dictionary = node as? [String: Any] {
            visit(dictionary)
            for value in dictionary.values { walk(value, visit) }
        } else if let array = node as? [Any] {
            for value in array { walk(value, visit) }
        }
    }

    private static func continuation(_ root: [String: Any]) -> String? {
        var token: String?
        walk(root) { node in
            guard token == nil else { return }
            if let next = node["nextContinuationData"] as? [String: Any], let value = next["continuation"] as? String, !value.isEmpty {
                token = value
            } else if let command = node["continuationCommand"] as? [String: Any], let value = command["token"] as? String, !value.isEmpty {
                token = value
            }
        }
        return token
    }

    private static func browseID(_ endpoint: Any?) -> String? {
        ((endpoint as? [String: Any])?["browseEndpoint"] as? [String: Any])?["browseId"] as? String
    }

    private static func runs(_ value: Any?) -> [[String: Any]] {
        ((value as? [String: Any])?["runs"] as? [[String: Any]]) ?? []
    }

    private static func text(_ value: Any?) -> String? {
        let joined = runs(value).compactMap { $0["text"] as? String }.joined().trimmingCharacters(in: .whitespacesAndNewlines)
        return joined.isEmpty ? nil : joined
    }

    private static func song(_ row: [String: Any]) -> ImportedSong? {
        let columns = (row["flexColumns"] as? [[String: Any]] ?? []).map {
            ($0["musicResponsiveListItemFlexColumnRenderer"] as? [String: Any])?["text"]
        }
        guard columns.count >= 2, let title = text(columns[0]) else { return nil }
        let second = runs(columns[1])
        var artists = second.compactMap { run -> String? in
            guard let name = run["text"] as? String, let id = browseID(run["navigationEndpoint"]), id.hasPrefix("UC") else { return nil }
            return name
        }
        if artists.isEmpty, let plain = second.first?["text"] as? String, plain.trimmingCharacters(in: .whitespaces).count > 0, second.count == 1 {
            artists = [plain.trimmingCharacters(in: .whitespaces)]
        }
        guard !artists.isEmpty else { return nil }
        var album: String?
        for column in columns.dropFirst() {
            for run in runs(column) where browseID(run["navigationEndpoint"])?.hasPrefix("MPRE") == true {
                album = run["text"] as? String
            }
        }
        return ImportedSong(title: title, artist: artists.joined(separator: ", "), album: album, storeID: nil)
    }
}
