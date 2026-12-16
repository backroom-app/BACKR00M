import Foundation

struct TrailPoint: Codable, Equatable, Sendable {
    let latitude: Double
    let longitude: Double
    let at: Date
    var speed: Double? = nil
}

struct TrailFix: Equatable, Sendable {
    let latitude: Double
    let longitude: Double
    let accuracy: Double
    let simulated: Bool
    let at: Date
    var speed: Double = -1
}

enum TrailGeo {
    static let earthRadius = 6_371_000.0

    static func meters(_ a: TrailPoint, _ b: TrailPoint) -> Double {
        let lat1 = a.latitude * .pi / 180
        let lat2 = b.latitude * .pi / 180
        let dLat = lat2 - lat1
        let dLon = (b.longitude - a.longitude) * .pi / 180
        let h = sin(dLat / 2) * sin(dLat / 2) + cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * earthRadius * asin(min(1, h.squareRoot()))
    }
}

struct TrailFilter: Equatable, Sendable {
    static let worstAccuracy = 500.0
    static let spacing = 150.0
    static let fastest = 340.0
    static let confirmWithin = 2_000.0
    static let steps = 1_000.0
    static let heartbeat: TimeInterval = 5 * 60

    private(set) var last: TrailPoint?
    private var pending: TrailPoint?

    init(last: TrailPoint? = nil) {
        self.last = last
    }

    static func rounded(_ fix: TrailFix) -> TrailPoint {
        TrailPoint(latitude: (fix.latitude * steps).rounded() / steps + 0,
                   longitude: (fix.longitude * steps).rounded() / steps + 0,
                   at: fix.at, speed: fix.speed >= 0 && fix.speed.isFinite ? fix.speed : nil)
    }

    mutating func take(_ fix: TrailFix) -> [TrailPoint] {
        guard !fix.simulated, fix.accuracy >= 0, fix.accuracy <= Self.worstAccuracy,
              fix.latitude.isFinite, fix.longitude.isFinite else { return [] }
        let point = Self.rounded(fix)
        guard let last else {
            self.last = point
            return [point]
        }
        if let held = pending {
            if TrailGeo.meters(held, point) <= Self.confirmWithin {
                pending = nil
                self.last = point
                return TrailGeo.meters(held, point) < Self.spacing ? [held] : [held, point]
            }
            if !Self.possible(from: last, to: point) {
                pending = point
                return []
            }
            pending = nil
        } else if !Self.possible(from: last, to: point) {
            pending = point
            return []
        }
        guard TrailGeo.meters(last, point) >= Self.spacing else { return [] }
        self.last = point
        return [point]
    }

    mutating func stay(at now: Date) -> TrailPoint? {
        guard let last, now.timeIntervalSince(last.at) >= Self.heartbeat else { return nil }
        let still = TrailPoint(latitude: last.latitude, longitude: last.longitude, at: now)
        self.last = still
        return still
    }

    private static func possible(from a: TrailPoint, to b: TrailPoint) -> Bool {
        let seconds = max(b.at.timeIntervalSince(a.at), 1)
        return TrailGeo.meters(a, b) / seconds <= fastest
    }
}
