import Foundation

protocol ListenedPlay {
    var listenedArtist: String { get }
    var playedAt: Date { get }
    var heardSeconds: TimeInterval { get }
}

enum SessionArtists {
    static let lateRecord: TimeInterval = 300

    static func window(_ header: SessionHeader) -> ClosedRange<Date> {
        header.startedAt...header.endedAt.addingTimeInterval(lateRecord)
    }

    static func artists<Play: ListenedPlay>(in header: SessionHeader, entries: [Play]) -> [(name: String, seconds: TimeInterval)] {
        let range = window(header)
        var totals: [String: (name: String, seconds: TimeInterval)] = [:]
        for entry in entries where range.contains(entry.playedAt) {
            let name = entry.listenedArtist
            guard !name.isEmpty else { continue }
            let key = name.lowercased()
            totals[key] = (totals[key]?.name ?? name, (totals[key]?.seconds ?? 0) + entry.heardSeconds)
        }
        return totals.values.sorted {
            if $0.seconds != $1.seconds { return $0.seconds > $1.seconds }
            let left = $0.name.lowercased(), right = $1.name.lowercased()
            return left != right ? left < right : $0.name < $1.name
        }
    }

    static func names<Play: ListenedPlay>(_ entries: [Play]) -> [String] {
        var counts: [String: (name: String, plays: Int)] = [:]
        for entry in entries {
            let name = entry.listenedArtist
            guard !name.isEmpty else { continue }
            let key = name.lowercased()
            counts[key] = (counts[key]?.name ?? name, (counts[key]?.plays ?? 0) + 1)
        }
        return counts.values.sorted { $0.plays != $1.plays ? $0.plays > $1.plays : $0.name < $1.name }.map(\.name)
    }
}
