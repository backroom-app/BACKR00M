import Foundation

enum PlaceNames {
    static let farthest: Double = 50_000
    static let metersPerDegree: Double = 111_195

    static func nearest(latitude: Double, longitude: Double) -> String? {
        guard let url = Bundle.main.url(forResource: "PlaceNames", withExtension: "tsv"),
              let table = try? String(contentsOf: url, encoding: .utf8) else { return nil }
        return nearest(latitude: latitude, longitude: longitude, in: table)
    }

    static func nearest(latitude: Double, longitude: Double, in table: String) -> String? {
        let squeeze = cos(latitude * .pi / 180)
        var best: (name: Substring, distance: Double)?
        for line in table.split(separator: "\n") {
            let fields = line.split(separator: "\t", omittingEmptySubsequences: false)
            guard fields.count == 3, !fields[0].isEmpty, let lat = Double(fields[1]), let lon = Double(fields[2]) else { continue }
            let across = abs(lon - longitude)
            let east = min(across, 360 - across) * squeeze
            let north = lat - latitude
            let distance = east * east + north * north
            if distance < best?.distance ?? .infinity { best = (fields[0], distance) }
        }
        guard let best, best.distance.squareRoot() * metersPerDegree <= farthest else { return nil }
        return String(best.name)
    }
}
