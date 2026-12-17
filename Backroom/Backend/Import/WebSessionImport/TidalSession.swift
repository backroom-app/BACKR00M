import Foundation

@MainActor
enum TidalSession {
    private static let pageCap = 100
    private static let playlistCap = 300

    enum Outcome {
        case anonymous
        case lists([ImportedList])
        case failed
    }

    private static func get(_ url: URL, token: String) async -> Data? {
        guard url.scheme == "https", url.host == TidalLibrary.host else { return nil }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 12
        NetworkActivity.note(request.url, "Tidal import")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return data
    }

    private static func all<Item: Equatable>(limit: Int, address: (Int) -> URL?, token: String, _ read: (Data) -> TidalLibrary.Page<Item>?) async -> [Item]? {
        var items: [Item] = []
        var offset = 0
        for _ in 0..<pageCap {
            guard let url = address(offset), let data = await get(url, token: token), let page = read(data) else {
                return items.isEmpty ? nil : items
            }
            items += page.items
            guard let next = TidalLibrary.nextOffset(offset: offset, total: page.total, limit: limit) else { break }
            offset = next
        }
        return items
    }

    static func read(token: String, progress: @escaping (String) -> Void) async -> Outcome {
        guard let data = await get(TidalLibrary.sessionAddress, token: token), let session = TidalLibrary.session(data) else { return .anonymous }
        var lists: [ImportedList] = []
        progress("Reading your favorite tracks…")
        if let liked = await all(limit: TidalLibrary.trackLimit, address: { TidalLibrary.favoritesAddress(user: session.user, country: session.country, offset: $0) },
                                 token: token, TidalLibrary.favorites), !liked.isEmpty {
            lists.append(ImportedList(name: "Favorite Tracks", songs: liked))
        }
        let playlists = await all(limit: TidalLibrary.playlistLimit, address: { TidalLibrary.playlistsAddress(user: session.user, country: session.country, offset: $0) },
                                  token: token, TidalLibrary.playlists) ?? []
        let wanted = playlists.prefix(playlistCap)
        for (index, playlist) in wanted.enumerated() {
            progress("Reading \(playlist.title) (\(index + 1) of \(wanted.count))…")
            guard let songs = await all(limit: TidalLibrary.trackLimit, address: { TidalLibrary.itemsAddress(playlist: playlist.id, country: session.country, offset: $0) },
                                        token: token, TidalLibrary.playlistTracks), !songs.isEmpty else { continue }
            lists.append(ImportedList(name: playlist.title, songs: songs))
        }
        return lists.isEmpty ? .failed : .lists(lists)
    }
}
