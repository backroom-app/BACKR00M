import Foundation

enum SpeedLimit {
    static let mile = 0.44704
    static let knot = 0.514444

    static func parse(_ tag: String) -> Double? {
        let first = tag.split(separator: ";").first.map(String.init) ?? ""
        let text = first.trimmingCharacters(in: .whitespaces).lowercased()
        let digits = text.prefix { $0.isNumber || $0 == "." }
        guard !digits.isEmpty, let value = Double(digits), value > 0 else { return nil }
        let unit = text.dropFirst(digits.count).trimmingCharacters(in: .whitespaces)
        switch unit {
        case "": return value / 3.6
        case "km/h", "kmh", "kph": return value / 3.6
        case "mph": return value * mile
        case "knots": return value * knot
        default: return nil
        }
    }
}

struct RoadSegment: Codable, Equatable, Sendable {
    let fromLatitude: Double
    let fromLongitude: Double
    let toLatitude: Double
    let toLongitude: Double
    let limit: Double
}

struct OverpassFailure: LocalizedError, Equatable, Sendable {
    let said: String

    var errorDescription: String? { "The speed limit server says: \(said)" }
}

enum OverpassRoads {
    static let notMapData = "The speed limit server sent something that isn't map data."

    private struct Remark: Decodable {
        let remark: String?
        let elements: [Ignored]?

        struct Ignored: Decodable {}
    }

    static func problem(_ data: Data) -> String? {
        if let answer = try? JSONDecoder().decode(Remark.self, from: data), answer.elements != nil {
            guard let remark = answer.remark?.trimmingCharacters(in: .whitespacesAndNewlines),
                  remark.contains("error") else { return nil }
            return remark
        }
        let text = String(decoding: data, as: UTF8.self)
        guard let range = text.range(of: "</strong>:") ?? text.range(of: "Error:") else { return notMapData }
        let rest = text[range.upperBound...]
        let line = rest.prefix { $0 != "<" && $0 != "\n" }.trimmingCharacters(in: .whitespacesAndNewlines)
        return line.isEmpty ? notMapData : line
    }

    private struct Answer: Decodable {
        struct Element: Decodable {
            struct Point: Decodable {
                let lat: Double
                let lon: Double
            }

            let type: String
            let tags: [String: String]?
            let geometry: [Point]?
        }

        let elements: [Element]
    }

    static func parse(_ data: Data) throws -> [RoadSegment] {
        let answer = try JSONDecoder().decode(Answer.self, from: data)
        return answer.elements.flatMap { element -> [RoadSegment] in
            guard element.type == "way", let tag = element.tags?["maxspeed"], let limit = SpeedLimit.parse(tag),
                  let points = element.geometry, points.count > 1 else { return [] }
            return zip(points, points.dropFirst()).map { a, b in
                RoadSegment(fromLatitude: a.lat, fromLongitude: a.lon, toLatitude: b.lat, toLongitude: b.lon, limit: limit)
            }
        }
    }
}

struct RoadLimits: Sendable {
    static let near = 30.0
    private static let cell = 0.01

    private struct Cell: Hashable, Sendable {
        let latitude: Int
        let longitude: Int
    }

    private let cells: [Cell: [RoadSegment]]

    init(_ segments: [RoadSegment]) {
        var cells: [Cell: [RoadSegment]] = [:]
        for segment in segments {
            let lows = (Self.index(min(segment.fromLatitude, segment.toLatitude)), Self.index(min(segment.fromLongitude, segment.toLongitude)))
            let highs = (Self.index(max(segment.fromLatitude, segment.toLatitude)), Self.index(max(segment.fromLongitude, segment.toLongitude)))
            guard highs.0 - lows.0 < 50, highs.1 - lows.1 < 50 else { continue }
            for latitude in lows.0...highs.0 {
                for longitude in lows.1...highs.1 {
                    cells[Cell(latitude: latitude, longitude: longitude), default: []].append(segment)
                }
            }
        }
        self.cells = cells
    }

    private static func index(_ degrees: Double) -> Int {
        Int((degrees / cell).rounded(.down))
    }

