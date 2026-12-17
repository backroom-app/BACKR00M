import Foundation

struct SpeedingMark: Equatable, Sendable {
    let at: Date
    let latitude: Double
    let longitude: Double
    let speed: Double
    let limit: Double
    let song: String?
}

enum Speeding {
    static let margin = 5 * SpeedLimit.mile
    static let songWindow: TimeInterval = 10 * 60
    static let joined: TimeInterval = 60

    static func marks(_ points: [TrailPoint], limit: (TrailPoint) -> Double?,
                      plays: [PlayHistoryEntry]) -> [SpeedingMark] {
        let started = plays.sorted { $0.playedAt < $1.playedAt }
        return points.compactMap { point in
            guard let speed = point.speed, let limit = limit(point), speed >= limit + margin else { return nil }
            let song = started.last { $0.playedAt <= point.at && point.at.timeIntervalSince($0.playedAt) <= songWindow }
            return SpeedingMark(at: point.at, latitude: point.latitude, longitude: point.longitude,
                                speed: speed, limit: limit, song: song?.item.displayTitle)
        }
    }

    static func worst(_ marks: [SpeedingMark]) -> SpeedingMark? {
        marks.max { ($0.speed - $0.limit) < ($1.speed - $1.limit) }
    }

    static func text(_ mark: SpeedingMark, miles: Bool) -> String {
        let unit = miles ? SpeedLimit.mile : 1 / 3.6
        return "\(Int((mark.speed / unit).rounded())) in a \(Int((mark.limit / unit).rounded()))"
    }
}
