import Foundation
import JavaScriptCore
import CryptoKit
import Security
import os

@MainActor
final class ModuleEngine {
    static let shared = ModuleEngine()

    private var moduleObjects: [String: JSValue] = [:]

    @MainActor fileprivate final class ModuleRuntime {
        var prefix: String?
        var settingNamespace: String?
        var timers: [Int: DispatchWorkItem] = [:]
        var nextTimerID = 1
        var isStopped = false
        var offline = false
        var lastException: String?
        var name = ""
        var hosts: [String] = [] {
            didSet { redirects.hosts.set(hosts) }
        }
        var media: [String] = []
        var servers: [String: ModuleServer] = [:] {
            didSet { redirects.servers.set(Array(servers.values)) }
        }
        var secrets = ModuleSecrets()
        let redirects = ModuleRedirects()
        let session: URLSession

        init() {
            session = URLSession(configuration: ModuleEngine.moduleFetchConfiguration, delegate: redirects, delegateQueue: nil)
        }

        func stop() {
            isStopped = true
            timers.values.forEach { $0.cancel() }
            timers.removeAll()
            session.invalidateAndCancel()
        }

        deinit {
            session.finishTasksAndInvalidate()
        }
    }

    private var runtimes: [String: ModuleRuntime] = [:]

    private final class WeakContextBox: @unchecked Sendable {
        weak var value: JSContext?
        init(_ value: JSContext) { self.value = value }
    }

    nonisolated static func rows(_ value: Any?) -> [[String: Any]] {
        (value as? [Any] ?? []).compactMap { $0 as? [String: Any] }
    }

    nonisolated static func webURL(_ text: String) -> URL? {
        guard let url = URL(string: text), let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else { return nil }
        return url
    }

    nonisolated static var moduleFetchConfiguration: URLSessionConfiguration { .ephemeral }

    private let defaults = UserDefaults.standard
    private var plainStorageSealed = false
    private static let storageLocked = "AsyncStorage: the sealed storage can't be opened yet"
    private static let offlineRefusal = "fetch: an import module can't make requests; Backroom makes them"

    private init() {}

    nonisolated private static let scriptLog = Logger(subsystem: "backroom", category: "Modules")

    private static func logName(of runtime: ModuleRuntime?) -> String {
        guard let storage = runtime?.prefix else { return "loading" }
        return String(storage.prefix(while: { $0 != "@" }))
    }

    private func makeContext(namespace: ModuleRuntime) -> JSContext {
        let context = JSContext()!
        context.name = "8SPINE Module Engine"
        context.exceptionHandler = { [weak namespace] _, exception in
            let message = exception?.toString() ?? "unknown JS error"
            namespace?.lastException = message
            let name = Self.logName(of: namespace)
            Self.scriptLog.error("JS exception in \(name, privacy: .public): \(message, privacy: .private)")
        }
        installHostBridges(in: context, namespace: namespace)
        return context
    }

