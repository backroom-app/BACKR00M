import Foundation
import Testing
@testable import BackroomCore

struct RoadPackTests {
    private static let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .deletingLastPathComponent().appendingPathComponent("RoadPacks")

    @Test func readsAPackTheTilerWrote() throws {
        let data = try Data(contentsOf: Self.folder.appendingPathComponent("v1/27.5_-82.5.json"))
        let roads = try RoadPack.parse(data)
        #expect(roads.count == 3, "two ways with a limit, three stretches between their points")
        #expect(roads.first == RoadSegment(fromLatitude: 27.6, fromLongitude: -82.4, toLatitude: 27.6, toLongitude: -82.41,
                                           limit: 24.59), "points come back from 1e-5 degree steps, the limit in meters a second")
        #expect(roads.last?.toLatitude == 27.70002, "each point adds its step to the one before")
        let limits = RoadLimits(roads)
        #expect(limits.limit(latitude: 27.60001, longitude: -82.405) == 24.59, "a pack's roads answer like Overpass's")
    }

    @Test func refusesWhatIsNotAPack() {
        #expect((try? RoadPack.parse(Data("<html>not found</html>".utf8))) == nil, "an error page is not an empty pack")
        #expect((try? RoadPack.parse(Data(#"{"v":2,"ways":[]}"#.utf8))) == nil, "a pack of another version is not read as no roads")
        let odd = #"{"v":1,"ways":[{"l":20,"p":[2760000,-8240000,5]},{"l":0,"p":[1,2,3,4]},{"l":20,"p":[1,2]}]}"#
        #expect((try? RoadPack.parse(Data(odd.utf8))) == [], "a way with half a point, no limit or one point gives no stretch")
        #expect(RoadPack.path(RoadTile(south: 27.5, west: -82.5)) == "/v1/27.5_-82.5.json", "one address per tile, named like the saved file")
    }

    @Test func theManifestSaysWhereEachTileComesFrom() throws {
        let manifest = try RoadManifest.parse(Data(contentsOf: Self.folder.appendingPathComponent("v1/manifest.json")))
        let packed = RoadTile(south: 27.5, west: -82.5)
        let empty = RoadTile(south: 27.0, west: -82.5)
        let outside = RoadTile(south: 51.0, west: 0.0)
        #expect(manifest.source(for: packed) == .pack(hash: manifest.tiles[packed.name] ?? ""), "a tile with roads is downloaded from the packs")
        #expect(manifest.source(for: empty) == .empty, "a covered tile without limits needs no download")
        #expect(manifest.source(for: outside) == .overpass, "a tile the packs do not cover still asks Overpass")
        #expect(manifest.stale([packed, empty, outside], have: [packed.name: "old", empty.name: ""]) == [packed],
                "only a covered tile whose saved copy differs is downloaded again")
        #expect(manifest.stale([packed], have: [packed.name: manifest.tiles[packed.name] ?? ""]) == [], "a current copy is kept")
        #expect((try? RoadManifest.parse(Data(#"{"v":2,"built":"x","tiles":{}}"#.utf8))) == nil, "a manifest of another version is not read")
    }
}