    func limit(latitude: Double, longitude: Double) -> Double? {
        let row = Self.index(latitude)
        let column = Self.index(longitude)
        var best: (distance: Double, limit: Double)?
        for dLat in -1...1 {
            for dLon in -1...1 {
                for segment in cells[Cell(latitude: row + dLat, longitude: column + dLon)] ?? [] {
                    let distance = Self.meters(latitude, longitude, to: segment)
                    if distance <= Self.near, distance < (best?.distance ?? .infinity) {
                        best = (distance, segment.limit)
                    }
                }
            }
        }
        return best?.limit
    }

    private static func meters(_ latitude: Double, _ longitude: Double, to segment: RoadSegment) -> Double {
        let scale = cos(latitude * .pi / 180)
        let perDegree = TrailGeo.earthRadius * .pi / 180
        let ax = (segment.fromLongitude - longitude) * scale * perDegree
        let ay = (segment.fromLatitude - latitude) * perDegree
        let bx = (segment.toLongitude - longitude) * scale * perDegree
        let by = (segment.toLatitude - latitude) * perDegree
        let dx = bx - ax
        let dy = by - ay
        let length = dx * dx + dy * dy
        let t = length == 0 ? 0 : min(max(-(ax * dx + ay * dy) / length, 0), 1)
        let x = ax + dx * t
        let y = ay + dy * t
        return (x * x + y * y).squareRoot()
    }
}

struct RoadTile: Hashable, Codable, Sendable {
    static let side = 0.5
    static let mostAtOnce = 400
    static let mostAsked = 8

    let south: Double
    let west: Double

    init(south: Double, west: Double) {
        self.south = south
        self.west = west
    }

    init(latitude: Double, longitude: Double) {
        south = (latitude / Self.side).rounded(.down) * Self.side + 0
        west = (longitude / Self.side).rounded(.down) * Self.side + 0
    }

    var name: String { String(format: "%.1f_%.1f", south, west) }

    var query: String {
        let box = String(format: "(%.1f,%.1f,%.1f,%.1f)", south, west, south + Self.side, west + Self.side)
        return "[out:json][timeout:90];way[\"highway\"][\"maxspeed\"]\(box);out tags geom;"
    }

    static func covering(_ points: [TrailPoint]) -> [RoadTile] {
        var seen: Set<RoadTile> = []
        var tiles: [RoadTile] = []
        for point in points {
            let tile = RoadTile(latitude: point.latitude, longitude: point.longitude)
            if seen.insert(tile).inserted { tiles.append(tile) }
        }
        return tiles
    }

    static func covering(south: Double, west: Double, north: Double, east: Double) -> [RoadTile] {
        let low = RoadTile(latitude: min(south, north), longitude: min(west, east))
        let high = RoadTile(latitude: max(south, north), longitude: max(west, east))
        let middle = (latitude: (south + north) / 2, longitude: (west + east) / 2)
        var rows = Int(((high.south - low.south) / side).rounded()) + 1
        var columns = Int(((high.west - low.west) / side).rounded()) + 1
        let square = Int(Double(mostAtOnce).squareRoot().rounded(.up)) + 1
        if rows * columns > mostAtOnce {
            if rows > square && columns > square {
                rows = square
                columns = square
            } else if rows <= square {
                columns = min(columns, mostAtOnce / rows + 1)
            } else {
                rows = min(rows, mostAtOnce / columns + 1)
            }
        }
        let center = RoadTile(latitude: middle.latitude, longitude: middle.longitude)
        let firstRow = min(max(center.south - Double(rows / 2) * side, low.south), high.south - Double(rows - 1) * side)
        let firstColumn = min(max(center.west - Double(columns / 2) * side, low.west), high.west - Double(columns - 1) * side)
        var tiles: [RoadTile] = []
        for row in 0..<rows {
            for column in 0..<columns {
                tiles.append(RoadTile(south: firstRow + Double(row) * side, west: firstColumn + Double(column) * side))
            }
        }
        func distance(_ tile: RoadTile) -> Double {
            let dLat = tile.south + side / 2 - middle.latitude
            let dLon = tile.west + side / 2 - middle.longitude
            return dLat * dLat + dLon * dLon
        }
        return Array(tiles.sorted { (distance($0), $0.south, $0.west) < (distance($1), $1.south, $1.west) }.prefix(mostAtOnce))
    }
}
