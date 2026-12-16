import Foundation

enum MapColorBy: String, Codable, CaseIterable, Sendable {
    case artist, album
}

struct MapTop: Equatable, Sendable {
    let name: String
    let item: MediaItem
    let seconds: TimeInterval
}

struct MapDay: Equatable, Identifiable, Sendable {
    let id: Date
    let runs: [[TrailPoint]]
    let top: MapTop?
}

enum MapDays {
    static let breakGap: TimeInterval = 10 * 60

    static func runs(_ points: [TrailPoint]) -> [[TrailPoint]] {
        var runs: [[TrailPoint]] = []
        for point in points.sorted(by: { $0.at < $1.at }) {
            if let previous = runs.last?.last, point.at.timeIntervalSince(previous.at) <= breakGap {
                runs[runs.count - 1].append(point)
            } else {
                runs.append([point])
            }
        }
        return runs
    }

    static func days(_ points: [TrailPoint], plays: [PlayHistoryEntry], in window: DateInterval,
                     by colorBy: MapColorBy, calendar: Calendar) -> [MapDay] {
        let shown = points.filter { window.contains($0.at) }
        let grouped = Dictionary(grouping: shown) { calendar.startOfDay(for: $0.at) }
        return grouped.keys.sorted().map { day in
            let dayRuns = runs(grouped[day] ?? [])
            let first = dayRuns.first?.first?.at ?? day
            let last = dayRuns.last?.last?.at ?? day
            let heard = plays.filter { $0.isCounted && $0.playedAt >= first.addingTimeInterval(-breakGap) && $0.playedAt <= last }
            return MapDay(id: day, runs: dayRuns, top: top(heard, by: colorBy))
        }
    }

    static func top(_ plays: [PlayHistoryEntry], by colorBy: MapColorBy) -> MapTop? {
        let ordered = plays.sorted { $0.playedAt < $1.playedAt }
        var groups: [String: (name: String, seconds: TimeInterval, first: Date)] = [:]
        for play in ordered {
            let (key, name) = group(play.item, by: colorBy)
            let seconds = play.secondsListened ?? play.item.duration ?? 0
            let found = groups[key] ?? (name, 0, play.playedAt)
            groups[key] = (found.name, found.seconds + seconds, found.first)
        }
        guard let best = groups.max(by: { a, b in
            a.value.seconds != b.value.seconds ? a.value.seconds < b.value.seconds : a.value.first > b.value.first
        }) else { return nil }
        var items: [String: (item: MediaItem, seconds: TimeInterval, first: Date)] = [:]
        for play in ordered where group(play.item, by: colorBy).key == best.key {
            let albumKey = group(play.item, by: .album).key + PlayArt.apart(play.item)
            let found = items[albumKey] ?? (play.item, 0, play.playedAt)
            items[albumKey] = (found.item, found.seconds + (play.secondsListened ?? play.item.duration ?? 0), found.first)
        }
        guard let shown = items.values.max(by: { a, b in a.seconds != b.seconds ? a.seconds < b.seconds : a.first > b.first })
        else { return nil }
        return MapTop(name: best.value.name, item: shown.item, seconds: best.value.seconds)
    }

    static func marks(_ points: [TrailPoint], in window: DateInterval) -> [ClosedRange<Double>] {
        guard window.duration > 0 else { return [] }
        return runs(points.filter { window.contains($0.at) }).compactMap { run in
            guard let first = run.first, let last = run.last else { return nil }
            let low = first.at.timeIntervalSince(window.start) / window.duration
            let high = last.at.timeIntervalSince(window.start) / window.duration
            return min(max(low, 0), 1)...min(max(high, 0), 1)
        }
    }

    private static func group(_ item: MediaItem, by colorBy: MapColorBy) -> (key: String, name: String) {
        switch colorBy {
        case .artist:
            let name = item.displayArtist
            return (fold(name), name)
        case .album:
            let name = item.albumTitle ?? item.displayTitle
            return (fold(name) + "\u{1F}" + fold(item.coverArtist), name)
        }
    }

    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
