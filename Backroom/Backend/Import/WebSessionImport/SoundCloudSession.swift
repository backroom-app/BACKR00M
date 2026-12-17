import Foundation

@MainActor
enum SoundCloudSession {
    private static let pageCap = 60
    private static let playlistCap = 300

    enum Outcome {
        case anonymous
        case lists([ImportedList])
        case failed
    }

    private static func get(_ url: URL, authorization: String) async -> (data: Data, status: Int)? {
        guard url.scheme == "https", url.host == SoundCloudLibrary.host else { return nil }
        var request = URLRequest(url: url)
        request.setValue(authorization, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 12
        NetworkActivity.note(request.url, "SoundCloud import")
        guard let (data, response) = try? await URLSession.shared.data(for: request), let http = response as? HTTPURLResponse else { return nil }
        return (data, http.statusCode)
    }

    private static func pages<Item: Equatable>(_ first: URL, authorization: String, clientID: String, _ read: (Data) -> SoundCloudLibrary.Page<Item>?) async -> [Item]? {
        var items: [Item] = []
        var url: URL? = first
        for _ in 0..<pageCap {
            guard var current = url else { break }
            if URLComponents(url: current, resolvingAgainstBaseURL: false)?.queryItems?.contains(where: { $0.name == "client_id" }) != true,
               var parts = URLComponents(url: current, resolvingAgainstBaseURL: false) {
                parts.queryItems = (parts.queryItems ?? []) + [URLQueryItem(name: "client_id", value: clientID)]
                current = parts.url ?? current
            }
            guard let answer = await get(current, authorization: authorization), answer.status == 200, let page = read(answer.data) else {
                return items.isEmpty ? nil : items
            }
            items += page.items
            url = page.next
        }
        return items
    }

    private static func songs(of id: String, authorization: String, clientID: String) async -> (title: String?, songs: [ImportedSong])? {
        guard let url = SoundCloudLibrary.playlistAddress(id: id, clientID: clientID),
              let answer = await get(url, authorization: authorization), answer.status == 200,
              let list = SoundCloudLibrary.playlist(answer.data) else { return nil }
        var resolved: [String: ImportedSong] = [:]
        for batch in SoundCloudLibrary.batches(list.stubIDs) {
            guard let address = SoundCloudLibrary.tracksAddress(ids: batch, clientID: clientID),
                  let found = await get(address, authorization: authorization), found.status == 200,
                  let tracks = SoundCloudLibrary.tracksByID(found.data) else { continue }
            resolved.merge(tracks) { first, _ in first }
        }
        return (list.title, SoundCloudLibrary.songs(list, resolved: resolved))
    }

    static func read(authorization: String, clientID: String, progress: @escaping (String) -> Void) async -> Outcome {
        guard let me = URL(string: "https://\(SoundCloudLibrary.host)/me?client_id=\(clientID)"),
              let account = await get(me, authorization: authorization), account.status == 200,
              let user = SoundCloudLibrary.userID(account.data) else { return .anonymous }
        var lists: [ImportedList] = []
        progress("Reading your likes…")
        if let address = SoundCloudLibrary.likesAddress(user: user, clientID: clientID),
           let liked = await pages(address, authorization: authorization, clientID: clientID, SoundCloudLibrary.likes), !liked.isEmpty {
            lists.append(ImportedList(name: "Likes", songs: liked))
        }
        let playlists = await pages(SoundCloudLibrary.libraryAddress(clientID: clientID), authorization: authorization, clientID: clientID, SoundCloudLibrary.libraryPlaylists) ?? []
        let wanted = playlists.prefix(playlistCap)
        for (index, playlist) in wanted.enumerated() {
            progress("Reading playlist \(index + 1) of \(wanted.count)…")
            guard let found = await songs(of: playlist.id, authorization: authorization, clientID: clientID), !found.songs.isEmpty else { continue }
            lists.append(ImportedList(name: found.title ?? playlist.title ?? "SoundCloud Playlist", songs: found.songs))
        }
        return lists.isEmpty ? .failed : .lists(lists)
    }
}
