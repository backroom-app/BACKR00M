import Foundation
import Testing
@testable import BackroomCore

struct RoadLimitsTests {
    @Test func readsOpenStreetMapSpeedTags() {
        #expect(SpeedLimit.parse("55 mph").map { ($0 / SpeedLimit.mile * 100).rounded() / 100 } == 55, "miles per hour")
        #expect(SpeedLimit.parse("90").map { ($0 * 3.6 * 100).rounded() / 100 } == 90, "a bare number is km/h")
        #expect(SpeedLimit.parse("50 km/h").map { ($0 * 3.6 * 100).rounded() / 100 } == 50, "km/h spelled out")
        #expect(SpeedLimit.parse("60;50").map { ($0 * 3.6 * 100).rounded() / 100 } == 60, "two limits: the first")
        for tag in ["none", "signals", "walk", "US:urban", "", "fast"] {
            #expect(SpeedLimit.parse(tag) == nil, "\(tag) is no number to compare a speed with")
        }
    }

    @Test func readsAnOverpassAnswer() throws {
        let json = """
        {"elements":[
          {"type":"way","id":1,"tags":{"highway":"primary","maxspeed":"55 mph"},
           "geometry":[{"lat":27.0,"lon":-82.0},{"lat":27.0,"lon":-82.01},{"lat":27.001,"lon":-82.02}]},
          {"type":"way","id":2,"tags":{"highway":"residential","maxspeed":"none"},
           "geometry":[{"lat":27.1,"lon":-82.0},{"lat":27.1,"lon":-82.01}]},
          {"type":"node","id":3,"lat":27.0,"lon":-82.0}
        ]}
        """
        let roads = try OverpassRoads.parse(Data(json.utf8))
        #expect(roads.count == 2, "each pair of points of a way with a readable limit is one stretch; ways without one are left out")
        #expect(roads.allSatisfy { abs($0.limit - 55 * SpeedLimit.mile) < 0.001 }, "the stretch carries its way's limit")
        #expect((try? OverpassRoads.parse(Data("<html>busy</html>".utf8))) == nil, "a server error page is not read as no roads")
    }

    @Test func findsTheLimitOfTheRoadUnderAPoint() {
        let road = RoadSegment(fromLatitude: 27.0, fromLongitude: -82.0, toLatitude: 27.0, toLongitude: -82.02, limit: 25)
        let side = RoadSegment(fromLatitude: 27.0002, fromLongitude: -82.0, toLatitude: 27.0002, toLongitude: -82.02, limit: 13)
        let limits = RoadLimits([road, side])
        #expect(limits.limit(latitude: 27.00003, longitude: -82.01) == 25, "the nearest road's limit (3 m off it)")
        #expect(limits.limit(latitude: 27.00016, longitude: -82.01) == 13, "of two roads in reach, the closer one wins (4 m over 18 m)")
        #expect(limits.limit(latitude: 27.01, longitude: -82.01) == nil, "a point a kilometer off any road has no limit")
        #expect(RoadLimits([]).limit(latitude: 27, longitude: -82) == nil, "no pack, no limit")
    }

    @Test func tilesCoverWhereYouListened() {
        let tile = RoadTile(latitude: 27.3, longitude: -82.7)
        #expect(tile == RoadTile(south: 27.0, west: -83.0), "a tile is the half degree square holding the point")
        #expect(tile.name == "27.0_-83.0", "one file name per tile")
        #expect(tile.query.contains("(27.0,-83.0,27.5,-82.5)") && tile.query.contains("maxspeed"), "the tile asks only for roads with a limit, in its own box")
        let area = RoadTile.covering(south: 27.2, west: -83.4, north: 28.1, east: -82.1)
        #expect(area.count == 9, "a drawn area takes every tile it touches")
        #expect(RoadTile.covering(south: -10, west: -10, north: 10, east: 10).count == RoadTile.mostAtOnce, "a whole continent is cut to the most tiles one download takes")
        #expect(RoadTile.covering(south: 0, west: -170, north: 0.2, east: 170).count == RoadTile.mostAtOnce, "so is one long row of tiles")
        let points = [TrailPoint(latitude: 27.1, longitude: -82.1, at: Date()), TrailPoint(latitude: 27.2, longitude: -82.2, at: Date())]
        #expect(RoadTile.covering(points) == [RoadTile(south: 27.0, west: -82.5)], "a trail needs only the tiles it passed through")
    }

    private static let serverDown = #"""
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Strict//EN"
    "http://www.w3.org/TR/xhtml1/DTD/xhtml1-strict.dtd">
<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="en" lang="en">
<head>
  <meta http-equiv="content-type" content="text/html; charset=utf-8" lang="en"/>
  <title>OSM3S Response</title>
</head>
<body>

<p>The data included in this document is from www.openstreetmap.org. The data is made available under ODbL.</p>
<p><strong style="color:#FF0000">Error</strong>: runtime error: open64: 2 No such file or directory /opt/osm/db//osm3s_osm_base Unix_Socket::7 </p>

</body>
</html>
"""#

    @Test func saysWhatTheServerSaid() {
        #expect(OverpassRoads.problem(Data(Self.serverDown.utf8)) == "runtime error: open64: 2 No such file or directory /opt/osm/db//osm3s_osm_base Unix_Socket::7",
                "a real Overpass answer (HTTP 200, an error page, Dec 16): its own error line, not a bare failure")
        let timedOut = #"{"version":0.6,"remark":"runtime error: Query timed out in \"query\" at line 1 after 91 seconds.","elements":[]}"#
        #expect(OverpassRoads.problem(Data(timedOut.utf8)) == "runtime error: Query timed out in \"query\" at line 1 after 91 seconds.",
                "a JSON answer with a remark says the remark (Overpass gives up but still answers 200)")
        let fine = #"{"version":0.6,"elements":[]}"#
        #expect(OverpassRoads.problem(Data(fine.utf8)) == nil, "a good answer has no problem")
        #expect(OverpassRoads.problem(Data("garbage".utf8)) == "The speed limit server sent something that isn't map data.",
                "anything else says so plainly")
        #expect(OverpassFailure(said: "x").errorDescription == "The speed limit server says: x", "the toast's words, through ErrorNotice")
    }
}
