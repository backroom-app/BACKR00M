import Foundation

struct WeeklyRecapNotice: Equatable, Sendable {
    static let prefix = "weekly-recap-"

    let id: String
    let fireAt: Date
    let title: String
    let body: String

    static func weekID(started: Date, calendar: Calendar = .current) -> String {
        let day = calendar.dateComponents([.year, .month, .day], from: calendar.startOfDay(for: started))
        return prefix + "\(day.year ?? 0)-\(day.month ?? 0)-\(day.day ?? 0)"
    }

    static func plan(started: Date, now: Date, calendar: Calendar = .current) -> WeeklyRecapNotice? {
        guard let ready = WeeklyRecapCard.readyAt(started: started, calendar: calendar), now < ready else { return nil }
        return WeeklyRecapNotice(id: weekID(started: started, calendar: calendar), fireAt: ready,
                                 title: WeeklyRecapCard.notice.title, body: WeeklyRecapCard.notice.body)
    }
}

struct PastRecap: Codable, Equatable, Sendable, Identifiable {
    let id: String
    let readyAt: Date
    let album: String
    let artist: String
    let plays: Int
    let time: String
}

enum PastRecaps {
    static func adding(_ recap: PastRecap, to list: [PastRecap]) -> [PastRecap] {
        guard !list.contains(where: { $0.id == recap.id }) else { return list }
        return ([recap] + list).sorted { $0.readyAt > $1.readyAt }
    }

    static func merged(_ local: [PastRecap], _ remote: [PastRecap]) -> [PastRecap] {
        var seen = Set<String>()
        var out: [PastRecap] = []
        for recap in local + remote where seen.insert(recap.id).inserted {
            out.append(recap)
        }
        return out.sorted { $0.readyAt != $1.readyAt ? $0.readyAt > $1.readyAt : $0.id > $1.id }
    }

    static func unsent(_ local: [PastRecap], remote: [PastRecap]) -> [PastRecap] {
        let there = Set(remote.map(\.id))
        return local.filter { !there.contains($0.id) }
    }
}
