import Foundation

struct SessionListing: Sendable {
    enum Order: String, CaseIterable, Identifiable, Sendable {
        case newest = "Most Recent"
        case oldest = "Oldest"
        case listening = "Most Listening"

        var id: String { rawValue }
    }

    struct Key: Equatable, Sendable {
        let revision: Int
        let current: SessionHeader?
        let order: Order
        let artist: String?
        let seconds: [UUID: TimeInterval]
        var places = false
    }

    struct Day: Sendable {
        let day: Date
        let sessions: [SessionHeader]
    }

    let key: Key
    let sessions: [SessionHeader]
    let days: [Day]
    let activeDays: Set<Date>
    let continued: [UUID: String]
    let currentID: UUID?

    init(_ headers: [SessionHeader], key: Key) {
        self.key = key
        currentID = key.current?.id
        var list = headers
        if key.artist != nil { list = list.filter { key.seconds[$0.id] != nil } }
        switch key.order {
        case .newest:
            list.sort { $0.startedAt > $1.startedAt }
        case .oldest:
            list.sort { $0.startedAt < $1.startedAt }
        case .listening:
            list.sort {
                let a = key.artist == nil ? $0.heard : key.seconds[$0.id] ?? 0
                let b = key.artist == nil ? $1.heard : key.seconds[$1.id] ?? 0
                return a != b ? a > b : $0.startedAt > $1.startedAt
            }
        }
        sessions = list
        days = SessionCalendar.byDay(list).map { Day(day: $0.day, sessions: $0.sessions) }
        activeDays = SessionCalendar.activeDays(key.artist == nil ? headers : list)
        let byID = Dictionary(headers.map { ($0.id, $0) }) { first, _ in first }
        var continued: [UUID: String] = [:]
        for header in list {
            if let line = HistoryText.continued(header, parent: header.parent.flatMap { byID[$0] }, places: key.places) {
                continued[header.id] = line
            }
        }
        self.continued = continued
    }
}
