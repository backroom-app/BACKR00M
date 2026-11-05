import Foundation
import JavaScriptCore
import CryptoKit
import Security
import os

/// JavaScript host for 8SPINE modules.
///
/// A module is a plain JS script (`.8spine` or `.js`) whose body ends with
/// `return { id, name, ..., searchTracks, getTrackStreamUrl, ... }`. Loading
/// mirrors the community loaders (Jawsh777/8spine-modules tests): an
/// `export const NAME = \`...\`` wrapper (the "built" distribution format) is
/// unwrapped + unescaped, then the body runs inside a plain function whose
/// result is the module object.
///
/// Modules expect a browser-ish host, so the context injects the three globals
/// they rely on — `fetch`, `AsyncStorage`, `console` — bridged to Swift
/// (URLSession / UserDefaults / os_log). Swift <-> JS async calls cross through
/// JS promises; see `awaitJS`.
///
/// Threading: JavaScriptCore contexts are not thread-safe, so the whole engine
/// lives on the main actor for now (module work is small; the heavy network
/// happens natively off the JS thread). Safe to revisit if a module ever does
/// CPU-bound JS.
@MainActor
final class ModuleEngine {
    static let shared = ModuleEngine()

    // MARK: - Instances

    /// Live module objects (id -> JS object), kept alive for the process.
    private var moduleObjects: [String: JSValue] = [:]
    private var context: JSContext?

    /// AsyncStorage bridge storage. Modules cache values here across launches
    /// (the Apple Music animated module caches its web token). Prefix keeps it
    /// out of the way of app settings.
    private static let storagePrefix = "moduleStorage."
    private let defaults = UserDefaults.standard

    private init() {}

    // MARK: - Context setup

    private func makeContext() -> JSContext {
        let context = JSContext()!
        context.name = "8SPINE Module Engine"
        context.exceptionHandler = { _, exception in
            let message = exception?.toString() ?? "unknown JS error"
            os_log(.error, "[Modules] JS exception: %{public}@", message)
        }
        installHostBridges(in: context)
        return context
    }

