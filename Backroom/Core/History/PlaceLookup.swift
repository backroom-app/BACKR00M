import Foundation

enum PlaceLookup {
    static let askOnStatsOpen = 2

    static func asks(statsOpens: Int, answered: Bool) -> Bool {
        !answered && statsOpens == askOnStatsOpen
    }

    static func name(geocoded: String?, bundled: String?, allowed: Bool) -> String? {
        guard allowed, let geocoded, !geocoded.trimmingCharacters(in: .whitespaces).isEmpty else { return bundled }
        return geocoded
    }

    static func key(latitude: Double, longitude: Double) -> String {
        let lat = (latitude * 100).rounded() / 100 + 0
        let lon = (longitude * 100).rounded() / 100 + 0
        return String(format: "%.2f,%.2f", lat, lon)
    }
}
