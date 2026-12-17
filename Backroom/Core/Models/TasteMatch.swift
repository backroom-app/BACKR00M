import Foundation

struct TasteMatch: Decodable, Equatable, Sendable {
    enum Status: String, Decodable, Sendable {
        case ok, ghost, few
    }

    struct Artist: Decodable, Equatable, Sendable {
        let name: String
    }

    struct Song: Decodable, Equatable, Sendable {
        let title: String
        let artist: String
    }

    let status: Status
    let score: Int
    let artists: [Artist]
    let songs: [Song]

    enum CodingKeys: String, CodingKey {
        case status, score, artists, songs
    }

    init(status: Status, score: Int = 0, artists: [Artist] = [], songs: [Song] = []) {
        self.status = status
        self.score = score
        self.artists = artists
        self.songs = songs
    }

    init(from decoder: any Decoder) throws {
        let box = try decoder.container(keyedBy: CodingKeys.self)
        status = try box.decode(Status.self, forKey: .status)
        score = min(max(try box.decodeIfPresent(Int.self, forKey: .score) ?? 0, 0), 100)
        artists = try box.decodeIfPresent([Artist].self, forKey: .artists) ?? []
        songs = try box.decodeIfPresent([Song].self, forKey: .songs) ?? []
    }

    var ring: Double { status == .ok ? Double(score) / 100 : 0 }

    var percent: String { status == .ok ? "\(score)%" : "–" }

    static let fewPlays = 20

    func words(friend: String) -> String {
        switch status {
        case .ghost: "Not right now. One of you is in ghost mode."
        case .few: "Not enough listening yet. You both need \(Self.fewPlays) plays in the last 90 days."
        case .ok:
            switch score {
            case 80...: "You and \(friend) are taste twins."
            case 60..<80: "You and \(friend) have a lot in common."
            case 35..<60: "You and \(friend) meet in the middle."
            case 1..<35: "You and \(friend) live in different worlds."
            default: "You and \(friend) share nothing yet."
            }
        }
    }
}
