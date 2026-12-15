import Foundation

@MainActor
enum SpotifySession {
    private static let pageCap = 60
    private static let playlistCap = 300

    enum Outcome {
        case anonymous
        case lists([ImportedList])
        case failed
    }

    private static func get(_ url: URL, token: String) async -> (data: Data, status: Int)? {
        guard url.scheme == "https", url.host == SpotifyLibrary.host else { return nil }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 12
        guard let (data, response) = try? await URLSession.shared.data(for: request), let http = response as? HTTPURLResponse else { return nil }
        return (data, http.statusCode)
    }

    static func isSignedIn(token: String) async -> Bool {
        guard let url = URL(string: "https://api.spotify.com/v1/me"), let answer = await get(url, token: token) else { return false }
        return answer.status == 200
    }

    private static func pages<Item: Equatable>(_ first: URL, token: String, _ read: (Data) -> SpotifyLibrary.Page<Item>?) async -> [Item]? {
        var items: [Item] = []
        var url: URL? = first
        for _ in 0..<pageCap {
            guard let current = url else { break }
            guard let answer = await get(current, token: token), answer.status == 200, let page = read(answer.data) else {
                return items.isEmpty ? nil : items
            }
            items += page.items
            url = page.next
        }
        return items
    }

    static func read(token: String, progress: @escaping (String) -> Void) async -> Outcome {
        guard await isSignedIn(token: token) else { return .anonymous }
        var lists: [ImportedList] = []
        progress("Reading \(SpotifyLibrary.likedName)…")
        if let liked = await pages(SpotifyLibrary.likedAddress, token: token, SpotifyLibrary.tracks), !liked.isEmpty {
            lists.append(ImportedList(name: SpotifyLibrary.likedName, songs: liked))
        }
        let playlists = await pages(SpotifyLibrary.playlistsAddress, token: token, SpotifyLibrary.playlists) ?? []
        let wanted = playlists.prefix(playlistCap)
        for (index, playlist) in wanted.enumerated() {
            progress("Reading \(playlist.name) (\(index + 1) of \(wanted.count))…")
            guard let url = SpotifyLibrary.tracksAddress(playlist: playlist.id),
                  let songs = await pages(url, token: token, SpotifyLibrary.tracks), !songs.isEmpty else { continue }
            lists.append(ImportedList(name: playlist.name, songs: songs))
        }
        return lists.isEmpty ? .failed : .lists(lists)
    }
}
