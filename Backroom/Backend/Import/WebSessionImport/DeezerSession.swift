import WebKit

@MainActor
enum DeezerSession {
    private static let playlistCap = 300

    private static let callScript = """
    const query = new URLSearchParams({api_version: '1.0', api_token: token || 'null', input: '3', method: method});
    const reply = await fetch('/ajax/gw-light.php?' + query.toString(), {
      method: 'POST', credentials: 'include',
      headers: {'Content-Type': 'text/plain;charset=UTF-8'},
      body: args
    });
    if (!reply.ok) return null;
    return await reply.text();
    """

    private static func call(_ method: String, _ args: String, token: String?, _ view: WKWebView) async -> Data? {
        let arguments: [String: Any] = ["method": method, "args": args, "token": token ?? NSNull()]
        return await WebSessionImport.run(callScript, arguments, in: view)?.data(using: .utf8)
    }

    private static func account(_ view: WKWebView) async -> (id: String, token: String)? {
        guard WebSignIn.trusts(site: .deezer, origin: view.url, mainFrame: true),
              let data = await call(DeezerGateway.userMethod, "{}", token: nil, view) else { return nil }
        return DeezerGateway.user(data)
    }

    static func isLoggedIn(_ view: WKWebView) async -> Bool {
        await account(view) != nil
    }

    static func read(_ view: WKWebView, progress: @escaping (String) -> Void) async -> [ImportedList]? {
        guard let user = await account(view) else { return nil }
        var lists: [ImportedList] = []
        progress("Reading \(DeezerGateway.likedName)…")
        if let args = DeezerGateway.favoritesArgs,
           let data = await call(DeezerGateway.favoritesMethod, args, token: user.token, view), let ids = DeezerGateway.favoriteIDs(data) {
            var liked: [ImportedSong] = []
            for batch in DeezerGateway.batches(ids) {
                guard let body = DeezerGateway.songsArgs(ids: batch),
                      let answer = await call(DeezerGateway.songsMethod, body, token: user.token, view),
                      let songs = DeezerGateway.songs(answer) else { continue }
                liked += songs
            }
            if !liked.isEmpty { lists.append(ImportedList(name: DeezerGateway.likedName, songs: liked)) }
        }
        if let args = DeezerGateway.playlistsArgs(user: user.id),
           let data = await call(DeezerGateway.profileMethod, args, token: user.token, view),
           let playlists = DeezerGateway.playlists(data) {
            let wanted = playlists.prefix(playlistCap)
            for (index, playlist) in wanted.enumerated() {
                progress("Reading \(playlist.title) (\(index + 1) of \(wanted.count))…")
                guard let body = DeezerGateway.playlistArgs(id: playlist.id),
                      let answer = await call(DeezerGateway.playlistSongsMethod, body, token: user.token, view),
                      let songs = DeezerGateway.songs(answer), !songs.isEmpty else { continue }
                lists.append(ImportedList(name: playlist.title, songs: songs))
            }
        }
        return lists.isEmpty ? nil : lists
    }
}
