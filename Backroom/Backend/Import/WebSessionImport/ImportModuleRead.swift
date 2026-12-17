import Foundation
import WebKit

@MainActor
enum ImportModuleRead {
    private static let mostWaits = 5
    private static let longestWait: TimeInterval = 60

    private static let pageScript = """
    const cfg = window.ytcfg;
    if (!cfg || !cfg.get('LOGGED_IN')) return null;
    const asked = new URL(address);
    if (asked.origin !== location.origin) return null;
    const origin = location.origin;
    const found = document.cookie.split('; ').map(c => c.split('=')).find(p => p[0] === 'SAPISID' || p[0] === '__Secure-3PAPISID');
    if (!found) return null;
    const stamp = Math.floor(Date.now() / 1000);
    const digest = await crypto.subtle.digest('SHA-1', new TextEncoder().encode(stamp + ' ' + found.slice(1).join('=') + ' ' + origin));
    const hex = Array.from(new Uint8Array(digest)).map(b => b.toString(16).padStart(2, '0')).join('');
    asked.searchParams.set('prettyPrint', 'false');
    asked.searchParams.set('key', cfg.get('INNERTUBE_API_KEY'));
    const sent = JSON.parse(body);
    sent.context = cfg.get('INNERTUBE_CONTEXT');
    const reply = await fetch(asked.pathname + asked.search, {
      method: 'POST', credentials: 'include',
      headers: {'Content-Type': 'application/json', 'Authorization': 'SAPISIDHASH ' + stamp + '_' + hex, 'X-Goog-AuthUser': '0', 'X-Origin': origin},
      body: JSON.stringify(sent)
    });
    return JSON.stringify({status: reply.status, body: (await reply.text()).slice(0, \(ImportSteps.mostReply))});
    """

    static func read(service id: String, bearer: String? = nil, view: WKWebView? = nil,
                     progress: @escaping (String) -> Void) async -> [ImportedList]? {
        guard let found = ModuleRegistry.shared.importService(id) else { return nil }
        let service = found.service
        switch service.session {
        case .bearer: guard bearer != nil else { return nil }
        case .page: guard view != nil else { return nil }
        }
        guard let first = await ModuleRegistry.shared.importPage(moduleID: found.moduleID, service: service, request: nil, status: nil, body: nil)
        else { return nil }
        var lists: [ImportedList] = []
        var queue = first.next
        var asked = 0
        var waits = 0
        while !queue.isEmpty, asked < ImportSteps.mostRequests {
            if Task.isCancelled { return nil }
            let request = queue.removeFirst()
            asked += 1
            progress("Reading your library (\(asked))…")
            guard let answer = await perform(request, service: service, bearer: bearer, view: view) else { continue }
            if answer.status == 429, waits < mostWaits {
                waits += 1
                let wait = min(longestWait, answer.retryAfter ?? Double(15 * waits))
                progress("Waiting \(Int(wait.rounded(.up))) s…")
                await Work.pause(wait)
                queue.insert(request, at: 0)
                continue
            }
            guard let next = await ModuleRegistry.shared.importPage(moduleID: found.moduleID, service: service, request: request,
                                                                   status: answer.status, body: answer.body) else { continue }
            ImportSteps.merged(next.lists, into: &lists)
            queue += next.next
        }
        return lists.isEmpty ? nil : lists
    }

    static func signIn(service id: String) async -> ModuleSignIn.Recipe? {
        await ModuleRegistry.shared.importSignIn(id)
    }

    static func token(code: String, attempt: ModuleSignIn.Attempt) async -> String? {
        var request = URLRequest(url: attempt.recipe.token)
        request.httpMethod = "POST"
        request.httpBody = ModuleSignIn.tokenBody(code: code, attempt: attempt)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15
        NetworkActivity.note(request.url, "Import sign-in")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200, data.count <= ImportSteps.mostBody else { return nil }
        return ModuleSignIn.token(from: data)
    }

    static func readFile(name: String, text: String) async -> [ImportedList]? {
        await ModuleRegistry.shared.importFile(name: name, text: text)
    }

    private struct Answer {
        let status: Int
        let body: String
        let retryAfter: TimeInterval?
    }

    private static func perform(_ request: ImportSteps.Request, service: ImportSteps.Service,
                                bearer: String?, view: WKWebView?) async -> Answer? {
        guard ModuleHosts.allows(request.url, hosts: service.hosts) else { return nil }
        switch service.session {
        case .bearer:
            guard let bearer, request.post == nil else { return nil }
            var asked = URLRequest(url: request.url)
            asked.setValue("Bearer \(bearer)", forHTTPHeaderField: "Authorization")
            asked.timeoutInterval = 15
            NetworkActivity.note(asked.url, "Import")
            guard let (data, response) = try? await URLSession.shared.data(for: asked), let http = response as? HTTPURLResponse,
                  data.count <= ImportSteps.mostReply else { return nil }
            let retry = ImportPace.retryAfter(http.value(forHTTPHeaderField: "Retry-After"), now: Date())
            return Answer(status: http.statusCode, body: String(decoding: data, as: UTF8.self), retryAfter: retry)
        case .page:
            guard let view, let post = request.post, view.url?.host == request.url.host,
                  let reply = await WebSessionImport.run(pageScript, ["address": request.url.absoluteString, "body": post], in: view),
                  let fields = (try? JSONSerialization.jsonObject(with: Data(reply.utf8))) as? [String: Any],
                  let status = fields["status"] as? Int else { return nil }
            return Answer(status: status, body: fields["body"] as? String ?? "", retryAfter: nil)
        }
    }
}
