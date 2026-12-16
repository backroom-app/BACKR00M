import WebKit

@MainActor
final class WebViewHandle: NSObject, WKScriptMessageHandler {
    weak var view: WKWebView?
    var site: WebImportSite = .exportify
    var onToken: ((String) -> Void)?
    var onSoundCloud: ((String, String) -> Void)?
    private var soundCloud: (auth: String, client: String)?

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        let origin = message.frameInfo.securityOrigin
        var page = URLComponents()
        page.scheme = origin.protocol
        page.host = origin.host
        guard WebSignIn.trusts(site: site, origin: page.url, mainFrame: message.frameInfo.isMainFrame) else { return }
        if message.name == WebSessionImport.tokenMessage, let header = message.body as? String, let token = SpotifyLibrary.bearer(from: header) {
            onToken?(token)
        } else if message.name == WebSessionImport.soundCloudMessage, let body = message.body as? [String: Any],
                  let auth = (body["auth"] as? String).flatMap(SoundCloudLibrary.authorization(from:)),
                  let client = (body["client"] as? String).flatMap { SoundCloudLibrary.clientID($0) },
                  soundCloud?.auth != auth || soundCloud?.client != client {
            soundCloud = (auth, client)
            onSoundCloud?(auth, client)
        }
    }
}

@MainActor
enum WebSessionImport {
    static let tokenMessage = "backroomToken"
    static let soundCloudMessage = "backroomSoundCloud"

    private static let soundCloudHook = """
    (function () {
      if (window.__backroomHook || !/(^|\\.)soundcloud\\.com$/.test(location.hostname)) return;
      window.__backroomHook = true;
      const state = {auth: null, client: null};
      const push = () => { try { window.webkit.messageHandlers.backroomSoundCloud.postMessage({auth: state.auth, client: state.client}); } catch (e) {} };
      const pick = headers => {
        if (!headers) return null;
        if (typeof Headers !== 'undefined' && headers instanceof Headers) return headers.get('authorization');
        if (Array.isArray(headers)) { const hit = headers.find(p => String(p[0]).toLowerCase() === 'authorization'); return hit && hit[1]; }
        for (const key in headers) if (key.toLowerCase() === 'authorization') return headers[key];
        return null;
      };
      const look = (address, auth) => {
        try {
          const url = new URL(String(address), location.href);
          if (url.hostname !== 'api-v2.soundcloud.com') return;
          const client = url.searchParams.get('client_id');
          let changed = false;
          if (client && client !== state.client) { state.client = client; changed = true; }
          if (auth && /^OAuth /.test(auth) && auth !== state.auth) { state.auth = auth; changed = true; }
          if (changed && state.auth && state.client) push();
        } catch (e) {}
      };
      const realFetch = window.fetch;
      window.fetch = function (input, init) {
        try {
          const request = typeof Request !== 'undefined' && input instanceof Request;
          look(request ? input.url : input, pick(init && init.headers) || (request ? pick(input.headers) : null));
        } catch (e) {}
        return realFetch.apply(this, arguments);
      };
      const realOpen = XMLHttpRequest.prototype.open;
      const realSet = XMLHttpRequest.prototype.setRequestHeader;
      XMLHttpRequest.prototype.open = function (method, address) { this.__backroomAddress = address; return realOpen.apply(this, arguments); };
      XMLHttpRequest.prototype.setRequestHeader = function (key, value) {
        try { if (String(key).toLowerCase() === 'authorization') look(this.__backroomAddress, value); } catch (e) {}
        return realSet.apply(this, arguments);
      };
    })();
    """

    private static let spotifyHook = """
    (function () {
      if (window.__backroomHook || !/(^|\\.)(spotify|tidal)\\.com$|^exportify\\.app$/.test(location.hostname)) return;
      window.__backroomHook = true;
      const send = value => { try { window.webkit.messageHandlers.backroomToken.postMessage(value); } catch (e) {} };
      const grab = headers => {
        if (!headers) return;
        let value = null;
        if (typeof Headers !== 'undefined' && headers instanceof Headers) value = headers.get('authorization');
        else if (Array.isArray(headers)) { const hit = headers.find(p => String(p[0]).toLowerCase() === 'authorization'); value = hit && hit[1]; }
        else { for (const key in headers) if (key.toLowerCase() === 'authorization') value = headers[key]; }
        if (value && /^Bearer /.test(value)) send(value);
      };
      const realFetch = window.fetch;
      window.fetch = function (input, init) {
        try { grab(init && init.headers); if (typeof Request !== 'undefined' && input instanceof Request) grab(input.headers); } catch (e) {}
        return realFetch.apply(this, arguments);
      };
      const realSet = XMLHttpRequest.prototype.setRequestHeader;
      XMLHttpRequest.prototype.setRequestHeader = function (key, value) {
        try { if (String(key).toLowerCase() === 'authorization' && /^Bearer /.test(value)) send(value); } catch (e) {}
        return realSet.apply(this, arguments);
      };
    })();
    """

    static func configure(_ configuration: WKWebViewConfiguration, site: WebImportSite, handle: WebViewHandle) {
        handle.site = site
        switch site {
        case .spotify, .tidal:
            configuration.userContentController.add(handle, name: tokenMessage)
            configuration.userContentController.addUserScript(WKUserScript(source: spotifyHook, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        case .soundcloud:
            configuration.userContentController.add(handle, name: soundCloudMessage)
            configuration.userContentController.addUserScript(WKUserScript(source: soundCloudHook, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        case .exportify, .tuneMyMusic, .youtubeMusic, .deezer:
            break
        }
    }

    static func run(_ script: String, _ arguments: [String: Any], in view: WKWebView) async -> String? {
        let result = try? await view.callAsyncJavaScript(script, arguments: arguments, in: nil, contentWorld: .page)
        return result as? String
    }

    static func loggedIn(site: WebImportSite, in view: WKWebView) async -> Bool {
        switch site {
        case .youtubeMusic: await YouTubeMusicSession.isLoggedIn(view)
        case .deezer: await DeezerSession.isLoggedIn(view)
        case .exportify, .tuneMyMusic, .spotify, .soundcloud, .tidal: false
        }
    }

    static func read(site: WebImportSite, in view: WKWebView, progress: @escaping (String) -> Void) async -> [ImportedList]? {
        switch site {
        case .youtubeMusic: await YouTubeMusicSession.read(view, progress: progress)
        case .deezer: await DeezerSession.read(view, progress: progress)
        case .exportify, .tuneMyMusic, .spotify, .soundcloud, .tidal: nil
        }
    }
}

@MainActor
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
        if let read = await ImportModuleRead.read(service: "youtubeMusic", view: view, progress: progress) { return read }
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
