import Foundation

actor LastFMClient {
    static let endpoint = ScrobbleDestination.lastFM.endpoint(server: CreateService.server)

    let destination: ScrobbleDestination

    init(destination: ScrobbleDestination = .lastFM) {
        self.destination = destination
    }

    struct Session: Codable, Equatable, Sendable {
        let username: String
        let key: String
    }

    enum LastFMError: LocalizedError, Equatable {
        case notConfigured
        case notAuthenticated
        case invalidSession
        case retryable(code: Int, message: String)
        case rejected(code: Int, message: String)

        var errorDescription: String? {
            switch self {
            case .notConfigured: return "Fill in the Last.fm API key and secret."
            case .notAuthenticated, .invalidSession: return "Sign in again."
            case .retryable(_, let message), .rejected(_, let message): return message
            }
        }
    }

    /// Outcome of a scrobble (batch) request. `ignored` entries are per-track
    /// filters (bad metadata, timestamp range, daily cap) — logged, not retried.
    struct ScrobbleReceipt: Equatable, Sendable {
        let accepted: Int
        let ignored: Int
    }

    private enum Secret {
        static let sessionKey = "lastfm.session.key"
        static let sessionName = "lastfm.session.name"
    }

    nonisolated static func storedAPIKey() -> String? {
        trimmed(KeychainStore.migrateFromDefaults(key: LastFMSettings.Keys.apiKey,
                                                  account: LastFMSettings.Keys.apiKey))
    }

    nonisolated static func storedAPISecret() -> String? {
        trimmed(KeychainStore.read(account: LastFMSettings.Keys.apiSecret))
    }

    private nonisolated static func trimmed(_ value: String?) -> String? {
        guard let value = value?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else { return nil }
        return value
    }

    nonisolated static func storedSession() -> Session? {
        let key = KeychainStore.read(account: Secret.sessionKey)
            ?? KeychainStore.migrateFromDefaults(key: Secret.sessionKey,
                                                 account: Secret.sessionKey)
        guard !key.isEmpty else { return nil }
        let name = KeychainStore.migrateFromDefaults(key: Secret.sessionName, account: Secret.sessionName)
        guard !name.isEmpty else { return nil }
        return Session(username: name, key: key)
    }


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
        KeychainStore.save(session.username, account: Secret.sessionName)
        return session
    }

    func signOut() {
        KeychainStore.delete(account: Secret.sessionKey)
        KeychainStore.delete(account: Secret.sessionName)
    }


    func updateNowPlaying(_ item: ScrobbleItem) async throws {
        var params = playParams(item)
        if let duration = SongLength.usable(item.duration) {
            params["duration"] = String(SongLength.whole(duration))
        }
        let response = try await send(method: "track.updateNowPlaying", params: params)
        if let error = response.error { throw error }
    }

    /// `track.scrobble`, batched (spec: ≤ 50 per request, oldest first).
    func scrobble(_ items: [ScrobbleItem]) async throws -> ScrobbleReceipt {
        guard !items.isEmpty else { return ScrobbleReceipt(accepted: 0, ignored: 0) }
        let batch = Array(items.prefix(ScrobbleSigning.batchSize))
        let response = try await send(method: "track.scrobble", params: ScrobbleSigning.batch(batch))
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


    private struct Credentials {
        let apiKey: String
        let secret: String
        let sessionKey: String?
    }

    private func credentials(usesSessionKey: Bool, renewing: Bool) async throws -> Credentials {
        switch destination {
        case .lastFM:
            guard let apiKey = Self.storedAPIKey(),
                  let secret = Self.storedAPISecret() else { throw LastFMError.notConfigured }
            guard usesSessionKey else { return Credentials(apiKey: apiKey, secret: secret, sessionKey: nil) }
            guard let session = Self.storedSession() else { throw LastFMError.notAuthenticated }
            return Credentials(apiKey: apiKey, secret: secret, sessionKey: session.key)
        case .backroom:
            if !renewing, let stored = BackroomScrobbleAccount.stored() {
                return Credentials(apiKey: stored.apiKey, secret: stored.secret, sessionKey: stored.key)
            }
            guard await BackroomScrobbleAccount.isOn else { throw LastFMError.notAuthenticated }
            do {
                let fresh = try await BackroomScrobbleAccount.renew()
                return Credentials(apiKey: fresh.apiKey, secret: fresh.secret, sessionKey: fresh.key)
            } catch {
                throw LastFMError.retryable(code: 0, message: "Couldn't reach Backroom's scrobble service")
            }
        }
    }

    private func send(method: String, params: [String: String]) async throws -> FMResponse {
        var renewed = false
        while true {
            let response = try await perform(method: method, params: params, usesSessionKey: true, renewing: renewed)
            guard response.error == .invalidSession,
                  ScrobbleRetry.next(after: .invalidSession, at: destination, renewed: renewed) == .renewSession
            else { return response }
            renewed = true
        }
    }

    private func perform(method: String,
                         params: [String: String],
                         usesSessionKey: Bool,
                         renewing: Bool = false) async throws -> FMResponse {
        let keys = try await credentials(usesSessionKey: usesSessionKey, renewing: renewing)
        var all: [String: String] = ["method": method, "api_key": keys.apiKey]
        if let sessionKey = keys.sessionKey { all["sk"] = sessionKey }
        for (k, v) in params { all[k] = v }
        all["api_sig"] = Self.signature(for: all, secret: keys.secret)

        var request = URLRequest(url: destination.endpoint(server: CreateService.server))
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Self.urlEncodedBody(for: all)

        let (data, _) = try await URLSession.shared.data(for: request)
        return FMResponse(data: data)
    }

    nonisolated static func signature(for params: [String: String], secret: String) -> String {
        ScrobbleSigning.signature(params, secret: secret)
    }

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


struct FMResponse {
    let status: String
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
        guard sawEnvelope, let code = errorCode else {
            return .retryable(code: 0,
                              message: "Unreadable Last.fm response (network or service issue)")
        }
        let message = errorMessage ?? "Unknown Last.fm error"
        switch code {
        case 9: return .invalidSession
        case 11, 16, 29: return .retryable(code: code, message: message)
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
