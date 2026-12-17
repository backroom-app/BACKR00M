import Foundation
import Testing
@testable import BackroomCore

struct RoadTileOrderTests {
    @Test func theTilesInTheMiddleOfTheScreenComeFirst() {
        let area = RoadTile.covering(south: 26.1, west: -84.4, north: 29.8, east: -80.1)
        #expect(area.first == RoadTile(latitude: 27.95, longitude: -82.25), "the tile holding the middle of the screen is asked first")
        let asked = Set(area.prefix(RoadTile.mostAsked))
        let middle = (latitude: 27.95, longitude: -82.25)
        let farthestAsked = asked.map { distance($0, middle) }.max() ?? 0
        let nearestLeft = area.dropFirst(RoadTile.mostAsked).map { distance($0, middle) }.min() ?? .infinity
        #expect(farthestAsked <= nearestLeft, "one download takes the tiles nearest the middle, never the screen's corner")
        #expect(Set(area).count == area.count, "no tile is asked twice")
    }

    private func distance(_ tile: RoadTile, _ point: (latitude: Double, longitude: Double)) -> Double {
        let dLat = tile.south + RoadTile.side / 2 - point.latitude
        let dLon = tile.west + RoadTile.side / 2 - point.longitude
        return dLat * dLat + dLon * dLon
    }
}
