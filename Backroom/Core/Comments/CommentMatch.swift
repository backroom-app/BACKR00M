import Foundation

enum CommentMatchStrength: String, Codable, Sendable {
    case strong, possible

    var title: String {
        switch self {
        case .strong: "Strong match"
        case .possible: "Possible match"
        }
    }
}

struct CommentMatchOption: Equatable, Identifiable, Sendable {
    let song: ResolvedSong
    let strength: CommentMatchStrength

    var id: String { song.recordingID ?? song.songID }
}

enum CommentMatch: Equatable, Sendable {
    case sure(ResolvedSong)
    case unclear([CommentMatchOption])
    case none

    static let closeMs = 2000

    static func of(_ rows: [ResolvedSong], lengthMs: Int?) -> CommentMatch {
        if let sure = rows.first(where: \.sure) { return .sure(sure) }
        var seen: Set<String> = []
        let unique = rows.filter { seen.insert($0.recordingID ?? $0.songID).inserted }
        guard !unique.isEmpty else { return .none }
        func gap(_ row: ResolvedSong) -> Int {
            guard let lengthMs, let other = row.lengthMs else { return .max }
            return abs(other - lengthMs)
        }
        let options = unique.enumerated()
            .map { place, row in
                (place: place, gap: gap(row),
                 option: CommentMatchOption(song: row, strength: gap(row) <= closeMs ? .strong : .possible))
            }
            .sorted { a, b in a.gap != b.gap ? a.gap < b.gap : a.place < b.place }
            .map(\.option)
        return .unclear(options)
    }

    var sharedSong: String? {
        guard case .unclear(let options) = self, let first = options.first?.song.songID,
              options.allSatisfy({ $0.song.songID == first }) else { return nil }
        return first
    }
}

enum CommentMatchChoice: Codable, Equatable, Sendable {
    case linked(ResolvedSong)
    case noMatch
}

struct CommentMatchMemory: Codable, Equatable, Sendable {
    static let limit = 2000
    private(set) var choices: [String: CommentMatchChoice] = [:]
    private(set) var order: [String] = []

    func choice(for key: String) -> CommentMatchChoice? { choices[key] }

    mutating func remember(_ choice: CommentMatchChoice, for key: String) {
        choices[key] = choice
        order.removeAll { $0 == key }
        order.append(key)
        while order.count > Self.limit {
            choices[order.removeFirst()] = nil
        }
    }
}
