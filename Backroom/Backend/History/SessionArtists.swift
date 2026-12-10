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

    static func seconds<Play: ListenedPlay>(of artist: String, in headers: [SessionHeader], entries: [Play]) -> [UUID: TimeInterval] {
        let wanted = artist.lowercased()
        let sorted = entries.filter { $0.listenedArtist.lowercased() == wanted }.sorted { $0.playedAt < $1.playedAt }
        var result: [UUID: TimeInterval] = [:]
        for header in headers {
            let range = window(header)
            var low = 0
            var high = sorted.count
            while low < high {
                let mid = (low + high) / 2
                if sorted[mid].playedAt < range.lowerBound { low = mid + 1 } else { high = mid }
            }
            var total: TimeInterval = 0
            while low < sorted.count, sorted[low].playedAt <= range.upperBound {
                total += sorted[low].heardSeconds
                low += 1
            }
            if total > 0 { result[header.id] = total }
        }
        return result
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
        return totals.values.sorted { $0.seconds > $1.seconds }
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
