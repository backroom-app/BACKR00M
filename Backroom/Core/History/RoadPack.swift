import Foundation

struct RoadPackFailure: LocalizedError, Equatable, Sendable {
    let said: String

    var errorDescription: String? { "The speed limit pack is unreadable: \(said)" }
}

enum RoadPack {
    static let host = "roads.joinbackroom.app"
    static let version = 1
    static let scale = 100_000.0

    static var manifestPath: String { "/v\(version)/manifest.json" }

    static func path(_ tile: RoadTile) -> String { "/v\(version)/\(tile.name).json" }

    private struct File: Decodable {
        struct Way: Decodable {
            let l: Double
            let p: [Int]
        }

        let v: Int
        let ways: [Way]
    }

    static func parse(_ data: Data) throws -> [RoadSegment] {
        guard let file = try? JSONDecoder().decode(File.self, from: data) else { throw RoadPackFailure(said: "not a pack") }
        guard file.v == version else { throw RoadPackFailure(said: "pack version \(file.v)") }
        return file.ways.flatMap { way -> [RoadSegment] in
            guard way.l > 0, way.l.isFinite, way.p.count >= 4, way.p.count.isMultiple(of: 2) else { return [] }
            var latitude = way.p[0]
            var longitude = way.p[1]
            var points = [(Double(latitude) / scale, Double(longitude) / scale)]
            for index in stride(from: 2, to: way.p.count, by: 2) {
                latitude += way.p[index]
                longitude += way.p[index + 1]
                points.append((Double(latitude) / scale, Double(longitude) / scale))
            }
            return zip(points, points.dropFirst()).map { a, b in
                RoadSegment(fromLatitude: a.0, fromLongitude: a.1, toLatitude: b.0, toLongitude: b.1, limit: way.l)
            }
        }
    }
}

struct RoadManifest: Equatable, Sendable {
    enum Source: Equatable, Sendable {
        case pack(hash: String)
        case empty
        case overpass
    }

    let built: String
    let tiles: [String: String]

    private struct File: Decodable {
        let v: Int
        let built: String
        let tiles: [String: String]
    }

    static func parse(_ data: Data) throws -> RoadManifest {
        guard let file = try? JSONDecoder().decode(File.self, from: data) else { throw RoadPackFailure(said: "not a manifest") }
        guard file.v == RoadPack.version else { throw RoadPackFailure(said: "manifest version \(file.v)") }
        return RoadManifest(built: file.built, tiles: file.tiles)
    }

    func source(for tile: RoadTile) -> Source {
        guard let hash = tiles[tile.name] else { return .overpass }
        return hash.isEmpty ? .empty : .pack(hash: hash)
    }

    func stale(_ tiles: [RoadTile], have: [String: String]) -> [RoadTile] {
        tiles.filter { tile in
            guard let hash = self.tiles[tile.name] else { return false }
            return have[tile.name] != hash
        }
    }
}