    private func installHostBridges(in context: JSContext, namespace: ModuleRuntime) {
        let ownContext = WeakContextBox(context)
        let session = namespace.session
        let log: @convention(block) (String) -> Void = { [weak namespace] message in
            let name = Self.logName(of: namespace)
            Self.scriptLog.log("\(name, privacy: .public): \(message, privacy: .private)")
        }
        context.setObject(log, forKeyedSubscript: "__nativeLog" as NSString)

        let nativeFetch: @convention(block) (String, String, JSValue) -> Void = { [weak namespace] givenURL, optsJSON, callback in
            let callbackBox = JSValueBox(callback)
            var opts = (try? JSONSerialization.jsonObject(with: Data(optsJSON.utf8))) as? [String: Any] ?? [:]
            var urlString = givenURL
            var carriesSecret = false
            if let namespace, !namespace.secrets.minted.isEmpty {
                let asked = Self.secretRequest(url: givenURL, opts: opts)
                guard let filled = namespace.secrets.fill(asked) else {
                    let name = namespace.name
                    let host = namespace.secrets.host(of: givenURL) ?? "another server"
                    Work.onMain {
                        if !name.isEmpty { NetworkActivity.shared.record(host: host, purpose: NetworkLedger.refused(name)) }
                        callbackBox.value.call(withArguments: [ModuleSecrets.refusal as NSString, NSNull()])
                    }
                    return
                }
                if filled != asked {
                    carriesSecret = true
                    urlString = filled.url
                    opts = Self.options(opts, filled: filled)
                }
            }
            guard let url = Self.webURL(urlString) else {
                Work.onMain {
                    callbackBox.value.call(withArguments: [
                        "fetch: only http(s) URLs are allowed" as NSString, NSNull(),
                    ])
                }
                return
            }
            guard let namespace, !namespace.isStopped else {
                Work.onMain {
                    callbackBox.value.call(withArguments: [
                        "fetch: the module was removed" as NSString, NSNull(),
                    ])
                }
                return
            }
            let name = namespace.name
            let host = url.host?.lowercased() ?? urlString
            guard !namespace.offline else {
                Work.onMain {
                    callbackBox.value.call(withArguments: [Self.offlineRefusal as NSString, NSNull()])
                }
                return
            }
            guard ModuleHosts.allows(url, hosts: namespace.hosts, servers: Array(namespace.servers.values)) else {
                Work.onMain {
                    if !name.isEmpty { NetworkActivity.shared.record(host: host, purpose: NetworkLedger.refused(name)) }
                    callbackBox.value.call(withArguments: [ModuleHosts.refusal(url) as NSString, NSNull()])
                }
                return
            }
            let secrets = namespace.secrets
            Self.startFetch(url: url, options: opts, session: session, carriesSecret: carriesSecret) { answer in
                Work.onMain {
                    switch answer {
                    case .success(let found):
                        let reply = secrets.minted.isEmpty ? found : found.hiding(secrets.hide)
                        if !name.isEmpty {
                            NetworkActivity.shared.record(host: host, purpose: NetworkLedger.module(name), bytes: reply.bytes)
                        }
                        callbackBox.value.call(withArguments: [NSNull(), reply.meta as NSString, reply.body as NSString])
                    case .failure(let error):
                        callbackBox.value.call(withArguments: ["fetch failed: \(error.localizedDescription)" as NSString, NSNull()])
                    }
                    ownContext.value?.evaluateScript("void 0")
                }
            }
        }
        context.setObject(nativeFetch, forKeyedSubscript: "__nativeFetch" as NSString)

        func storage(_ key: String, _ callback: JSValue, _ work: (String) -> [Any]) {
            let callbackBox = JSValueBox(callback)
            guard let prefix = namespace.prefix, !namespace.isStopped, !namespace.offline else {
                Work.onMain {
                    callbackBox.value.call(withArguments: ["AsyncStorage: module not loaded yet" as NSString, NSNull()])
                }
                return
            }
            let answer: [Any] = self.sealPlainStorage()
                ? work(ModuleOrigin.stored(key, in: prefix))
                : [Self.storageLocked as NSString, NSNull()]
            Work.onMain { callbackBox.value.call(withArguments: answer) }
        }
        let nativeGet: @convention(block) (String, JSValue) -> Void = { key, callback in
            storage(key, callback) { full in [NSNull(), KeychainStore.fileValue(account: full).map { $0 as Any } ?? NSNull()] }
        }
        context.setObject(nativeGet, forKeyedSubscript: "__nativeGet" as NSString)

        let nativeSet: @convention(block) (String, String, JSValue) -> Void = { key, value, callback in
            storage(key, callback) { full in
                let saved = KeychainStore.updateFileValues(prefix: ModuleOrigin.storagePrefix) { $0[full] = value }
                return saved ? [NSNull()] : [Self.storageLocked as NSString]
            }
        }
        context.setObject(nativeSet, forKeyedSubscript: "__nativeSet" as NSString)

        let nativeRemove: @convention(block) (String, JSValue) -> Void = { key, callback in
            storage(key, callback) { full in
                let removed = KeychainStore.updateFileValues(prefix: ModuleOrigin.storagePrefix) { $0[full] = nil }
                return removed ? [NSNull()] : [Self.storageLocked as NSString]
            }
        }
        context.setObject(nativeRemove, forKeyedSubscript: "__nativeRemove" as NSString)

        let nativeTimer: @convention(block) (Double, JSValue) -> Int = { [weak namespace] ms, callback in
            guard let namespace, !namespace.isStopped else { return 0 }
            let id = namespace.nextTimerID
            namespace.nextTimerID += 1
            let callbackBox = JSValueBox(callback)
            let work = DispatchWorkItem { [weak namespace] in
                guard let namespace, !namespace.isStopped else { return }
                namespace.timers.removeValue(forKey: id)
                callbackBox.value.call(withArguments: [])
                ownContext.value?.evaluateScript("void 0")
            }
            namespace.timers[id] = work
            DispatchQueue.main.asyncAfter(deadline: .now() + max(0, ms) / 1000, execute: work)
            return id
        }
        context.setObject(nativeTimer, forKeyedSubscript: "__nativeTimer" as NSString)

        let nativeClearTimer: @convention(block) (Int) -> Void = { [weak namespace] id in
            namespace?.timers.removeValue(forKey: id)?.cancel()
        }
        context.setObject(nativeClearTimer, forKeyedSubscript: "__nativeClearTimer" as NSString)

        let shim = """
        (function () {
          if (globalThis.__moduleHostInstalled) { return; }
          globalThis.__moduleHostInstalled = true;

          function stringifyArg(a) {
            if (typeof a === 'string') return a;
            try { return JSON.stringify(a); } catch (e) { return String(a); }
          }
          function logger(prefix) {
            return function () { __nativeLog(prefix + Array.prototype.map.call(arguments, stringifyArg).join(' ')); };
          }
          globalThis.console = {
            log:   logger(''),
            info:  logger(''),
            warn:  logger('WARN '),
            error: logger('ERROR ')
          };

          globalThis.fetch = function (input, opts) {
            opts = opts || {};
            var url = (input && typeof input === 'object' && input.url) ? input.url : String(input);
            return new Promise(function (resolve, reject) {
              var signal = opts.signal;
              if (signal && signal.aborted) { reject(__abortError()); return; }
              var native;
              try { native = __prepareRequest(opts); } catch (e) { reject(e); return; }
              var settled = false;
              if (signal && signal.addEventListener) {
                signal.addEventListener('abort', function () {
                  if (!settled) { settled = true; reject(__abortError()); }
                });
              }
              __nativeFetch(url, JSON.stringify(native), function (err, payloadJSON, body) {
                if (settled) return;
                settled = true;
                if (err && err !== null) { reject(new TypeError(String(err))); return; }
                try {
                  var payload = JSON.parse(payloadJSON);
                  payload.body = body;
                  resolve(__makeResponse(payload, url));
                } catch (e) { reject(e); }
              });
            });
          };

          // AsyncStorage is NOT global: every module gets its own instance
          // (namespaced by its module id) injected by install(). A shared
          // storage would let one module read another's cached credentials.

          // Minimal timers. The fire itself re-enters JS, which also pumps the
          // promise microtask queue (see awaitJS).
          globalThis.setTimeout = function (fn, ms) { return __nativeTimer(Number(ms) || 0, fn); };
          globalThis.clearTimeout = function (id) { __nativeClearTimer(Number(id) || 0); };
        })();
        """
        let nativeRandom: @convention(block) (Int) -> String = { count in
            var bytes = [UInt8](repeating: 0, count: max(0, min(count, 65536)))
            guard SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes) == errSecSuccess else { return "" }
            return Data(bytes).base64EncodedString()
        }
        context.setObject(nativeRandom, forKeyedSubscript: "__nativeRandom" as NSString)
        let nativeDigest: @convention(block) (String, String) -> String = { [weak namespace] algorithm, b64 in
            guard let data = namespace?.secrets.signing(Data(base64Encoded: b64) ?? Data()) else { return "" }
            return ModuleHash(name: algorithm)?.digest(data).base64EncodedString() ?? ""
        }
        context.setObject(nativeDigest, forKeyedSubscript: "__nativeDigest" as NSString)
        let nativeHmac: @convention(block) (String, String, String) -> String = { [weak namespace] algorithm, keyB64, dataB64 in
            guard let secrets = namespace?.secrets,
                  let data = secrets.signing(Data(base64Encoded: dataB64) ?? Data()),
                  let key = secrets.signing(Data(base64Encoded: keyB64) ?? Data()) else { return "" }
            return ModuleHash(name: algorithm)?.hmac(data, key: key)?.base64EncodedString() ?? ""
        }
        context.setObject(nativeHmac, forKeyedSubscript: "__nativeHmac" as NSString)

