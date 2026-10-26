import CryptoKit
import Foundation

/// Minimal Last.fm (Audioscrobbler 2.0) write client.
///
/// Behavior follows the Scrobbling 2.0 + mobile auth specs exactly:
/// - every method is an authenticated POST of form-urlencoded params;
/// - the `api_sig` is md5(api_secret + sorted "keyvalue" concatenation);
/// - the body must be inspected even on HTTP 200 (`lfm status`);
/// - updateNowPlaying failures are never retried;
/// - scrobble error 9 = reauthenticate, 11/16 = retryable, everything else =
///   don't retry; corrections are never applied automatically.
actor LastFMClient {
    static let endpoint = URL(string: "https://ws.audioscrobbler.com/2.0/")!

    struct Session: Codable, Equatable, Sendable {
        let username: String
        let key: String
    }

    enum LastFMError: Error, Equatable {
        case notConfigured
        case notAuthenticated
        case invalidSession
        case retryable(code: Int, message: String)
        case rejected(code: Int, message: String)
    }

    /// Outcome of a scrobble (batch) request. `ignored` entries are per-track
    /// filters (bad metadata, timestamp range, daily cap) — logged, not retried.
    struct ScrobbleReceipt: Equatable, Sendable {
        let accepted: Int
        let ignored: Int
    }

    /// Keychain accounts for the two secrets; the username stays in
    /// UserDefaults (not a credential) so UI code reads it cheaply.
    private enum Secret {
        static let sessionKey = "lastfm.session.key"
        static let sessionName = "lastfm.session.name"
    }

    /// Credentials are user-set in Settings: the public API key lives in
    /// UserDefaults (LastFMSettings owns the UI), the secret in Keychain.
    nonisolated static func storedAPIKey() -> String? {
        let value = UserDefaults.standard.string(forKey: LastFMSettings.Keys.apiKey)
        return (value?.isEmpty ?? true) ? nil : value
    }

    nonisolated static func storedAPISecret() -> String? {
        KeychainStore.read(account: LastFMSettings.Keys.apiSecret)
    }

    /// Persisted session — written by `authenticate`, cleared by `signOut`.
    /// The key is a long-lived credential: Keychain. The username stays in
    /// UserDefaults so non-async UI code can read the status cheaply.
    nonisolated static func storedSession() -> Session? {
        let key = KeychainStore.read(account: Secret.sessionKey)
            ?? KeychainStore.migrateFromDefaults(key: Secret.sessionKey,
                                                 account: Secret.sessionKey)
        guard !key.isEmpty,
              let name = UserDefaults.standard.string(forKey: Secret.sessionName) else { return nil }
        return Session(username: name, key: key)
    }

    // MARK: - Auth (mobile session)

    /// `auth.getMobileSession` — the flow mobile apps use when the user types
    /// their Last.fm password.
    func authenticate(username: String, password: String) async throws -> Session {
        let response = try await perform(
            method: "auth.getMobileSession",
            params: ["username": username, "password": password],
            usesSessionKey: false
        )
        guard let key = response.sessionKey, let name = response.sessionName else {
            throw response.error ?? .rejected(code: 0, message: "Empty auth response")
        }
        let session = Session(username: name, key: key)
        KeychainStore.save(session.key, account: Secret.sessionKey)
        UserDefaults.standard.set(session.username, forKey: Secret.sessionName)
        return session
    }

    func signOut() {
        KeychainStore.delete(account: Secret.sessionKey)
        UserDefaults.standard.removeObject(forKey: Secret.sessionName)
    }

    // MARK: - Scrobbling

    /// `track.updateNowPlaying` — call when a track starts. NOT retried on
    /// failure (per spec).
    func updateNowPlaying(_ item: ScrobbleItem) async throws {
        var params = playParams(item)
        if let duration = item.duration {
            params["duration"] = String(Int(duration.rounded()))
        }
        let response = try await perform(
            method: "track.updateNowPlaying", params: params, usesSessionKey: true
        )
        if let error = response.error { throw error }
    }

    /// `track.scrobble`, batched (spec: ≤ 50 per request, oldest first).
    func scrobble(_ items: [ScrobbleItem]) async throws -> ScrobbleReceipt {
        guard !items.isEmpty else { return ScrobbleReceipt(accepted: 0, ignored: 0) }
        let batch = Array(items.prefix(50))
        var params: [String: String] = [:]
        for (i, item) in batch.enumerated() {
            params["artist[\(i)]"] = item.artist
            params["track[\(i)]"] = item.track
            params["timestamp[\(i)]"] = String(Int(item.timestamp.timeIntervalSince1970))
            if let album = item.album { params["album[\(i)]"] = album }
            if let albumArtist = item.albumArtist { params["albumArtist[\(i)]"] = albumArtist }
        }
        let response = try await perform(
            method: "track.scrobble", params: params, usesSessionKey: true
        )
        if let error = response.error { throw error }
        return ScrobbleReceipt(
            accepted: response.accepted ?? batch.count,
            ignored: response.ignored ?? 0
        )
    }

    private func playParams(_ item: ScrobbleItem) -> [String: String] {
        var params: [String: String] = [
            "artist": item.artist,
            "track": item.track,
        ]
        if let album = item.album { params["album"] = album }
        if let albumArtist = item.albumArtist { params["albumArtist"] = albumArtist }
        return params
    }

    // MARK: - Transport

    private func perform(method: String,
                         params: [String: String],
                         usesSessionKey: Bool) async throws -> FMResponse {
        guard let apiKey = Self.storedAPIKey(),
              let apiSecret = Self.storedAPISecret() else { throw LastFMError.notConfigured }
        var all: [String: String] = ["method": method, "api_key": apiKey]
        if usesSessionKey {
            guard let session = Self.storedSession() else { throw LastFMError.notAuthenticated }
            all["sk"] = session.key
        }
        for (k, v) in params { all[k] = v }
        all["api_sig"] = signature(for: all, secret: apiSecret)

        var request = URLRequest(url: Self.endpoint)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = body(for: all)

        let (data, response) = try await URLSession.shared.data(for: request)
        // HTTP status alone is not the answer: Last.fm reports API errors as
        // HTTP 200 + an `lfm status="failed"` XML envelope, while CDN/edge
        // failures come back as non-200 HTML. FMResponse distinguishes the
        // two by whether a real envelope parsed — transport garbage must not
        // be classified as a permanent API rejection (see FMResponse.error).
        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            // Fall through: the body decides. A 200-with-XML body from an edge
            // proxy still parses; HTML does not and is treated as retryable.
        }
        return FMResponse(data: data)
    }

    /// api_sig = md5(secret + concatenation of sorted "keyvalue" pairs).
    private func signature(for params: [String: String], secret: String) -> String {
        let sorted = params.keys.sorted()
        let concat = sorted.reduce(into: "") { $0 += $1 + params[$1]! }
        let digest = Insecure.MD5.hash(data: Data((secret + concat).utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func body(for params: [String: String]) -> Data? {
        Self.urlEncodedBody(for: params)
    }

    /// application/x-www-form-urlencoded body. `& = +` are DELIMITERS and must
    /// be percent-encoded; `.urlQueryAllowed` keeps them legal (that set is for
    /// URL query components, not form bodies — "Earth, Wind & Fire" would
    /// truncate its parameter and "+" would decode as a space). Keys are ours
    /// ("artist[0]" etc.) and stay raw. Internal so tests can lock the
    /// encoding against every reserved character.
    static func urlEncodedBody(for params: [String: String]) -> Data? {
        let allowed = CharacterSet(charactersIn:
            "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        return params
            .map { key, value in
                let encoded = value.addingPercentEncoding(
                    withAllowedCharacters: allowed) ?? value
                return "\(key)=\(encoded)"
            }
            .joined(separator: "&")
            .data(using: .utf8)
    }
}

// MARK: - Minimal XML response

/// Subset of the Last.fm XML envelope we actually read:
/// `<lfm status>`, `<error code>`, `<session><name>/<key>`, and the
/// `<scrobbles accepted ignored>` counters. Internal so the classification
/// rules (transport garbage vs genuine API errors) are unit-testable.
struct FMResponse {
    let status: String
    /// True when the body actually contained an `<lfm>` envelope (parser saw
    /// the root element). A body without one is transport garbage — a CDN
    /// 502 HTML page, a captive portal, a proxy error — NOT a Last.fm verdict.
    let sawEnvelope: Bool
    let errorCode: Int?
    let errorMessage: String?
    let sessionName: String?
    let sessionKey: String?
    let accepted: Int?
    let ignored: Int?

    init(data: Data) {
        let parser = FMXMLParser(data: data)
        self.status = parser.status ?? "failed"
        self.sawEnvelope = parser.status != nil
        self.errorCode = parser.errorCode
        self.errorMessage = parser.errorMessage
        self.sessionName = parser.sessionName
        self.sessionKey = parser.sessionKey
        self.accepted = parser.accepted
        self.ignored = parser.ignored
    }

    var error: LastFMClient.LastFMError? {
        guard status == "failed" else { return nil }
        // Only a real envelope carries a genuine API verdict. Anything that
        // failed to parse or never produced an <error code="N"> is a
        // transport problem → retryable, never a permanent rejection. This is
        // what keeps an outage from wiping the offline scrobble cache.
        guard sawEnvelope, let code = errorCode else {
            return .retryable(code: 0,
                              message: "Unreadable Last.fm response (network or service issue)")
        }
        let message = errorMessage ?? "Unknown Last.fm error"
        switch code {
        case 9: return .invalidSession
        case 11, 16: return .retryable(code: code, message: message)
        default: return .rejected(code: code, message: message)
        }
    }
}

private final class FMXMLParser: NSObject, XMLParserDelegate {
    private var parser: XMLParser
    var status: String?
    var errorCode: Int?
    var errorMessage: String?
    var sessionName: String?
    var sessionKey: String?
    var accepted: Int?
    var ignored: Int?

    private var currentElement = ""
    private var textBuffer = ""

    init(data: Data) {
        parser = XMLParser(data: data)
        super.init()
        parser.delegate = self
        parser.parse()
    }

    func parser(_ parser: XMLParser,
                didStartElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?,
                attributes attributeDict: [String: String] = [:]) {
        currentElement = elementName
        textBuffer = ""
        switch elementName {
        case "lfm":
            status = attributeDict["status"]
        case "error":
            errorCode = attributeDict["code"].flatMap(Int.init)
        case "scrobbles":
            accepted = attributeDict["accepted"].flatMap(Int.init)
            ignored = attributeDict["ignored"].flatMap(Int.init)
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        textBuffer += string
    }

    func parser(_ parser: XMLParser,
                didEndElement elementName: String,
                namespaceURI: String?,
                qualifiedName qName: String?) {
        guard elementName == currentElement else { return }
        switch elementName {
        case "name": sessionName = textBuffer.trimmingCharacters(in: .whitespacesAndNewlines)
        case "key": sessionKey = textBuffer.trimmingCharacters(in: .whitespacesAndNewlines)
        case "error": errorMessage = textBuffer.trimmingCharacters(in: .whitespacesAndNewlines)
        default: break
        }
        currentElement = ""
    }
}
