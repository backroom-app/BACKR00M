import Foundation

enum DeezerClient {
    private static let pageCap = 40
    private static let playlistCap = 100

    static func profile(_ userID: String) async -> [ImportedList]? {
        guard let listsURL = URL(string: "https://\(DeezerProfile.apiHost)/user/\(userID)/playlists?limit=100"),
              let favoritesURL = URL(string: "https://\(DeezerProfile.apiHost)/user/\(userID)/tracks?limit=100") else { return nil }
        guard let playlists = await pages(listsURL, DeezerProfile.playlists) else { return nil }
        var lists: [ImportedList] = []
        if let loved = await pages(favoritesURL, DeezerProfile.tracks), !loved.isEmpty {
            lists.append(ImportedList(name: "Loved Tracks", songs: loved))
        }
        for playlist in playlists.prefix(playlistCap) {
            guard let url = URL(string: "https://\(DeezerProfile.apiHost)/playlist/\(playlist.id)/tracks?limit=100"),
                  let songs = await pages(url, DeezerProfile.tracks) else { continue }
            lists.append(ImportedList(name: playlist.title, songs: songs))
        }
        return lists.isEmpty ? nil : lists
    }

    private static func pages<Item: Equatable>(_ first: URL, _ read: (Data) -> DeezerProfile.Page<Item>?) async -> [Item]? {
        var items: [Item] = []
        var url: URL? = first
        for _ in 0..<pageCap {
            guard let current = url else { break }
            var request = URLRequest(url: current)
            request.timeoutInterval = 10
            NetworkActivity.note(request.url, "Deezer import")
            guard let (data, response) = try? await URLSession.shared.data(for: request),
                  (response as? HTTPURLResponse)?.statusCode == 200,
                  let page = read(data) else { return items.isEmpty ? nil : items }
            items += page.items
            url = page.next
        }
        return items
    }
}
