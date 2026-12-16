import Foundation

enum ScrobbleDestination: String, CaseIterable, Sendable {
    case backroom
    case lastFM

    var name: String {
        switch self {
        case .backroom: "Backroom"
        case .lastFM: "Last.fm"
        }
    }

    var queueFile: String {
        switch self {
        case .backroom: "Backroom Scrobble Queue.json"
        case .lastFM: "Scrobble Queue.json"
        }
    }

    func endpoint(server: URL) -> URL {
        switch self {
        case .backroom: server.appendingPathComponent("functions/v1/scrobble/2.0/")
        case .lastFM: URL(string: "https://ws.audioscrobbler.com/2.0/")!
        }
    }
}

enum ScrobbleTargets {
    static func destinations(lastFMReady: Bool, backroomSignedIn: Bool, backroomOn: Bool) -> [ScrobbleDestination] {
        ScrobbleDestination.allCases.filter { destination in
            switch destination {
            case .backroom: backroomSignedIn && backroomOn
            case .lastFM: lastFMReady
            }
        }
    }
}

enum ScrobbleSigning {
    static let batchSize = 50

    static func signature(_ params: [String: String], secret: String) -> String {
        let signed = params.keys.filter { !["format", "callback", "api_sig"].contains($0) }.sorted()
        return Hashing.md5Hex(signed.reduce(into: "") { $0 += $1 + (params[$1] ?? "") } + secret)
    }

    static func batch(_ items: [ScrobbleItem]) -> [String: String] {
        var params: [String: String] = [:]
        for (i, item) in items.prefix(batchSize).enumerated() {
            params["artist[\(i)]"] = item.artist
            params["track[\(i)]"] = item.track
            params["timestamp[\(i)]"] = String(Int(item.timestamp.timeIntervalSince1970))
            if let album = item.album { params["album[\(i)]"] = album }
            if let albumArtist = item.albumArtist { params["albumArtist[\(i)]"] = albumArtist }
        }
        return params
    }
}

struct BackroomScrobbleSession: Codable, Equatable, Sendable {
    let apiKey: String
    let secret: String
    let name: String
    let key: String

    enum CodingKeys: String, CodingKey {
        case apiKey = "api_key"
        case secret = "shared_secret"
        case name
        case key
    }

    static func read(_ data: Data) -> BackroomScrobbleSession? {
        guard let session = try? JSONDecoder().decode(Self.self, from: data) else { return nil }
        let hex = { (text: String) in text.count == 32 && text.allSatisfy(\.isHexDigit) }
        guard hex(session.apiKey), hex(session.secret), hex(session.key), !session.name.isEmpty else { return nil }
        return session
    }
}

enum ScrobbleFailure: Sendable {
    case invalidSession
    case temporary
    case offline
    case rejected
}

enum ScrobbleRetry: Equatable, Sendable {
    case renewSession
    case keepForLater
    case drop

    static func next(after failure: ScrobbleFailure, at destination: ScrobbleDestination, renewed: Bool) -> ScrobbleRetry {
        switch failure {
        case .invalidSession: destination == .backroom && !renewed ? .renewSession : .keepForLater
        case .temporary, .offline: .keepForLater
        case .rejected: .drop
        }
    }
}
