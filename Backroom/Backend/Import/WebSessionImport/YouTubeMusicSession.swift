import WebKit

@MainActor
final class WebViewHandle {
    weak var view: WKWebView?
}

enum WebSessionImport {
    static func run(_ script: String, _ arguments: [String: Any], in view: WKWebView) async -> String? {
        let result = try? await view.callAsyncJavaScript(script, arguments: arguments, in: nil, contentWorld: .page)
        return result as? String
    }

    static func loggedIn(site: WebImportSite, in view: WKWebView) async -> Bool {
        switch site {
        case .youtubeMusic: await YouTubeMusicSession.isLoggedIn(view)
        case .exportify, .tuneMyMusic: false
        }
    }

    static func read(site: WebImportSite, in view: WKWebView, progress: @escaping (String) -> Void) async -> [ImportedList]? {
        switch site {
        case .youtubeMusic: await YouTubeMusicSession.read(view, progress: progress)
        case .exportify, .tuneMyMusic: nil
        }
    }
}

enum YouTubeMusicSession {
    private static let playlistCap = 200
    private static let pageCap = 60

    private static let loginScript = "return !!(window.ytcfg && window.ytcfg.get('LOGGED_IN'));"

    private static let browseScript = """
    const cfg = window.ytcfg;
    if (!cfg || !cfg.get('LOGGED_IN')) return null;
    const origin = location.origin;
    const found = document.cookie.split('; ').map(c => c.split('=')).find(p => p[0] === 'SAPISID' || p[0] === '__Secure-3PAPISID');
    if (!found) return null;
    const stamp = Math.floor(Date.now() / 1000);
    const digest = await crypto.subtle.digest('SHA-1', new TextEncoder().encode(stamp + ' ' + found.slice(1).join('=') + ' ' + origin));
    const hex = Array.from(new Uint8Array(digest)).map(b => b.toString(16).padStart(2, '0')).join('');
    const body = JSON.parse(request);
    body.context = cfg.get('INNERTUBE_CONTEXT');
    const reply = await fetch('/youtubei/v1/browse?prettyPrint=false&key=' + cfg.get('INNERTUBE_API_KEY'), {
      method: 'POST', credentials: 'include',
      headers: {'Content-Type': 'application/json', 'Authorization': 'SAPISIDHASH ' + stamp + '_' + hex, 'X-Goog-AuthUser': '0', 'X-Origin': origin},
      body: JSON.stringify(body)
    });
    if (!reply.ok) return null;
    return await reply.text();
    """

    static func isLoggedIn(_ view: WKWebView) async -> Bool {
        guard view.url?.host == "music.youtube.com" else { return false }
        return (try? await view.callAsyncJavaScript(loginScript, arguments: [:], in: nil, contentWorld: .page)) as? Bool == true
    }

    private static func browse(_ body: [String: String], _ view: WKWebView) async -> Data? {
        guard let json = try? JSONSerialization.data(withJSONObject: body), let text = String(data: json, encoding: .utf8) else { return nil }
        return await WebSessionImport.run(browseScript, ["request": text], in: view)?.data(using: .utf8)
    }

    private static func songs(_ browseID: String, _ view: WKWebView) async -> [ImportedSong]? {
        var items: [ImportedSong] = []
        var body = ["browseId": browseID]
        for _ in 0..<pageCap {
            guard let data = await browse(body, view), let page = YouTubeMusicLibrary.songs(data) else { return items.isEmpty ? nil : items }
            items += page.items
            guard let next = page.next else { break }
            body = ["continuation": next]
        }
        return items
    }

    static func read(_ view: WKWebView, progress: @escaping (String) -> Void) async -> [ImportedList]? {
        var tiles: [YouTubeMusicLibrary.Playlist] = []
        var body = ["browseId": YouTubeMusicLibrary.playlistsBrowseID]
        for _ in 0..<pageCap {
            guard let data = await browse(body, view), let page = YouTubeMusicLibrary.playlists(data) else { break }
            tiles += page.items
            guard let next = page.next else { break }
            body = ["continuation": next]
        }
        var lists: [ImportedList] = []
        let wanted = [YouTubeMusicLibrary.Playlist(browseID: YouTubeMusicLibrary.likedBrowseID, title: YouTubeMusicLibrary.likedName)] + tiles.prefix(playlistCap)
        for (index, playlist) in wanted.enumerated() {
            progress("Reading \(playlist.title) (\(index + 1) of \(wanted.count))…")
            if let found = await songs(playlist.browseID, view), !found.isEmpty {
                lists.append(ImportedList(name: playlist.title, songs: found))
            }
        }
        return lists.isEmpty ? nil : lists
    }
}