    /// Injects `fetch`, `AsyncStorage`, `console`, `setTimeout` as thin shims
    /// Timers handed to module scripts. setTimeout returns an id and
    /// clearTimeout cancels it — without this, every module delay/backoff
    /// fired on the next main-loop turn and could never be cancelled.
    private var timerWork: [Int: DispatchWorkItem] = [:]
    private var nextTimerID = 1
    /// over native functions (`__native*`). Response objects are built in JS
    /// so modules get a real `.ok/.status/.json()/.text()` surface.
    ///
    /// JSValues are confined to the main thread (the engine's JS thread), so
    /// callbacks handed to native are wrapped in `JSCallback` (unchecked
    /// Sendable) and always invoked from `DispatchQueue.main`.
    private func installHostBridges(in context: JSContext) {
        let log: @convention(block) (String) -> Void = { message in
            os_log("[Modules] %{public}@", message)
        }
        context.setObject(log, forKeyedSubscript: "__nativeLog" as NSString)

        // fetch(url, opts) -> Promise<Response>
        let nativeFetch: @convention(block) (String, String, JSValue) -> Void = { [weak self] urlString, optsJSON, callback in
            guard let self else { return }
            let callbackBox = JSCallback(callback)
            // Sandbox: modules may only reach http(s). A module script is
            // third-party code (installed from arbitrary URLs) — file://
            // would let it read the app's sandbox (Library Database.json,
            // the scrobble queue) and exfiltrate it. Reject like a browser:
            // the JS fetch promise rejects (err is non-null).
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
                    // A fresh JS execution after the resolve lets JSCore drain
                    // the promise microtask queue (resolving the module await).
                    self.context?.evaluateScript("void 0")
                }
            }
        }
        context.setObject(nativeFetch, forKeyedSubscript: "__nativeFetch" as NSString)

        let nativeGet: @convention(block) (String, JSValue) -> Void = { [weak self] key, callback in
            guard let self else { return }
            let value = self.defaults.string(forKey: Self.storagePrefix + key) ?? ""
            let callbackBox = JSCallback(callback)
            DispatchQueue.main.async {
                callbackBox.value.call(withArguments: [NSNull(), value as NSString])
            }
        }
        context.setObject(nativeGet, forKeyedSubscript: "__nativeGet" as NSString)

        let nativeSet: @convention(block) (String, String, JSValue) -> Void = { [weak self] key, value, callback in
            guard let self else { return }
            self.defaults.set(value, forKey: Self.storagePrefix + key)
            let callbackBox = JSCallback(callback)
            DispatchQueue.main.async {
                callbackBox.value.call(withArguments: [NSNull()])
            }
        }
        context.setObject(nativeSet, forKeyedSubscript: "__nativeSet" as NSString)

        let nativeRemove: @convention(block) (String, JSValue) -> Void = { [weak self] key, callback in
            guard let self else { return }
            self.defaults.removeObject(forKey: Self.storagePrefix + key)
            let callbackBox = JSCallback(callback)
            DispatchQueue.main.async {
                callbackBox.value.call(withArguments: [NSNull()])
            }
        }
        context.setObject(nativeRemove, forKeyedSubscript: "__nativeRemove" as NSString)

        let nativeTimer: @convention(block) (Double, JSValue) -> Int = { [weak self] ms, callback in
            // A fired timer re-enters JS, which also pumps the promise
            // microtask queue (see awaitJS).
            guard let self else { return 0 }
            let id = self.nextTimerID
            self.nextTimerID += 1
            let callbackBox = JSCallback(callback)
            let work = DispatchWorkItem { [weak self] in
                callbackBox.value.call(withArguments: [])
                self?.timerWork.removeValue(forKey: id)
                self?.context?.evaluateScript("void 0")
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

          globalThis.fetch = function (url, opts) {
            return new Promise(function (resolve, reject) {
              __nativeFetch(String(url), JSON.stringify(opts || {}), function (err, payloadJSON) {
                if (err && err !== null) { reject(new Error(String(err))); return; }
                try {
                  var payload = JSON.parse(payloadJSON);
                  var response = {
                    ok: payload.status >= 200 && payload.status < 300,
                    status: payload.status,
                    url: payload.url || String(url),
                    text: function () { return Promise.resolve(payload.body); },
                    json: function () { return Promise.resolve(JSON.parse(payload.body)); }
                  };
                  resolve(response);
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
        context.evaluateScript(shim)
    }

    // MARK: - Native fetch

    /// Non-isolated so the JS bridge can kick it off without an actor hop.
    /// Never touches JSValues; hands the payload back on a background queue
    /// (the caller hops to main before invoking the JS callback).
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
        if let body = options["body"] as? String, !body.isEmpty {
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
        request.timeoutInterval = 30

        URLSession.shared.dataTask(with: request) { data, response, _ in
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            let data = data ?? Data()
            // Decode text leniently; JSON bodies dominate in this ecosystem.
            let text = String(data: data, encoding: .utf8)
                ?? String(data: data, encoding: .isoLatin1)
                ?? ""
            completion(FetchResponsePayload(status: status, body: text, url: urlString))
        }.resume()
    }

    /// A JS function value handed to native. JSValue is confined to the main
    /// thread (the engine's JS thread); this unchecked box exists only so the
    /// value can be carried through Sendable async hops — always invoked from
    /// `DispatchQueue.main`.
    private final class JSCallback: @unchecked Sendable {
        let value: JSValue
        init(_ value: JSValue) { self.value = value }
    }

    /// Generic main-thread-confined JSValue carrier (for continuation resumes).
    private final class JSValueBox: @unchecked Sendable {
        let value: JSValue
        init(_ value: JSValue) { self.value = value }
    }

    private struct FetchResponsePayload {
        let status: Int
        let body: String
        let url: String

        func jsonString() -> String {
            let dict: [String: Any] = ["status": status, "body": body, "url": url]
            let data = (try? JSONSerialization.data(withJSONObject: dict)) ?? Data("{}".utf8)
            return String(data: data, encoding: .utf8) ?? "{}"
        }
    }

    // MARK: - Install / remove

    /// Evaluate a module script and register its exported object. Mirrors the
    /// community loaders: unwrap `export const X = \`...\``, then run the body
    /// inside a function and take its `return` value.
    func install(script rawScript: String, sourceURL: URL) throws -> ModuleInfo {
        let code = Self.unwrapModuleScript(rawScript)
        if context == nil { context = makeContext() }
        guard let context else {
            throw ModuleError.loadFailed("No JavaScript context available.")
        }
        // Every module evaluates inside its own scope with a private
        // AsyncStorage whose keys are namespaced by the module's OWN id
        // (`__ns = <id>.`), so one module can never read another's cached
        // credentials — module scripts are third-party code installed from
        // arbitrary URLs, and the storage bridge is the shared secret risk.
        // The wrapper runs the script, learns its id from the returned
        // object, then binds AsyncStorage before returning. Module methods
        // close over this local binding (function-scope shadowing beats the
        // global), so every later call resolves to the right namespace.
        let wrapper = """
        (function () {
          var module = (function () {
        \(code)
          })();
          var __ns = (module && module.id != null) ? String(module.id) + '.' : '';
          var AsyncStorage = {
            getItem: function (key) {
              return new Promise(function (resolve, reject) {
                __nativeGet(__ns + String(key), function (err, value) {
                  if (err && err !== null) { reject(new Error(String(err))); return; }
                  resolve(value === '' || value == null ? null : value);
                });
              });
            },
            setItem: function (key, value) {
              return new Promise(function (resolve, reject) {
                __nativeSet(__ns + String(key), String(value), function (err) {
                  if (err && err !== null) { reject(new Error(String(err))); } else { resolve(); }
                });
              });
            },
            removeItem: function (key) {
              return new Promise(function (resolve, reject) {
                __nativeRemove(__ns + String(key), function (err) {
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

        // Strict envelope validation at install, not mid-use: reject anything
        // that can never do what its declared type promises. Everything else
        // is tolerated (extras ignored) rather than guessed at.
        if type == "MODULE", !capabilities.contains("search") {
            throw ModuleError.loadFailed("\(name): a source module must export `searchTracks`.")
        }
        if type == "ARTWORK", !capabilities.contains("animatedArtwork") {
            throw ModuleError.loadFailed("\(name): an artwork module must export `getAnimatedArtwork` or `getAnimatedArtistArtwork`.")
        }

        moduleObjects[moduleID] = result
        return ModuleInfo(
            moduleID: moduleID,
            name: name,
            version: result.objectForKeyedSubscript("version")?.toString() ?? "0",
            author: result.objectForKeyedSubscript("author")?.toString(),
            description: result.objectForKeyedSubscript("description")?.toString(),
            labels: Self.stringArray(result.objectForKeyedSubscript("labels")),
            type: type,
            capabilities: capabilities,
            sourceURL: sourceURL,
            settings: Self.settings(from: result.objectForKeyedSubscript("settings"))
        )
    }

    /// Derive a module's capabilities from the methods it actually exports.
    /// Modules don't ship a capability manifest, so their exported methods are
    /// the declaration of record — derived once at install and trusted from
    /// then on instead of sniffing shapes on every call.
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
        return capabilities
    }

    func remove(moduleID: String) {
        moduleObjects[moduleID] = nil
        if moduleObjects.isEmpty {
            context = nil // tear down; recreated on next install
        }
    }

    func isInstalled(_ moduleID: String) -> Bool {
        moduleObjects[moduleID] != nil
    }

    // MARK: - Script decoding

    /// Built modules ship as `export const NAME = \`...\`;` wrapping the real
    /// body (template-escaped). Raw/source modules are bare code ending in
    /// `return { ... };`. Unwrap + unescape either form.
    static func unwrapModuleScript(_ script: String) -> String {
        // export const NAME = `<code>`;?  (greedy to the final backtick)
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
        // Raw source form: strip the optional `// @8spine-export NAME` line.
        return script.replacingOccurrences(
            of: #"(?m)^//\s*@8spine-export\s+\w+\s*$"#,
            with: "",
            options: .regularExpression
        )
    }

    // MARK: - Calling modules (promise bridging)

    /// Call a module method that returns a JS Promise, waiting for resolution.
    ///
    /// The resolved/rejected JSValue is handed back through a continuation
    /// resumed on the main actor (blocks fire during a JS evaluation that the
    /// engine only ever runs on main), so `MainActor.assumeIsolated` is the
    /// correct way to cross back without a Sendable round-trip.
    private func awaitJS(_ method: JSValue, args: [Any]) async throws -> JSValue {
        guard let promise = method.call(withArguments: args) else {
            throw ModuleError.callFailed("method returned nothing")
        }
        guard !promise.isUndefined else {
            throw ModuleError.callFailed("method returned undefined")
        }
        // A plain (non-promise) return still works: treat it as resolved.
        if !promise.isObject || promise.objectForKeyedSubscript("then").isUndefined {
            return promise
        }
        let promiseContext = promise.context
        return try await withCheckedThrowingContinuation { continuation in
            let resolveBlock: @convention(block) (JSValue) -> Void = { value in
                let box = JSValueBox(value)
                MainActor.assumeIsolated {
                    continuation.resume(returning: box.value)
                }
            }
            let rejectBlock: @convention(block) (JSValue) -> Void = { error in
                let message = error.toString() ?? "unknown error"
                MainActor.assumeIsolated {
                    continuation.resume(throwing: ModuleError.callFailed(message))
                }
            }
            promise.invokeMethod(
                "then",
                withArguments: [
                    JSValue(object: resolveBlock, in: promiseContext) as Any,
                    JSValue(object: rejectBlock, in: promiseContext) as Any,
                ]
            )
        }
    }

    /// Calls `searchTracks(query, limit)` on a source module.
    func searchTracks(moduleID: String, query: String, limit: Int = 25) async throws -> ModuleSearchResult {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript("searchTracks"), !method.isUndefined else {
            throw ModuleError.methodMissing("searchTracks")
        }
        let result = try await awaitJS(method, args: [query, limit])
        let tracksValue = result.objectForKeyedSubscript("tracks")
        let total = Int(result.objectForKeyedSubscript("total")?.toInt32() ?? Int32(0))
        var tracks: [ModuleTrack] = []
        if let items = tracksValue?.toArray() as? [[String: Any]] {
            tracks = items.compactMap { Self.decodeTrack($0) }
        }
        return ModuleSearchResult(tracks: tracks, total: total)
    }

    /// Calls `getTrackStreamUrl(trackID, quality)` on a source module. The
    /// quality string is the module's own selector default when it declares a
    /// `quality` setting (Qobuz: "27"), else the contract's "HIGH".
    func streamURL(moduleID: String, trackID: String, quality: String?) async throws -> ModuleStreamResult {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript("getTrackStreamUrl"), !method.isUndefined else {
            throw ModuleError.methodMissing("getTrackStreamUrl")
        }
        let requested = quality ?? Self.preferredQuality(for: object) ?? "HIGH"
        let result = try await awaitJS(method, args: [trackID, requested])
        guard let urlString = result.objectForKeyedSubscript("streamUrl")?.toString(),
              let url = URL(string: urlString), url.scheme != nil else {
            throw ModuleError.noStream("Module returned no usable stream URL.")
        }
        let echoed = result.objectForKeyedSubscript("track")
        var track: ModuleTrack?
        var declaredQuality: String?
        var bitrate: Int?
        if let dict = echoed?.toDictionary() as? [String: Any] {
            track = Self.decodeTrack(dict)
            declaredQuality = dict["audioQuality"] as? String
            if let bps = (dict["bitrate"] as? NSNumber)?.intValue, bps > 0 {
                bitrate = bps
            }
        }
        return ModuleStreamResult(streamURL: url, track: track,
                                  declaredQuality: declaredQuality, bitrate: bitrate)
    }

    /// Calls `getTrackDownloadUrl(trackID, quality)` and returns the URL it
    /// names, or `nil` when the module does not offer one.
    ///
    /// This is the fallback path, not the preferred one. A module's *stream*
    /// URL is not always one the CDN will serve in full — YouTube's audio-only
    /// DASH URLs now answer 403 to every byte past their first MiB (see
    /// `StreamAssetLoader`) — while the progressive muxed file behind this call
    /// serves its whole length. That file carries video the app never shows,
    /// which is exactly why it is only used when the stream URL is capped.
    func downloadURL(moduleID: String, trackID: String, quality: String?) async throws -> URL? {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript("getTrackDownloadUrl"),
              !method.isUndefined else { return nil }
        let requested = quality ?? Self.preferredQuality(for: object) ?? "HIGH"
        let result = try await awaitJS(method, args: [trackID, requested])
        for key in ["downloadUrl", "streamUrl"] {
            if let string = result.objectForKeyedSubscript(key)?.toString(),
               let url = URL(string: string), url.scheme != nil {
                return url
            }
        }
        return nil
    }

    /// Generic passthrough for non-source modules (ARTWORK etc.): calls a
    /// method with JSON-safe args and returns the resolved object as a
    /// dictionary (JSON round-trip keeps it Sendable).
    func callObject(moduleID: String, method name: String, args: [Any]) async throws -> [String: Any] {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript(name), !method.isUndefined else {
            throw ModuleError.methodMissing(name)
        }
        let result = try await awaitJS(method, args: args)
        guard let dict = result.toDictionary() as? [String: Any] else {
            return [:]
        }
        return dict
    }

    /// The raw result of a module method, for methods that don't return an
    /// object. `callObject` funnels everything through JavaScriptCore's
    /// `toDictionary`, which is nil for a bare string — so the artwork module's
    /// "here is the video URL" reply was silently collapsing to `[:]`.
    func callAny(moduleID: String, method name: String, args: [Any]) async throws -> Any? {
        let object = try moduleObject(moduleID)
        guard let method = object.objectForKeyedSubscript(name), !method.isUndefined else {
            throw ModuleError.methodMissing(name)
        }
        return Self.plainValue(try await awaitJS(method, args: args))
    }

    /// JSValue → the closest Foundation value, preserving the shape.
    private static func plainValue(_ value: JSValue) -> Any? {
        if value.isUndefined || value.isNull { return nil }
        if value.isString { return value.toString() }
        if value.isBoolean { return value.toBool() }
        if value.isNumber { return value.toNumber() }
        if value.isArray { return value.toArray() }
        return value.toDictionary()
    }

    func moduleObject(_ moduleID: String) throws -> JSValue {
        guard let object = moduleObjects[moduleID] else {
            throw ModuleError.notInstalled(moduleID)
        }
        return object
    }

    /// The value to pass for a module's `quality` argument: its declared
    /// selector default when present (per-setting host semantics), else the
    /// documented "HIGH".
    private static func preferredQuality(for module: JSValue) -> String? {
        guard let settings = module.objectForKeyedSubscript("settings") else { return nil }
        guard let quality = settings.objectForKeyedSubscript("quality") else { return nil }
        if let defaultString = quality.objectForKeyedSubscript("defaultValue")?.toString() {
            return defaultString
        }
        // Some modules flatten options -> [{label,value}] and rely on the host
        // picking the highest; default to the last (usually best) option.
        if let options = quality.objectForKeyedSubscript("options")?.toArray() as? [[String: Any]],
           let last = options.last?["value"] as? String {
            return last
        }
        return nil
    }

    // MARK: - Decoding module payloads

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
            // yt3: ...=w60-h60-l90-rj or =w120-h120-l90-rj -> =w544-h544-l90-rj
            s = s.replacingOccurrences(of: #"=w\d+-h\d+"#, with: "=w544-h544", options: .regularExpression)
            s = s.replacingOccurrences(of: #"=s\d+"#, with: "=s544", options: .regularExpression)
            // bare w60 / w120 query fragment fallback
            s = s.replacingOccurrences(of: "w60-h60", with: "w544-h544")
            s = s.replacingOccurrences(of: "w120-h120", with: "w544-h544")
        }
        if s.contains("ytimg.com") || s.contains("i.ytimg") {
            s = s.replacingOccurrences(of: "hqdefault", with: "maxresdefault")
            s = s.replacingOccurrences(of: "mqdefault", with: "maxresdefault")
            // keep sddefault as-is if maxres 404s — but try maxres first
            if s.contains("maxresdefault") == false, s.contains("sddefault") {
                s = s.replacingOccurrences(of: "sddefault", with: "maxresdefault")
            }
        }
        return URL(string: s)
    }

    private static func stringArray(_ value: JSValue?) -> [String] {
        guard let value else { return [] }
        return (value.toArray() ?? []).compactMap { $0 as? String }
    }

    private static func settings(from value: JSValue?) -> [ModuleSetting] {
        guard let value, let dict = value.toDictionary() as? [String: Any] else { return [] }
        return dict.compactMap { key, raw -> ModuleSetting? in
            guard let setting = raw as? [String: Any] else { return nil }
            let options = (setting["options"] as? [[String: Any]])?.compactMap { option -> ModuleSetting.Option? in
                guard let label = option["label"] as? String,
                      let optionValue = option["value"] as? String else { return nil }
                return ModuleSetting.Option(label: label, value: optionValue)
            } ?? []
            return ModuleSetting(key: key,
                                 label: setting["label"] as? String ?? key,
                                 type: setting["type"] as? String ?? "selector",
                                 description: setting["description"] as? String,
                                 options: options,
                                 defaultValue: setting["defaultValue"] as? String)
        }
    }
}

// MARK: - Errors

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
