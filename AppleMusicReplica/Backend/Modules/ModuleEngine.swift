import Foundation
import JavaScriptCore
import CryptoKit
import Security
import os

@MainActor
final class ModuleEngine {
    static let shared = ModuleEngine()

    private var moduleObjects: [String: JSValue] = [:]
    private var contexts: [String: JSContext] = [:]

    private final class StorageNamespace { var prefix: String? }

    private final class WeakContextBox: @unchecked Sendable {
        weak var value: JSContext?
        init(_ value: JSContext) { self.value = value }
    }

    private static let storagePrefix = "moduleStorage."
    private let defaults = UserDefaults.standard

    private init() {}

    private func makeContext(namespace: StorageNamespace) -> JSContext {
        let context = JSContext()!
        context.name = "8SPINE Module Engine"
        context.exceptionHandler = { _, exception in
            let message = exception?.toString() ?? "unknown JS error"
            os_log(.error, "[Modules] JS exception: %{public}@", message)
        }
        installHostBridges(in: context, namespace: namespace)
        return context
    }

    private var timerWork: [Int: DispatchWorkItem] = [:]
    private var nextTimerID = 1
    private func installHostBridges(in context: JSContext, namespace: StorageNamespace) {
        let ownContext = WeakContextBox(context)
        let log: @convention(block) (String) -> Void = { message in
            os_log("[Modules] %{public}@", message)
        }
        context.setObject(log, forKeyedSubscript: "__nativeLog" as NSString)

        let nativeFetch: @convention(block) (String, String, JSValue) -> Void = { [weak self] urlString, optsJSON, callback in
            guard let self else { return }
            let callbackBox = JSCallback(callback)
            guard let url = URL(string: urlString),
                  let scheme = url.scheme?.lowercased(),
                  scheme == "http" || scheme == "https" else {
                DispatchQueue.main.async {
                    callbackBox.value.call(withArguments: [
                        "fetch: only http(s) URLs are allowed" as NSString, NSNull(),
                    ])
                }
                return
            }
            let opts = (try? JSONSerialization.jsonObject(with: Data(optsJSON.utf8))) as? [String: Any] ?? [:]
            Self.startFetch(url: urlString, options: opts) { response in
                DispatchQueue.main.async {
                    callbackBox.value.call(withArguments: [NSNull(), response.jsonString() as NSString])
                    ownContext.value?.evaluateScript("void 0")
                }
            }
        }
        context.setObject(nativeFetch, forKeyedSubscript: "__nativeFetch" as NSString)

        func storageKey(_ key: String) -> String? {
            namespace.prefix.map { Self.storagePrefix + $0 + key }
        }
        let notReady = "AsyncStorage: module not loaded yet" as NSString
        let nativeGet: @convention(block) (String, JSValue) -> Void = { [weak self] key, callback in
            guard let self else { return }
            let callbackBox = JSCallback(callback)
            guard let full = storageKey(key) else {
                DispatchQueue.main.async { callbackBox.value.call(withArguments: [notReady, NSNull()]) }
                return
            }
            let value = self.defaults.string(forKey: full) ?? ""
            DispatchQueue.main.async {
                callbackBox.value.call(withArguments: [NSNull(), value as NSString])
            }
        }
        context.setObject(nativeGet, forKeyedSubscript: "__nativeGet" as NSString)

        let nativeSet: @convention(block) (String, String, JSValue) -> Void = { [weak self] key, value, callback in
            guard let self else { return }
            let callbackBox = JSCallback(callback)
            guard let full = storageKey(key) else {
                DispatchQueue.main.async { callbackBox.value.call(withArguments: [notReady]) }
                return
            }
            self.defaults.set(value, forKey: full)
            DispatchQueue.main.async {
                callbackBox.value.call(withArguments: [NSNull()])
            }
        }
        context.setObject(nativeSet, forKeyedSubscript: "__nativeSet" as NSString)

        let nativeRemove: @convention(block) (String, JSValue) -> Void = { [weak self] key, callback in
            guard let self else { return }
            let callbackBox = JSCallback(callback)
            guard let full = storageKey(key) else {
                DispatchQueue.main.async { callbackBox.value.call(withArguments: [notReady]) }
                return
            }
            self.defaults.removeObject(forKey: full)
            DispatchQueue.main.async {
                callbackBox.value.call(withArguments: [NSNull()])
            }
        }
        context.setObject(nativeRemove, forKeyedSubscript: "__nativeRemove" as NSString)

        let nativeTimer: @convention(block) (Double, JSValue) -> Int = { [weak self] ms, callback in
            guard let self else { return 0 }
            let id = self.nextTimerID
            self.nextTimerID += 1
            let callbackBox = JSCallback(callback)
            let work = DispatchWorkItem { [weak self] in
                callbackBox.value.call(withArguments: [])
                self?.timerWork.removeValue(forKey: id)
                ownContext.value?.evaluateScript("void 0")
            }
            self.timerWork[id] = work
            DispatchQueue.main.asyncAfter(deadline: .now() + max(0, ms) / 1000, execute: work)
            return id
        }
        context.setObject(nativeTimer, forKeyedSubscript: "__nativeTimer" as NSString)

        let nativeClearTimer: @convention(block) (Int) -> Void = { [weak self] id in
            guard let self, let work = self.timerWork.removeValue(forKey: id) else { return }
            work.cancel()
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
          globalThis.console = {
            log:   function () { __nativeLog(Array.prototype.map.call(arguments, stringifyArg).join(' ')); },
            info:  function () { __nativeLog(Array.prototype.map.call(arguments, stringifyArg).join(' ')); },
            warn:  function () { __nativeLog('WARN ' + Array.prototype.map.call(arguments, stringifyArg).join(' ')); },
            error: function () { __nativeLog('ERROR ' + Array.prototype.map.call(arguments, stringifyArg).join(' ')); }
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
              __nativeFetch(url, JSON.stringify(native), function (err, payloadJSON) {
                if (settled) return;
                settled = true;
                if (err && err !== null) { reject(new TypeError(String(err))); return; }
                try { resolve(__makeResponse(JSON.parse(payloadJSON), url)); } catch (e) { reject(e); }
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
            _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
            return Data(bytes).base64EncodedString()
        }
        context.setObject(nativeRandom, forKeyedSubscript: "__nativeRandom" as NSString)
        let nativeDigest: @convention(block) (String, String) -> String = { algorithm, b64 in
            let data = Data(base64Encoded: b64) ?? Data()
            switch algorithm.uppercased().replacingOccurrences(of: "-", with: "") {
            case "SHA1": return Data(Insecure.SHA1.hash(data: data)).base64EncodedString()
            case "SHA256": return Data(SHA256.hash(data: data)).base64EncodedString()
            case "SHA384": return Data(SHA384.hash(data: data)).base64EncodedString()
            case "SHA512": return Data(SHA512.hash(data: data)).base64EncodedString()
            case "MD5": return Data(Insecure.MD5.hash(data: data)).base64EncodedString()
            default: return ""
            }
        }
        context.setObject(nativeDigest, forKeyedSubscript: "__nativeDigest" as NSString)
        let nativeHmac: @convention(block) (String, String, String) -> String = { algorithm, keyB64, dataB64 in
            let key = SymmetricKey(data: Data(base64Encoded: keyB64) ?? Data())
            let data = Data(base64Encoded: dataB64) ?? Data()
            switch algorithm.uppercased().replacingOccurrences(of: "-", with: "") {
            case "SHA1": return Data(HMAC<Insecure.SHA1>.authenticationCode(for: data, using: key)).base64EncodedString()
            case "SHA256": return Data(HMAC<SHA256>.authenticationCode(for: data, using: key)).base64EncodedString()
            case "SHA384": return Data(HMAC<SHA384>.authenticationCode(for: data, using: key)).base64EncodedString()
            case "SHA512": return Data(HMAC<SHA512>.authenticationCode(for: data, using: key)).base64EncodedString()
            default: return ""
            }
        }
        context.setObject(nativeHmac, forKeyedSubscript: "__nativeHmac" as NSString)

        context.evaluateScript(shim)
        context.evaluateScript(Self.webPolyfills)
    }

    private nonisolated static func startFetch(url urlString: String,
                                              options: [String: Any],
                                              completion: @escaping @Sendable (FetchResponsePayload) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(FetchResponsePayload(status: 0, body: "", url: urlString))
            return
        }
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
        // Scraper-style modules (Apple Music web) need browser-like default
        // headers; real Safari UA + Accept language keep Apple's edge from
        // returning empty pages. Module-supplied headers win.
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

        URLSession.shared.dataTask(with: request) { data, response, _ in
            let http = response as? HTTPURLResponse
            let status = http?.statusCode ?? 0
            let data = data ?? Data()
            let text = String(data: data, encoding: .utf8)
                ?? String(data: data, encoding: .isoLatin1)
                ?? ""
            var headers: [String: String] = [:]
            for (k, v) in http?.allHeaderFields ?? [:] {
                headers[String(describing: k).lowercased()] = String(describing: v)
            }
            completion(FetchResponsePayload(
                status: status, body: text,
                url: http?.url?.absoluteString ?? urlString,
                headers: headers,
                bodyBase64: data.base64EncodedString(),
                statusText: Self.reasonPhrase(status)))
        }.resume()
    }

    private final class JSCallback: @unchecked Sendable {
        let value: JSValue
        init(_ value: JSValue) { self.value = value }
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

    private struct FetchResponsePayload {
        let status: Int
        let body: String
        let url: String
        var headers: [String: String] = [:]
        var bodyBase64 = ""
        var statusText = ""

        func jsonString() -> String {
            let dict: [String: Any] = ["status": status, "body": body, "url": url,
                                       "headers": headers, "bodyBase64": bodyBase64,
                                       "statusText": statusText]
            let data = (try? JSONSerialization.data(withJSONObject: dict)) ?? Data("{}".utf8)
            return String(data: data, encoding: .utf8) ?? "{}"
        }
    }

    func install(script rawScript: String, sourceURL: URL) throws -> ModuleInfo {
        let code = Self.unwrapModuleScript(rawScript)
        let namespace = StorageNamespace()
        let context = makeContext(namespace: namespace)
        let wrapper = """
        (function () {
          var module = (function () {
        \(code)
          })();
          var AsyncStorage = {
            getItem: function (key) {
              return new Promise(function (resolve, reject) {
                __nativeGet(String(key), function (err, value) {
                  if (err && err !== null) { reject(new Error(String(err))); return; }
                  resolve(value === '' || value == null ? null : value);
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
          return module;
        })()
        """
        guard let result = context.evaluateScript(wrapper), !result.isUndefined, !result.isNull else {
            throw ModuleError.loadFailed("Module evaluated to nothing (bad `return { ... }`?).")
        }
        guard let moduleID = result.objectForKeyedSubscript("id")?.toString(),
              !moduleID.isEmpty else {
            throw ModuleError.loadFailed("Module has no `id`.")
        }
        let name = result.objectForKeyedSubscript("name")?.toString() ?? moduleID
        let type = result.objectForKeyedSubscript("type")?.toString() ?? "MODULE"
        let capabilities = Self.capabilities(of: result)

        if type == "MODULE", !capabilities.contains("search") {
            throw ModuleError.loadFailed("\(name): a source module must export `searchTracks`.")
        }
        if type == "TRACKER", !capabilities.contains("tracker") {
            throw ModuleError.loadFailed("\(name): a tracker module must export `resolveLinks`.")
        }
        if type == "WEB", !capabilities.contains("web") {
            throw ModuleError.loadFailed("\(name): a web module must export `applePage` or `ampGet`.")
        }
        if type == "LYRICS", !capabilities.contains("lyrics") {
            throw ModuleError.loadFailed("\(name): a lyrics module must export `getLyrics`.")
        }
        if type == "ARTWORK", !capabilities.contains("animatedArtwork") {
            throw ModuleError.loadFailed("\(name): an artwork module must export `getAnimatedArtwork` or `getAnimatedArtistArtwork`.")
        }

        let origin = SHA256.hash(data: Data(sourceURL.absoluteString.utf8)).prefix(4).map { String(format: "%02x", $0) }.joined()
        namespace.prefix = "\(moduleID)@\(origin)."
        moduleObjects[moduleID] = result
        contexts[moduleID] = context
        return ModuleInfo(
            moduleID: moduleID,
            name: name,
            version: result.objectForKeyedSubscript("version")?.toString() ?? "0",
            author: result.objectForKeyedSubscript("author")?.toString(),
            description: result.objectForKeyedSubscript("description")?.toString(),
            capabilities: capabilities,
            sourceURL: sourceURL,
            settings: Self.settings(from: result.objectForKeyedSubscript("settings"))
        )
    }

    private static func capabilities(of object: JSValue) -> [String] {
        func has(_ method: String) -> Bool {
            guard let value = object.objectForKeyedSubscript(method) else { return false }
            return !value.isUndefined && !value.isNull && !value.toString().isEmpty
        }
        var capabilities: [String] = []
        if has("searchTracks") { capabilities.append("search") }
        if has("getAlbum") { capabilities.append("album") }
        if has("getArtist") { capabilities.append("artist") }
        if has("getPlaylist") { capabilities.append("playlist") }
        if has("getAnimatedArtwork") || has("getAnimatedArtistArtwork") {
            capabilities.append("animatedArtwork")
        }
        if has("getLyrics") { capabilities.append("lyrics") }
        if has("applePage") || has("ampGet") { capabilities.append("web") }
        if has("resolveLinks") { capabilities.append("tracker") }
        if has("getArtistBio") { capabilities.append("artistBio") }
        return capabilities
    }

    func remove(moduleID: String) {
        moduleObjects[moduleID] = nil
        contexts[moduleID] = nil
    }

    func isInstalled(_ moduleID: String) -> Bool {
        moduleObjects[moduleID] != nil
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

    private func awaitJS(_ method: JSValue, args: [Any]) async throws -> JSValue {
        guard let promise = method.call(withArguments: args) else {
            throw ModuleError.callFailed("method returned nothing")
        }
        guard !promise.isUndefined else {
            throw ModuleError.callFailed("method returned undefined")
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
                    settle(.failure(ModuleError.callFailed(error.toString() ?? "unknown error")))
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

    func searchTracks(moduleID: String, query: String, limit: Int = 25) async throws -> [ModuleTrack] {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript("searchTracks"), !method.isUndefined else {
            throw ModuleError.methodMissing("searchTracks")
        }
        let result = try await awaitJS(method, args: [query, limit, callContext(moduleID)])
        guard let items = result.objectForKeyedSubscript("tracks")?.toArray() as? [[String: Any]] else { return [] }
        return items.compactMap { Self.decodeTrack($0) }
    }

    func streamURL(moduleID: String, trackID: String, quality: String?) async throws -> ModuleStreamResult {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript("getTrackStreamUrl"), !method.isUndefined else {
            throw ModuleError.methodMissing("getTrackStreamUrl")
        }
        let requested = quality ?? Self.settingValue(moduleID: moduleID, key: "quality")
            ?? Self.preferredQuality(for: object) ?? "HIGH"
        let result = try await awaitJS(method, args: [trackID, requested, callContext(moduleID)])
        guard let urlString = result.objectForKeyedSubscript("streamUrl")?.toString(),
              let url = URL(string: urlString), url.scheme != nil else {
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

    func downloadURL(moduleID: String, trackID: String, quality: String?) async throws -> URL? {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript("getTrackDownloadUrl"),
              !method.isUndefined else { return nil }
        let requested = quality ?? Self.settingValue(moduleID: moduleID, key: "quality")
            ?? Self.preferredQuality(for: object) ?? "HIGH"
        let result = try await awaitJS(method, args: [trackID, requested, callContext(moduleID)])
        for key in ["downloadUrl", "streamUrl"] {
            if let string = result.objectForKeyedSubscript(key)?.toString(),
               let url = URL(string: string), url.scheme != nil {
                return url
            }
        }
        return nil
    }

    func callObject(moduleID: String, method name: String, args: [Any]) async throws -> [String: Any] {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript(name), !method.isUndefined else {
            throw ModuleError.methodMissing(name)
        }
        let result = try await awaitJS(method, args: args + [callContext(moduleID)])
        guard let dict = result.toDictionary() as? [String: Any] else {
            return [:]
        }
        return dict
    }

    func callAny(moduleID: String, method name: String, args: [Any]) async throws -> Any? {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript(name), !method.isUndefined else {
            throw ModuleError.methodMissing(name)
        }
        return Self.plainValue(try await awaitJS(method, args: args + [callContext(moduleID)]))
    }

    private static func plainValue(_ value: JSValue) -> Any? {
        if value.isUndefined || value.isNull { return nil }
        if value.isString { return value.toString() }
        if value.isBoolean { return value.toBool() }
        if value.isNumber { return value.toNumber() }
        if value.isArray { return value.toArray() }
        return value.toDictionary()
    }

    private nonisolated static let settingPrefix = "moduleSetting."

    nonisolated static func settingValue(moduleID: String, key: String) -> String? {
        UserDefaults.standard.string(forKey: settingPrefix + moduleID + "." + key)
    }

    static func setSettingValue(_ value: String?, moduleID: String, key: String) {
        let k = settingPrefix + moduleID + "." + key
        if let value { UserDefaults.standard.set(value, forKey: k) } else { UserDefaults.standard.removeObject(forKey: k) }
    }

    private func callContext(_ moduleID: String) -> [String: Any] {
        guard let object = moduleObjects[moduleID] else { return ["settings": [String: Any]()] }
        var settings: [String: Any] = [:]
        var context: [String: Any] = [:]
        for setting in Self.settings(from: object.objectForKeyedSubscript("settings")) {
            let value = Self.settingValue(moduleID: moduleID, key: setting.key) ?? setting.defaultValue ?? ""
            settings[setting.key] = ["value": setting.type == "toggle" ? (value == "true") as Any : value as Any]
        }
        context["settings"] = settings
        return context
    }

    func moduleObject(_ moduleID: String) throws -> JSValue {
        guard let object = moduleObjects[moduleID] else {
            throw ModuleError.notInstalled(moduleID)
        }
        return object
    }

    private static func preferredQuality(for module: JSValue) -> String? {
        guard let settings = module.objectForKeyedSubscript("settings") else { return nil }
        guard let quality = settings.objectForKeyedSubscript("quality") else { return nil }
        if let defaultString = quality.objectForKeyedSubscript("defaultValue")?.toString() {
            return defaultString
        }
        if let options = quality.objectForKeyedSubscript("options")?.toArray() as? [[String: Any]],
           let last = options.last?["value"] as? String {
            return last
        }
        return nil
    }

    private static func decodeTrack(_ dict: [String: Any]) -> ModuleTrack? {
        guard let id = dict["id"] as? String ?? (dict["id"] as? NSNumber)?.stringValue,
              !id.isEmpty else { return nil }
        let title = dict["title"] as? String ?? dict["name"] as? String ?? "Untitled"
        let artist = dict["artist"] as? String ?? dict["artistName"] as? String ?? ""
        let album = dict["album"] as? String ?? dict["albumName"] as? String
        let albumArtist = dict["albumArtist"] as? String ?? dict["albumArtistName"] as? String
        let seconds: Double?
        if let number = dict["duration"] as? NSNumber {
            seconds = number.doubleValue
        } else if let number = dict["durationMs"] as? NSNumber {
            seconds = number.doubleValue / 1000
        } else {
            seconds = nil
        }
        let artworkString = dict["albumCover"] as? String
            ?? dict["artwork"] as? String
            ?? dict["image"] as? String
            ?? dict["thumbnail"] as? String
        let artwork = artworkString.flatMap { Self.upscaledArtworkURL(from: $0) }
        return ModuleTrack(id: id, title: title, artistName: artist,
                           albumTitle: album, albumArtistName: albumArtist,
                           duration: seconds, artworkURL: artwork)
    }

    /// YouTube Music Direct returns w60/w120 googleusercontent thumbs
    /// (60pt is visibly blurry on a 390pt phone). The same CDN serves
    /// w544 for free — verified 200 with identical path — so rewrite here
    /// once so every UI (list + Now Playing + lock screen) gets the
    /// high-res without touching each module's JS. Also upscales
    /// i.ytimg.com hqdefault -> maxresdefault.
    private static func upscaledArtworkURL(from string: String) -> URL? {
        var s = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { return nil }
        if s.contains("googleusercontent.com") {
            s = s.replacingOccurrences(of: #"=w\d+-h\d+"#, with: "=w544-h544", options: .regularExpression)
            s = s.replacingOccurrences(of: #"=s\d+"#, with: "=s544", options: .regularExpression)
            s = s.replacingOccurrences(of: "w60-h60", with: "w544-h544")
            s = s.replacingOccurrences(of: "w120-h120", with: "w544-h544")
        }
        if s.contains("ytimg.com") || s.contains("i.ytimg") {
            s = s.replacingOccurrences(of: "hqdefault", with: "maxresdefault")
            s = s.replacingOccurrences(of: "mqdefault", with: "maxresdefault")
            if s.contains("maxresdefault") == false, s.contains("sddefault") {
                s = s.replacingOccurrences(of: "sddefault", with: "maxresdefault")
            }
        }
        return URL(string: s)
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
            let options = (setting["options"] as? [[String: Any]])?.compactMap { option -> ModuleSetting.Option? in
                guard let optionValue = Self.settingString(option["value"]) else { return nil }
                return ModuleSetting.Option(label: option["label"] as? String ?? optionValue, value: optionValue)
            } ?? []
            return ModuleSetting(key: key,
                                 label: setting["label"] as? String ?? key,
                                 type: setting["type"] as? String ?? "selector",
                                 description: setting["description"] as? String,
                                 options: options,
                                 defaultValue: Self.settingString(setting["defaultValue"]))
        }
    }
}

extension ModuleEngine {
    static let webPolyfills = #"""
(function () {
  if (globalThis.__webPolyfillsInstalled) { return; }
  globalThis.__webPolyfillsInstalled = true;
  var G = globalThis;
  G.self = G.self || G; G.window = G.window || G;

  // ---- base64 ----
  var B64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  function bytesToB64(bytes) {
    var out = '', i;
    for (i = 0; i + 2 < bytes.length; i += 3) {
      var n = (bytes[i] << 16) | (bytes[i + 1] << 8) | bytes[i + 2];
      out += B64[(n >> 18) & 63] + B64[(n >> 12) & 63] + B64[(n >> 6) & 63] + B64[n & 63];
    }
    var rest = bytes.length - i;
    if (rest === 1) { var a = bytes[i] << 16; out += B64[(a >> 18) & 63] + B64[(a >> 12) & 63] + '=='; }
    else if (rest === 2) { var b = (bytes[i] << 16) | (bytes[i + 1] << 8); out += B64[(b >> 18) & 63] + B64[(b >> 12) & 63] + B64[(b >> 6) & 63] + '='; }
    return out;
  }
  function b64ToBytes(str) {
    str = String(str).replace(/[\s=]/g, '').replace(/-/g, '+').replace(/_/g, '/');
    var out = [], buf = 0, bits = 0;
    for (var i = 0; i < str.length; i++) {
      var v = B64.indexOf(str[i]);
      if (v < 0) throw new Error('InvalidCharacterError: invalid base64');
      buf = (buf << 6) | v; bits += 6;
      if (bits >= 8) { bits -= 8; out.push((buf >> bits) & 255); }
    }
    return new Uint8Array(out);
  }
  G.__bytesToB64 = bytesToB64; G.__b64ToBytes = b64ToBytes;
  G.btoa = G.btoa || function (s) {
    s = String(s); var bytes = new Array(s.length);
    for (var i = 0; i < s.length; i++) {
      var c = s.charCodeAt(i); if (c > 255) throw new Error('InvalidCharacterError: btoa expects Latin-1');
      bytes[i] = c;
    }
    return bytesToB64(bytes);
  };
  G.atob = G.atob || function (s) {
    var bytes = b64ToBytes(s), out = '';
    for (var i = 0; i < bytes.length; i++) out += String.fromCharCode(bytes[i]);
    return out;
  };

  // ---- TextEncoder / TextDecoder (UTF-8) ----
  if (!G.TextEncoder) {
    G.TextEncoder = function () { this.encoding = 'utf-8'; };
    G.TextEncoder.prototype.encode = function (s) {
      s = String(s === undefined ? '' : s);
      var out = [];
      for (var i = 0; i < s.length; i++) {
        var c = s.codePointAt(i);
        if (c > 0xffff) i++;
        if (c < 0x80) out.push(c);
        else if (c < 0x800) out.push(0xc0 | (c >> 6), 0x80 | (c & 63));
        else if (c < 0x10000) out.push(0xe0 | (c >> 12), 0x80 | ((c >> 6) & 63), 0x80 | (c & 63));
        else out.push(0xf0 | (c >> 18), 0x80 | ((c >> 12) & 63), 0x80 | ((c >> 6) & 63), 0x80 | (c & 63));
      }
      return new Uint8Array(out);
    };
  }
  if (!G.TextDecoder) {
    G.TextDecoder = function () { this.encoding = 'utf-8'; };
    G.TextDecoder.prototype.decode = function (input) {
      if (!input) return '';
      var b = input instanceof ArrayBuffer ? new Uint8Array(input)
        : new Uint8Array(input.buffer || input, input.byteOffset || 0, input.byteLength === undefined ? input.length : input.byteLength);
      var out = '', i = 0;
      while (i < b.length) {
        var c = b[i++], cp;
        if (c < 0x80) cp = c;
        else if (c < 0xe0) cp = ((c & 31) << 6) | (b[i++] & 63);
        else if (c < 0xf0) cp = ((c & 15) << 12) | ((b[i++] & 63) << 6) | (b[i++] & 63);
        else cp = ((c & 7) << 18) | ((b[i++] & 63) << 12) | ((b[i++] & 63) << 6) | (b[i++] & 63);
        out += String.fromCodePoint(cp);
      }
      return out;
    };
  }

  function toBytes(data) {
    if (data === undefined || data === null) return new Uint8Array(0);
    if (typeof data === 'string') return new TextEncoder().encode(data);
    if (data instanceof ArrayBuffer) return new Uint8Array(data);
    if (ArrayBuffer.isView(data)) return new Uint8Array(data.buffer, data.byteOffset, data.byteLength);
    return new TextEncoder().encode(String(data));
  }

  // ---- URLSearchParams ----
  if (!G.URLSearchParams) {
    var dec = function (s) { return decodeURIComponent(String(s).replace(/\+/g, ' ')); };
    var enc = function (s) { return encodeURIComponent(String(s)).replace(/%20/g, '+'); };
    G.URLSearchParams = function (init) {
      this._list = [];
      if (init === undefined || init === null) return;
      if (typeof init === 'string') {
        var q = init.charAt(0) === '?' ? init.slice(1) : init;
        var self = this;
        q.split('&').forEach(function (part) {
          if (!part) return;
          var eq = part.indexOf('=');
          self._list.push(eq < 0 ? [dec(part), ''] : [dec(part.slice(0, eq)), dec(part.slice(eq + 1))]);
        });
      } else if (Array.isArray(init)) {
        for (var i = 0; i < init.length; i++) this._list.push([String(init[i][0]), String(init[i][1])]);
      } else if (init instanceof G.URLSearchParams) {
        this._list = init._list.slice();
      } else if (typeof init === 'object') {
        for (var k in init) if (Object.prototype.hasOwnProperty.call(init, k)) this._list.push([k, String(init[k])]);
      }
    };
    var P = G.URLSearchParams.prototype;
    P.append = function (k, v) { this._list.push([String(k), String(v)]); this._sync(); };
    P.set = function (k, v) {
      k = String(k); var found = false, out = [];
      for (var i = 0; i < this._list.length; i++) {
        if (this._list[i][0] === k) { if (!found) { out.push([k, String(v)]); found = true; } }
        else out.push(this._list[i]);
      }
      if (!found) out.push([k, String(v)]);
      this._list = out; this._sync();
    };
    P.get = function (k) { for (var i = 0; i < this._list.length; i++) if (this._list[i][0] === String(k)) return this._list[i][1]; return null; };
    P.getAll = function (k) { return this._list.filter(function (e) { return e[0] === String(k); }).map(function (e) { return e[1]; }); };
    P.has = function (k) { return this.get(k) !== null; };
    P['delete'] = function (k) { this._list = this._list.filter(function (e) { return e[0] !== String(k); }); this._sync(); };
    P.forEach = function (fn, thisArg) { var l = this._list.slice(); for (var i = 0; i < l.length; i++) fn.call(thisArg, l[i][1], l[i][0], this); };
    P.keys = function () { return this._list.map(function (e) { return e[0]; })[Symbol.iterator](); };
    P.values = function () { return this._list.map(function (e) { return e[1]; })[Symbol.iterator](); };
    P.entries = function () { return this._list.map(function (e) { return [e[0], e[1]]; })[Symbol.iterator](); };
    P[Symbol.iterator] = P.entries;
    P.sort = function () { this._list.sort(function (a, b) { return a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0; }); this._sync(); };
    P.toString = function () { return this._list.map(function (e) { return enc(e[0]) + '=' + enc(e[1]); }).join('&'); };
    P._sync = function () { if (this._url) { var s = this.toString(); this._url._search = s ? '?' + s : ''; } };
    Object.defineProperty(P, 'size', { get: function () { return this._list.length; } });
  }

  // ---- URL ----
  if (!G.URL) {
    var RX = /^([a-zA-Z][a-zA-Z0-9+.\-]*:)\/\/(?:([^:@\/?#]*)(?::([^@\/?#]*))?@)?(\[[^\]]+\]|[^:\/?#]*)(?::(\d*))?([^?#]*)(\?[^#]*)?(#.*)?$/;
    var DEFAULT_PORT = { 'http:': '80', 'https:': '443', 'ws:': '80', 'wss:': '443' };
    var normalizePath = function (path) {
      var parts = path.split('/'), out = [];
      for (var i = 0; i < parts.length; i++) {
        var p = parts[i];
        if (p === '..') { if (out.length > 1) out.pop(); if (i === parts.length - 1) out.push(''); }
        else if (p === '.') { if (i === parts.length - 1) out.push(''); }
        else out.push(p);
      }
      var r = out.join('/');
      return r.charAt(0) === '/' ? r : '/' + r;
    };
    var resolve = function (rel, base) {
      if (/^[a-zA-Z][a-zA-Z0-9+.\-]*:/.test(rel)) return rel;
      var b = new G.URL(base);
      if (rel.slice(0, 2) === '//') return b.protocol + rel;
      if (rel.charAt(0) === '#') return b.href.split('#')[0] + rel;
      if (rel.charAt(0) === '?') return b.origin + b.pathname + rel;
      if (rel.charAt(0) === '/') return b.origin + rel;
      var dir = b.pathname.slice(0, b.pathname.lastIndexOf('/') + 1);
      return b.origin + dir + rel;
    };
    G.URL = function (input, base) {
      var s = String(input).trim();
      if (base !== undefined) s = resolve(s, String(base));
      var m = RX.exec(s);
      if (!m) throw new TypeError('Invalid URL: ' + s);
      this.protocol = m[1].toLowerCase();
      this.username = m[2] || ''; this.password = m[3] || '';
      this.hostname = (m[4] || '').toLowerCase();
      var port = m[5] || '';
      this.port = DEFAULT_PORT[this.protocol] === port ? '' : port;
      this.pathname = normalizePath(m[6] || '/');
      this._search = m[7] && m[7] !== '?' ? m[7] : '';
      this.hash = m[8] && m[8] !== '#' ? m[8] : '';
      this._params = null;
    };
    var U = G.URL.prototype;
    Object.defineProperty(U, 'host', { get: function () { return this.hostname + (this.port ? ':' + this.port : ''); } });
    Object.defineProperty(U, 'origin', { get: function () { return this.protocol + '//' + this.host; } });
    Object.defineProperty(U, 'search', {
      get: function () { return this._search; },
      set: function (v) { v = String(v); this._search = v && v !== '?' ? (v.charAt(0) === '?' ? v : '?' + v) : ''; this._params = null; }
    });
    Object.defineProperty(U, 'searchParams', { get: function () {
      if (!this._params) { this._params = new G.URLSearchParams(this._search); this._params._url = this; }
      return this._params;
    } });
    Object.defineProperty(U, 'href', {
      get: function () {
        var auth = this.username ? this.username + (this.password ? ':' + this.password : '') + '@' : '';
        return this.protocol + '//' + auth + this.host + this.pathname + this._search + this.hash;
      },
      set: function (v) { var u = new G.URL(v); for (var k in u) if (Object.prototype.hasOwnProperty.call(u, k)) this[k] = u[k]; }
    });
    U.toString = function () { return this.href; };
    U.toJSON = function () { return this.href; };
  }

  // ---- Headers ----
  if (!G.Headers) {
    G.Headers = function (init) {
      this._map = {};
      if (!init) return;
      var self = this;
      if (init instanceof G.Headers) init.forEach(function (v, k) { self.append(k, v); });
      else if (Array.isArray(init)) init.forEach(function (p) { self.append(p[0], p[1]); });
      else for (var k in init) if (Object.prototype.hasOwnProperty.call(init, k)) this.append(k, init[k]);
    };
    var H = G.Headers.prototype;
    H.append = function (k, v) { k = String(k).toLowerCase(); this._map[k] = this._map[k] !== undefined ? this._map[k] + ', ' + v : String(v); };
    H.set = function (k, v) { this._map[String(k).toLowerCase()] = String(v); };
    H.get = function (k) { var v = this._map[String(k).toLowerCase()]; return v === undefined ? null : v; };
    H.has = function (k) { return this._map[String(k).toLowerCase()] !== undefined; };
    H['delete'] = function (k) { delete this._map[String(k).toLowerCase()]; };
    H.forEach = function (fn, thisArg) { for (var k in this._map) fn.call(thisArg, this._map[k], k, this); };
    H.entries = function () { var m = this._map; return Object.keys(m).map(function (k) { return [k, m[k]]; })[Symbol.iterator](); };
    H.keys = function () { return Object.keys(this._map)[Symbol.iterator](); };
    H.values = function () { var m = this._map; return Object.keys(m).map(function (k) { return m[k]; })[Symbol.iterator](); };
    H[Symbol.iterator] = H.entries;
    H.toJSON = function () { return this._map; };
  }

  // ---- FormData (string fields; serialized as multipart by fetch) ----
  if (!G.FormData) {
    G.FormData = function () { this._list = []; };
    var F = G.FormData.prototype;
    F.append = function (k, v) { this._list.push([String(k), String(v)]); };
    F.set = function (k, v) { this['delete'](k); this.append(k, v); };
    F.get = function (k) { for (var i = 0; i < this._list.length; i++) if (this._list[i][0] === String(k)) return this._list[i][1]; return null; };
    F.getAll = function (k) { return this._list.filter(function (e) { return e[0] === String(k); }).map(function (e) { return e[1]; }); };
    F.has = function (k) { return this.get(k) !== null; };
    F['delete'] = function (k) { this._list = this._list.filter(function (e) { return e[0] !== String(k); }); };
    F.forEach = function (fn, thisArg) { var l = this._list.slice(); for (var i = 0; i < l.length; i++) fn.call(thisArg, l[i][1], l[i][0], this); };
    F.entries = function () { return this._list.slice()[Symbol.iterator](); };
    F[Symbol.iterator] = F.entries;
  }

  // ---- AbortController ----
  if (!G.AbortController) {
    G.AbortSignal = function () { this.aborted = false; this.reason = undefined; this._listeners = []; this.onabort = null; };
    G.AbortSignal.prototype.addEventListener = function (type, fn) { if (type === 'abort') this._listeners.push(fn); };
    G.AbortSignal.prototype.removeEventListener = function (type, fn) { this._listeners = this._listeners.filter(function (f) { return f !== fn; }); };
    G.AbortSignal.prototype.throwIfAborted = function () { if (this.aborted) throw this.reason; };
    G.AbortSignal.timeout = function (ms) { var c = new G.AbortController(); setTimeout(function () { c.abort(); }, ms); return c.signal; };
    G.AbortController = function () { this.signal = new G.AbortSignal(); };
    G.AbortController.prototype.abort = function (reason) {
      var s = this.signal; if (s.aborted) return;
      s.aborted = true; s.reason = reason === undefined ? __abortError() : reason;
      if (typeof s.onabort === 'function') s.onabort({ type: 'abort' });
      s._listeners.slice().forEach(function (fn) { fn({ type: 'abort' }); });
    };
  }
  G.__abortError = function () { var e = new Error('The operation was aborted.'); e.name = 'AbortError'; return e; };

  // ---- fetch plumbing (used by the shim's fetch) ----
  G.__prepareRequest = function (opts) {
    var out = {};
    if (opts.method) out.method = String(opts.method).toUpperCase();
    if (typeof opts.timeout === 'number') out.timeout = opts.timeout;
    var headers = new G.Headers(opts.headers || {});
    var body = opts.body;
    if (body !== undefined && body !== null) {
      if (typeof body === 'string') out.body = body;
      else if (body instanceof G.URLSearchParams) {
        out.body = body.toString();
        if (!headers.has('content-type')) headers.set('content-type', 'application/x-www-form-urlencoded;charset=UTF-8');
      } else if (body instanceof G.FormData) {
        var boundary = '----8spine' + Math.random().toString(16).slice(2);
        var parts = body._list.map(function (e) {
          return '--' + boundary + '\r\nContent-Disposition: form-data; name="' + e[0] + '"\r\n\r\n' + e[1] + '\r\n';
        });
        out.body = parts.join('') + '--' + boundary + '--\r\n';
        headers.set('content-type', 'multipart/form-data; boundary=' + boundary);
      } else if (body instanceof ArrayBuffer || ArrayBuffer.isView(body)) {
        out.bodyBase64 = bytesToB64(toBytes(body));
      } else {
        out.body = String(body);
      }
    }
    out.headers = headers._map;
    return out;
  };
  G.__makeResponse = function (payload, requestURL) {
    var used = false;
    var take = function () { if (used) return Promise.reject(new TypeError('Body has already been consumed.')); used = true; return null; };
    var res = {
      ok: payload.status >= 200 && payload.status < 300,
      status: payload.status,
      statusText: payload.statusText || '',
      url: payload.url || requestURL,
      redirected: !!payload.url && payload.url !== requestURL,
      type: 'basic',
      headers: new G.Headers(payload.headers || {}),
      text: function () { return take() || Promise.resolve(payload.body); },
      json: function () { return take() || new Promise(function (ok) { ok(JSON.parse(payload.body)); }); },
      arrayBuffer: function () { return take() || Promise.resolve(b64ToBytes(payload.bodyBase64 || '').buffer); },
      bytes: function () { return take() || Promise.resolve(b64ToBytes(payload.bodyBase64 || '')); },
      clone: function () { return G.__makeResponse(payload, requestURL); }
    };
    Object.defineProperty(res, 'bodyUsed', { get: function () { return used; } });
    return res;
  };

  // ---- timers / misc ----
  if (!G.setInterval) {
    var intervals = {}, nextInterval = 1;
    G.setInterval = function (fn, ms) {
      var id = nextInterval++;
      var tick = function () { if (!intervals[id]) return; intervals[id] = setTimeout(tick, ms); try { fn(); } catch (e) { console.error(String(e)); } };
      intervals[id] = setTimeout(tick, ms);
      return id;
    };
    G.clearInterval = function (id) { if (intervals[id]) { clearTimeout(intervals[id]); delete intervals[id]; } };
  }
  G.queueMicrotask = G.queueMicrotask || function (fn) { Promise.resolve().then(fn); };
  G.structuredClone = G.structuredClone || function (v) { return v === undefined ? v : JSON.parse(JSON.stringify(v)); };

  // ---- crypto ----
  var cryptoObj = G.crypto || {};
  cryptoObj.getRandomValues = cryptoObj.getRandomValues || function (arr) {
    var bytes = b64ToBytes(__nativeRandom(arr.byteLength));
    new Uint8Array(arr.buffer, arr.byteOffset, arr.byteLength).set(bytes);
    return arr;
  };
  cryptoObj.randomUUID = cryptoObj.randomUUID || function () {
    var b = cryptoObj.getRandomValues(new Uint8Array(16));
    b[6] = (b[6] & 15) | 64; b[8] = (b[8] & 63) | 128;
    var h = Array.prototype.map.call(b, function (x) { return (x + 256).toString(16).slice(1); }).join('');
    return h.slice(0, 8) + '-' + h.slice(8, 12) + '-' + h.slice(12, 16) + '-' + h.slice(16, 20) + '-' + h.slice(20);
  };
  var algName = function (a) { return String(typeof a === 'string' ? a : (a && a.name) || ''); };
  var hashName = function (a) { return algName(a && a.hash ? a.hash : a); };
  cryptoObj.subtle = cryptoObj.subtle || {
    digest: function (alg, data) {
      return new Promise(function (ok, fail) {
        var out = __nativeDigest(algName(alg), bytesToB64(toBytes(data)));
        if (!out) fail(new Error('Unsupported digest: ' + algName(alg))); else ok(b64ToBytes(out).buffer);
      });
    },
    importKey: function (format, keyData, alg) {
      if (format !== 'raw') return Promise.reject(new Error('Only raw keys are supported'));
      return Promise.resolve({ type: 'secret', algorithm: { name: algName(alg), hash: { name: hashName(alg) } },
                               _raw: bytesToB64(toBytes(keyData)) });
    },
    sign: function (alg, key, data) {
      return new Promise(function (ok, fail) {
        if (algName(alg).toUpperCase() !== 'HMAC') { fail(new Error('Only HMAC signing is supported')); return; }
        var out = __nativeHmac(key.algorithm.hash.name, key._raw, bytesToB64(toBytes(data)));
        if (!out) fail(new Error('Unsupported HMAC hash')); else ok(b64ToBytes(out).buffer);
      });
    }
  };
  G.crypto = cryptoObj;
})();
"""#
}

enum ModuleError: LocalizedError {
    case notInstalled(String)
    case loadFailed(String)
    case callFailed(String)
    case methodMissing(String)
    case noStream(String)

    var errorDescription: String? {
        switch self {
        case .notInstalled(let id): "Module \(id) isn't installed."
        case .loadFailed(let message): message
        case .callFailed(let message): "Module call failed: \(message)"
        case .methodMissing(let name): "Module doesn't implement \(name)."
        case .noStream(let message): message
        }
    }
}
