import Foundation
import Testing
@testable import BackroomCore

struct SpeedingTests {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func point(_ minute: Double, _ mph: Double?) -> TrailPoint {
        TrailPoint(latitude: 27.0, longitude: -82.0 - minute / 1000, at: start.addingTimeInterval(minute * 60),
                   speed: mph.map { $0 * SpeedLimit.mile })
    }

    private func play(_ title: String, at minute: Double) -> PlayHistoryEntry {
        let item = MediaItem(id: title, title: title, artistName: "Artist",
                             source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/\(title).mp3")))
        return PlayHistoryEntry(id: UUID(), item: item, playedAt: start.addingTimeInterval(minute * 60), secondsListened: 200)
    }

    @Test func marksOnlyClearlyOverTheLimit() {
        let limit = 55 * SpeedLimit.mile
        let marks = Speeding.marks([point(0, 58), point(1, 61), point(2, 82), point(3, nil)], limit: { _ in limit }, plays: [])
        #expect(marks.map(\.at) == [start.addingTimeInterval(60), start.addingTimeInterval(120)], "3 over is not marked, 6 over and more is, no speed is never marked")
        let none = Speeding.marks([point(0, 90)], limit: { _ in nil }, plays: [])
        #expect(none.isEmpty, "a road with no known limit is never marked")
    }

    @Test func namesTheSongThatWasPlaying() {
        let marks = Speeding.marks([point(5, 82), point(30, 82)], limit: { _ in 55 * SpeedLimit.mile },
                                   plays: [play("Nights", at: 1), play("Ivy", at: 4), play("Later", at: 40)])
        #expect(marks.first?.song == "Ivy", "the last song started before the moment")
        #expect(marks.last?.song == nil, "with nothing started in the 10 minutes before, no song is named")
    }

    @Test func saysItLikeTheDesign() {
        let mark = SpeedingMark(at: start, latitude: 27, longitude: -82, speed: 82 * SpeedLimit.mile, limit: 55 * SpeedLimit.mile, song: nil)
        #expect(Speeding.text(mark, miles: true) == "82 in a 55", "the owner's mockup: speed in a limit")
        #expect(Speeding.text(mark, miles: false) == "132 in a 89", "km/h where the phone uses kilometers")
        let worst = Speeding.worst([mark, SpeedingMark(at: start, latitude: 27, longitude: -82, speed: 60 * SpeedLimit.mile, limit: 30 * SpeedLimit.mile, song: nil)])
        #expect(worst?.limit == 30 * SpeedLimit.mile, "the callout is the mark furthest over its limit")
    }
}