        context.evaluateScript(shim)
        context.evaluateScript(Self.webPolyfills)
    }

    private nonisolated static func secretRequest(url: String, opts: [String: Any]) -> ModuleSecrets.Request {
        let body = (opts["bodyBase64"] as? String).flatMap { Data(base64Encoded: $0) }
            ?? (opts["body"] as? String).map { Data($0.utf8) }
        return ModuleSecrets.Request(url: url, headers: opts["headers"] as? [String: String] ?? [:], body: body)
    }

    private nonisolated static func options(_ opts: [String: Any], filled: ModuleSecrets.Request) -> [String: Any] {
        var changed = opts
        changed["headers"] = filled.headers
        changed["body"] = nil
        changed["bodyBase64"] = filled.body?.base64EncodedString()
        return changed
    }

    private nonisolated static func startFetch(url: URL,
                                              options: [String: Any],
                                              session: URLSession,
                                              carriesSecret: Bool = false,
                                              completion: @escaping @Sendable (Result<ModuleFetchReply, Error>) -> Void) {
        var request = URLRequest(url: url)
        request.httpMethod = (options["method"] as? String) ?? "GET"
        if let headers = options["headers"] as? [String: String] {
            for (key, value) in headers {
                if key.lowercased() != "content-length" {
                    request.setValue(value, forHTTPHeaderField: key)
                }
            }
        }
        if let b64 = options["bodyBase64"] as? String, let data = Data(base64Encoded: b64) {
            request.httpBody = data
        } else if let body = options["body"] as? String, !body.isEmpty {
            request.httpBody = Data(body.utf8)
        }
        if request.value(forHTTPHeaderField: "User-Agent") == nil {
            request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1",
                              forHTTPHeaderField: "User-Agent")
        }
        if request.value(forHTTPHeaderField: "Accept") == nil {
            request.setValue("*/*", forHTTPHeaderField: "Accept")
        }
        if let ms = (options["timeout"] as? NSNumber)?.doubleValue, ms > 0 {
            request.timeoutInterval = ms / 1000
        } else {
            request.timeoutInterval = 30
        }

        let task = session.dataTask(with: request) { data, response, error in
            if let error, response == nil {
                completion(.failure(error))
                return
            }
            let http = response as? HTTPURLResponse
            let status = http?.statusCode ?? 0
            var headers: [String: String] = [:]
            for (k, v) in http?.allHeaderFields ?? [:] {
                headers[String(describing: k).lowercased()] = String(describing: v)
            }
            completion(.success(ModuleFetchReply(
                status: status, data: data ?? Data(),
                url: http?.url?.absoluteString ?? url.absoluteString,
                headers: headers,
                statusText: Self.reasonPhrase(status))))
        }
        if carriesSecret, let redirects = session.delegate as? ModuleRedirects {
            redirects.keepsHost.withLock { _ = $0.insert(task.taskIdentifier) }
        }
        task.resume()
    }

    private final class JSValueBox: @unchecked Sendable {
        let value: JSValue
        init(_ value: JSValue) { self.value = value }
    }

    /// Browser-style reason phrase ("OK"), not Foundation's prose ("no error").
    private nonisolated static func reasonPhrase(_ status: Int) -> String {
        let common = [200: "OK", 201: "Created", 204: "No Content", 206: "Partial Content",
                      301: "Moved Permanently", 302: "Found", 304: "Not Modified",
                      400: "Bad Request", 401: "Unauthorized", 403: "Forbidden", 404: "Not Found",
                      429: "Too Many Requests", 500: "Internal Server Error", 502: "Bad Gateway",
                      503: "Service Unavailable"]
        return common[status] ?? HTTPURLResponse.localizedString(forStatusCode: status).capitalized
    }

    struct Prepared {
        let info: ModuleInfo
        fileprivate let object: JSValue
        fileprivate let runtime: ModuleRuntime
    }

    @discardableResult
    func activate(_ module: Prepared) -> ModuleInfo {
        let moduleID = module.info.moduleID
        let prefix = ModuleOrigin.storage(moduleID: moduleID, origin: Self.origin(of: module.info.sourceURL))
        if let running = runtimes[moduleID]?.prefix, running != prefix {
            forgetStorage(moduleID)
            Self.forgetSettings(moduleID)
        }
        module.runtime.prefix = prefix
        module.runtime.settingNamespace = Self.settingNamespace(of: module.info)
        module.runtime.name = module.info.name
        module.runtime.media = ModulePins.media(for: module.info.sourceURL.absoluteString)
        module.runtime.hosts = ModuleHostConsent.reachable(
            declared: module.info.hosts,
            allowed: FileDefaults.shared.stringArray(forKey: ModuleHostConsent.key(for: module.info.sourceURL.absoluteString)))
        moduleObjects[moduleID] = module.object
        runtimes.updateValue(module.runtime, forKey: moduleID)?.stop()
        return module.info
    }

    private nonisolated static func origin(of sourceURL: URL) -> String {
        ModuleOrigin.hex(SHA256.hash(data: Data(sourceURL.absoluteString.utf8)))
    }

    func discard(_ module: Prepared) {
        module.runtime.stop()
    }

    func prepare(script rawScript: String, sourceURL: URL) throws -> Prepared {
        let namespace = ModuleRuntime()
        do {
            return try evaluate(script: rawScript, sourceURL: sourceURL, in: namespace)
        } catch {
            namespace.stop()
            throw error
        }
    }

    private func evaluate(script rawScript: String, sourceURL: URL, in namespace: ModuleRuntime) throws -> Prepared {
        let code = Self.unwrapModuleScript(rawScript)
        let context = makeContext(namespace: namespace)
        let wrapper = """
        (function () {
          var AsyncStorage = {
            getItem: function (key) {
              return new Promise(function (resolve, reject) {
                __nativeGet(String(key), function (err, value) {
                  if (err && err !== null) { reject(new Error(String(err))); return; }
                  resolve(value == null ? null : value);
                });
              });
            },
            setItem: function (key, value) {
              return new Promise(function (resolve, reject) {
                __nativeSet(String(key), String(value), function (err) {
                  if (err && err !== null) { reject(new Error(String(err))); } else { resolve(); }
                });
              });
            },
            removeItem: function (key) {
              return new Promise(function (resolve, reject) {
                __nativeRemove(String(key), function (err) {
                  if (err && err !== null) { reject(new Error(String(err))); } else { resolve(); }
                });
              });
            }
          };
          var module = (function () {
        \(code)
          })();
          return module;
        })()
        """
        guard let result = context.evaluateScript(wrapper), !result.isUndefined, !result.isNull else {
            throw ModuleError.scriptBroken(namespace.lastException ?? "Module evaluated to nothing (bad `return { ... }`?).")
        }
        guard let moduleID = result.text("id"),
              !moduleID.isEmpty else {
            throw ModuleError.loadFailed("Module has no `id`.")
        }
        guard ModuleMoves.isSafeID(moduleID) else {
            throw ModuleError.loadFailed("Its id may use only letters, numbers, dots, dashes and underscores.")
        }
        let name = result.text("name") ?? moduleID
        let shown = ModuleReview.shownName(name)
        let type = result.text("type")
        let listed = ModuleHosts.listed(result.property("hosts")?.toArray())
        if let problem = ModuleHosts.loadProblem(listed) {
            throw ModuleError.loadFailed(problem)
        }
        guard case .hosts(let hosts) = listed else { throw ModuleError.loadFailed(ModuleHosts.missingList) }
        let capabilities = Self.capabilities(of: result)

        if let problem = ModuleKind.typeProblem(type: type, capabilities: capabilities, shown: shown) {
            throw ModuleError.loadFailed(problem)
        }
        namespace.offline = type == "IMPORT"

        let declaredSettings = Self.settings(from: result.objectForKeyedSubscript("settings"))
        let serverKeys = declaredSettings.filter { ModuleServer.isServer(type: $0.type) }.map(\.key)
        for setting in declaredSettings where ModuleSecrets.isSecret(type: setting.type) {
            if let problem = ModuleSecrets.sendsToProblem(label: setting.label, declared: setting.sendsTo, hosts: hosts, serverKeys: serverKeys) {
                throw ModuleError.loadFailed("\(shown): \(problem)")
            }
        }

        let info = ModuleInfo(
            moduleID: moduleID,
            name: name,
            version: result.text("version") ?? "0",
            author: result.text("author"),
            description: result.text("description"),
            capabilities: capabilities,
            sourceURL: sourceURL,
            settings: declaredSettings,
            hosts: hosts
        )
        return Prepared(info: info, object: result, runtime: namespace)
    }

    private static func capabilities(of object: JSValue) -> [String] {
        ModuleCapability.of { method in
            guard let value = object.objectForKeyedSubscript(method) else { return false }
            return !value.isUndefined && !value.isNull && !value.toString().isEmpty
        }
    }

    func remove(moduleID: String) {
        moduleObjects[moduleID] = nil
        runtimes.removeValue(forKey: moduleID)?.stop()
        forgetStorage(moduleID)
        Self.forgetSettings(moduleID)
    }

    private func forgetStorage(_ moduleID: String) {
        let stored = ModuleOrigin.everyStored(moduleID: moduleID)
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(stored) {
            defaults.removeObject(forKey: key)
        }
        KeychainStore.updateFileValues(prefix: stored) { $0.removeAll() }
    }

    private func sealPlainStorage() -> Bool {
        if plainStorageSealed { return true }
        let plain = defaults.dictionaryRepresentation().compactMapValues { $0 as? String }
        plainStorageSealed = ModuleOrigin.sealPlainStorage(plain, drop: defaults.removeObject(forKey:)) {
            KeychainStore.updateFileValues(prefix: ModuleOrigin.storagePrefix, $0)
        }
        return plainStorageSealed
    }

    func isInstalled(_ moduleID: String) -> Bool {
        moduleObjects[moduleID] != nil
    }

    func reachableHosts(_ moduleID: String) -> [String] {
        runtimes[moduleID]?.hosts ?? []
    }

    func handBackHosts(_ moduleID: String) -> [String] {
        reachableHosts(moduleID) + (runtimes[moduleID]?.media ?? [])
    }

    func ownServers(_ moduleID: String) -> [ModuleServer] {
        runtimes[moduleID].map { Array($0.servers.values) } ?? []
    }

    static func unwrapModuleScript(_ script: String) -> String {
        if let range = script.range(of: #"export\s+const\s+\w+\s*=\s*`"#, options: .regularExpression) {
            let afterOpen = script[range.upperBound...]
            if let close = afterOpen.lastIndex(of: "`") {
                var body = String(afterOpen[..<close])
                body = body
                    .replacingOccurrences(of: "\\`", with: "`")
                    .replacingOccurrences(of: "\\${", with: "${")
                    .replacingOccurrences(of: "\\\\", with: "\\")
                return body
            }
        }
        return script.replacingOccurrences(
            of: #"(?m)^//\s*@8spine-export\s+\w+\s*$"#,
            with: "",
            options: .regularExpression
        )
    }

    private func awaitJS(_ method: JSValue, args: [Any], runtime: ModuleRuntime?, moduleID: String) async throws -> JSValue {
        runtime?.lastException = nil
        ModuleLoadMark.mark(moduleID)
        let answer = method.call(withArguments: args)
        ModuleLoadMark.clear(moduleID)
        guard let promise = answer else {
            throw ModuleError.callFailed("method returned nothing")
        }
        if promise.isUndefined {
            if let thrown = runtime?.lastException { throw ModuleError.threw(thrown) }
            return promise
        }
        if !promise.isObject || promise.objectForKeyedSubscript("then").isUndefined {
            return promise
        }
        let promiseContext = promise.context
        let pending = Locked<CheckedContinuation<JSValueBox, Error>?>(nil)
        @Sendable func settle(_ result: Result<JSValueBox, Error>) {
            pending.withLock { continuation in
                continuation?.resume(with: result)
                continuation = nil
            }
        }
        let box = try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<JSValueBox, Error>) in
                pending.set(continuation)
                if Task.isCancelled {
                    settle(.failure(CancellationError()))
                    return
                }
                let resolveBlock: @convention(block) (JSValue) -> Void = { value in
                    settle(.success(JSValueBox(value)))
                }
                let rejectBlock: @convention(block) (JSValue) -> Void = { error in
                    settle(.failure(ModuleError.threw(error.toString() ?? "unknown error")))
                }
                promise.invokeMethod(
                    "then",
                    withArguments: [
                        JSValue(object: resolveBlock, in: promiseContext) as Any,
                        JSValue(object: rejectBlock, in: promiseContext) as Any,
                    ]
                )
            }
        } onCancel: {
            settle(.failure(CancellationError()))
        }
        return box.value
    }

    private func call(_ name: String, moduleID: String, args: [Any], handing: [ModuleHandoff.Credential] = []) async throws -> JSValue {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript(name), !method.isUndefined else {
            throw ModuleError.methodMissing(name)
        }
        return try await awaitJS(method, args: args + [callContext(moduleID, handing: handing)], runtime: runtimes[moduleID], moduleID: moduleID)
    }

    func searchTracks(moduleID: String, query: String, limit: Int = 25) async throws -> [ModuleTrack] {
        let result = try await call("searchTracks", moduleID: moduleID, args: [query, limit])
        let hosts = handBackHosts(moduleID)
        let servers = ownServers(moduleID)
        return Self.rows(result.property("tracks")?.toArray()).compactMap { Self.decodeTrack($0, hosts: hosts, servers: servers) }
    }

    func streamURL(moduleID: String, trackID: String) async throws -> ModuleStreamResult {
        let result = try await ready("getTrackStreamUrl", moduleID: moduleID, trackID: trackID)
        guard let url = handedOut(result, keys: ["streamUrl"], moduleID: moduleID) else {
            throw ModuleError.noStream("Module returned no usable stream URL.")
        }
        let echoed = result.objectForKeyedSubscript("track")
        var declaredQuality: String?
        var bitrate: Int?
        if let dict = echoed?.toDictionary() as? [String: Any] {
            declaredQuality = dict["audioQuality"] as? String
            if let bps = (dict["bitrate"] as? NSNumber)?.intValue, bps > 0 {
                bitrate = bps
            }
        }
        return ModuleStreamResult(streamURL: url,
                                  declaredQuality: declaredQuality, bitrate: bitrate)
    }

    func downloadURL(moduleID: String, trackID: String) async throws -> URL? {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript("getTrackDownloadUrl"),
              !method.isUndefined else { return nil }
        let result = try await ready("getTrackDownloadUrl", moduleID: moduleID, trackID: trackID)
        return handedOut(result, keys: ["downloadUrl", "streamUrl"], moduleID: moduleID)
    }

    private func ready(_ name: String, moduleID: String, trackID: String) async throws -> JSValue {
        let requested = quality(moduleID, try moduleObject(moduleID))
        var wait = ModuleWait()
        while true {
            let result = try await call(name, moduleID: moduleID, args: [trackID, requested])
            guard result.property("pending")?.toBool() == true else { return result }
            guard let seconds = wait.next(asked: result.property("retryAfter")?.toDouble()) else {
                throw ModuleError.noStream(ModuleWait.givenUp)
            }
            await Work.pause(seconds)
            try Task.checkCancellation()
        }
    }

    private func handedOut(_ result: JSValue, keys: [String], moduleID: String) -> URL? {
        let hosts = handBackHosts(moduleID)
        let servers = ownServers(moduleID)
        for key in keys {
            guard let url = result.text(key).flatMap(Self.webURL),
                  ModuleHosts.handsBack(url, hosts: hosts, servers: servers) else { continue }
            guard let server = servers.first(where: { $0.holds(url) }), let runtime = runtimes[moduleID] else { return url }
            let given = (result.property("headers")?.toDictionary() as? [String: Any] ?? [:]).compactMapValues { $0 as? String }
            guard let filled = runtime.secrets.fill(ModuleSecrets.Request(url: url.absoluteString, headers: given, body: nil)),
                  let out = URL(string: filled.url), server.holds(out) else { return nil }
            ModuleServerKeys.keep(filled.headers, for: server)
            return out
        }
        return nil
    }

    func callAny(moduleID: String, method name: String, args: [Any], handing: [ModuleHandoff.Credential] = []) async throws -> Any? {
        Self.plainValue(try await call(name, moduleID: moduleID, args: args, handing: handing))
    }

    private static func plainValue(_ value: JSValue) -> Any? {
        if value.isUndefined || value.isNull { return nil }
        if value.isString { return value.toString() }
        if value.isBoolean { return value.toBool() }
        if value.isNumber { return value.toNumber() }
        if value.isArray { return value.toArray() }
        return value.toDictionary()
    }

    private static let legacySettingsAdopted = "AMRModuleSettingsByAddress.v1"

    private static func settingNamespace(of module: ModuleInfo) -> String {
        ModuleOrigin.settings(moduleID: module.moduleID, origin: origin(of: module.sourceURL))
    }

    private static func saved(_ key: String, in namespace: String?) -> String? {
        namespace.flatMap { KeychainStore.fileValue(account: ModuleOrigin.sealed(ModuleOrigin.setting(key, in: $0))) }
    }

    static func settingValue(_ module: ModuleInfo, key: String) -> String? {
        saved(key, in: settingNamespace(of: module))
    }

    static func setSettingValue(_ value: String?, module: ModuleInfo, key: String) {
        let account = ModuleOrigin.sealed(ModuleOrigin.setting(key, in: settingNamespace(of: module)))
        KeychainStore.updateFileValues(prefix: ModuleOrigin.sealedPrefix) { $0[account] = value }
    }

    private static func forgetSettings(_ moduleID: String) {
        let every = ModuleOrigin.everySetting(moduleID: moduleID)
        for key in FileDefaults.shared.keys where key.hasPrefix(every) {
            FileDefaults.shared.removeObject(forKey: key)
        }
        KeychainStore.updateFileValues(prefix: ModuleOrigin.sealed(every)) { $0.removeAll() }
    }

    static func moveSettings(moduleID: String, from old: URL, to new: URL) {
        let defaults = FileDefaults.shared
        let from = ModuleOrigin.settings(moduleID: moduleID, origin: origin(of: old))
        let to = ModuleOrigin.settings(moduleID: moduleID, origin: origin(of: new))
        guard from != to else { return }
        for key in defaults.keys where key.hasPrefix(from) {
            let target = to + key.dropFirst(from.count)
            if defaults.object(forKey: target) == nil {
                defaults.set(defaults.object(forKey: key), forKey: target)
            }
            defaults.removeObject(forKey: key)
        }
        KeychainStore.updateFileValues(prefix: ModuleOrigin.sealed(ModuleOrigin.everySetting(moduleID: moduleID))) {
            ModuleOrigin.moveSealed(&$0, from: from, to: to)
        }
    }

    static func adoptLegacySettings(_ installed: [ModuleInfo]) {
        let defaults = FileDefaults.shared
        if !defaults.bool(forKey: legacySettingsAdopted) {
            let plan = ModuleOrigin.legacySettings(
                saved: defaults.keys,
                installed: installed.map { (moduleID: $0.moduleID, origin: origin(of: $0.sourceURL), keys: $0.settings.map(\.key)) })
            for (legacy, current) in plan.copy where defaults.object(forKey: current) == nil {
                if let value = defaults.object(forKey: legacy) { defaults.set(value, forKey: current) }
            }
            plan.drop.forEach(defaults.removeObject(forKey:))
            defaults.set(true, forKey: legacySettingsAdopted)
        }
        ModuleOrigin.sealPlainSettings(keys: defaults.keys, plain: defaults.string(forKey:),
                                       drop: defaults.removeObject(forKey:)) {
            KeychainStore.updateFileValues(prefix: ModuleOrigin.sealedPrefix, $0)
        }
    }

    private func callContext(_ moduleID: String, handing: [ModuleHandoff.Credential] = []) -> [String: Any] {
        guard let object = moduleObjects[moduleID] else { return ["settings": [String: Any]()] }
        let runtime = runtimes[moduleID]
        let namespace = runtime?.settingNamespace
        var settings: [String: Any] = [:]
        var context: [String: Any] = [:]
        let declared = Self.settings(from: object.objectForKeyedSubscript("settings"))
        var servers: [String: ModuleServer] = [:]
        for setting in declared where ModuleServer.isServer(type: setting.type) {
            let typed = Self.saved(setting.key, in: namespace) ?? ""
            let server = try? ModuleServer.read(typed).get()
            servers[setting.key] = server
            settings[setting.key] = ["value": server?.address ?? ""]
        }
        runtime?.servers = servers
        for setting in declared where !ModuleServer.isServer(type: setting.type) {
            var value = Self.saved(setting.key, in: namespace) ?? setting.defaultValue ?? ""
            if ModuleSecrets.isSecret(type: setting.type) { value = value.trimmingCharacters(in: .whitespacesAndNewlines) }
            if ModuleSecrets.isSecret(type: setting.type), !value.isEmpty {
                guard let runtime else { continue }
                value = runtime.secrets.placeholder(for: value, hosts: ModuleSecrets.sendsTo(setting.sendsTo, hosts: runtime.hosts, servers: servers),
                                                    signs: setting.signs)
            }
            settings[setting.key] = ["value": setting.type == "toggle" ? (value == "true") as Any : value as Any]
        }
        context["settings"] = settings
        if let runtime, !handing.isEmpty {
            var credentials: [String: String] = [:]
            for credential in handing where !credential.value.isEmpty {
                credentials[credential.name] = runtime.secrets.placeholder(for: credential.value, hosts: credential.hosts, signs: credential.signs)
            }
            context["credentials"] = credentials
        }
        return context
    }

    func text(moduleID: String, key: String) -> String? {
        guard let value = moduleObjects[moduleID]?.objectForKeyedSubscript(key), value.isString else { return nil }
        return value.toString()
    }

    private func moduleObject(_ moduleID: String) throws -> JSValue {
        guard let object = moduleObjects[moduleID] else {
            throw ModuleError.notInstalled(moduleID)
        }
        return object
    }

    static func quality(in namespace: String?, declared: [ModuleSetting]) -> String {
        let setting = declared.first { $0.key == "quality" }
        return saved("quality", in: namespace)
            ?? setting?.defaultValue ?? setting?.options.last?.value ?? "HIGH"
    }

    private func quality(_ moduleID: String, _ object: JSValue) -> String {
        Self.quality(in: runtimes[moduleID]?.settingNamespace,
                     declared: Self.settings(from: object.objectForKeyedSubscript("settings")))
    }

    private static func decodeTrack(_ dict: [String: Any], hosts: [String], servers: [ModuleServer]) -> ModuleTrack? {
        guard let id = dict["id"] as? String ?? (dict["id"] as? NSNumber)?.stringValue,
              !id.isEmpty else { return nil }
        let title = TagText.cappedLine(dict["title"] as? String ?? dict["name"] as? String ?? "Untitled")
        let artist = TagText.cappedLine(dict["artist"] as? String ?? dict["artistName"] as? String ?? "")
        let album = (dict["album"] as? String ?? dict["albumName"] as? String).map(TagText.cappedLine)
        let albumArtist = (dict["albumArtist"] as? String ?? dict["albumArtistName"] as? String).map(TagText.cappedLine)
        let seconds = SongLength.reported(seconds: dict["duration"], milliseconds: dict["durationMs"])
        let artworkString = dict["albumCover"] as? String
            ?? dict["artwork"] as? String
            ?? dict["image"] as? String
            ?? dict["thumbnail"] as? String
        let artwork = artworkString.flatMap { Self.upscaledArtworkURL(from: $0) }
            .flatMap { ModuleHosts.handsBack($0, hosts: hosts, servers: servers) ? $0 : nil }
        return ModuleTrack(id: id, title: title, artistName: artist,
                           albumTitle: album, albumArtistName: albumArtist,
                           duration: seconds, artworkURL: artwork)
    }

    private static func upscaledArtworkURL(from string: String) -> URL? {
        var s = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { return nil }
        if s.contains("googleusercontent.com") {
            s = s.replacingOccurrences(of: #"=w\d+-h\d+"#, with: "=w544-h544", options: .regularExpression)
            s = s.replacingOccurrences(of: #"=s\d+"#, with: "=s544", options: .regularExpression)
            s = s.replacingOccurrences(of: "w60-h60", with: "w544-h544")
            s = s.replacingOccurrences(of: "w120-h120", with: "w544-h544")
        }
        return webURL(s)
    }

    private static func settingString(_ raw: Any?) -> String? {
        switch raw {
        case let s as String: return s
        case let n as NSNumber:
            return CFGetTypeID(n) == CFBooleanGetTypeID() ? (n.boolValue ? "true" : "false") : n.stringValue
        default: return nil
        }
    }

    static func settings(from value: JSValue?) -> [ModuleSetting] {
        guard let value, let dict = value.toDictionary() as? [String: Any] else { return [] }
        let ordered = (value.context.objectForKeyedSubscript("Object")?
            .invokeMethod("keys", withArguments: [value])?.toArray() as? [String]) ?? Array(dict.keys)
        return ordered.compactMap { key -> ModuleSetting? in
            guard let setting = dict[key] as? [String: Any] else { return nil }
            let options = Self.rows(setting["options"]).compactMap { option -> ModuleSetting.Option? in
                guard let optionValue = Self.settingString(option["value"]) else { return nil }
                return ModuleSetting.Option(label: option["label"] as? String ?? optionValue, value: optionValue)
            }
            return ModuleSetting(key: key,
                                 label: setting["label"] as? String ?? key,
                                 type: setting["type"] as? String ?? "selector",
                                 description: setting["description"] as? String,
                                 options: options,
                                 defaultValue: Self.settingString(setting["defaultValue"]),
                                 sendsTo: (setting["sendsTo"] as? [Any])?.map { "\($0)" },
                                 signs: setting["signs"] as? Bool ?? false)
        }
    }
}

final class ModuleRedirects: NSObject, URLSessionTaskDelegate, Sendable {
    let hosts = Locked<[String]>([])
    let servers = Locked<[ModuleServer]>([])
    let keepsHost = Locked<Set<Int>>([])

    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest) async -> URLRequest? {
        guard let from = task.currentRequest?.url ?? response.url, let to = request.url,
              ModuleHosts.allowsRedirect(from: from, to: to, hosts: hosts.current, servers: servers.current) else { return nil }
        if keepsHost.current.contains(task.taskIdentifier), from.host?.lowercased() != to.host?.lowercased() { return nil }
        return request
    }
}

enum ModuleError: LocalizedError, ListenerFacingError {
    case notInstalled(String)
    case loadFailed(String)
    case scriptBroken(String)
    case callFailed(String)
    case threw(String)
    case methodMissing(String)
    case noStream(String)

    var errorDescription: String? {
        switch self {
        case .notInstalled: "That module isn't installed."
        case .loadFailed(let message): message
        case .scriptBroken: "Its script has an error, so it can't be loaded."
        case .callFailed: "It didn't answer."
        case .threw: "It answered with an error."
        case .methodMissing(let name): "Module doesn't implement \(name)."
        case .noStream(let message): message
        }
    }

    var detail: String? {
        switch self {
        case .scriptBroken(let text), .callFailed(let text), .threw(let text): text
        case .notInstalled, .loadFailed, .methodMissing, .noStream: nil
        }
    }
}
