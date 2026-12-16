import Foundation
import Testing
@testable import BackroomCore

struct ActivityItemTests {
    private static func titles(_ name: String) -> [(running: String, done: String)] {
        ActivityKind.allCases.map { kind in
            let item = ActivityItem(key: .init(kind: kind, tag: "", subject: .text(name)), time: Date())
            return (item.title(running: true), item.title(running: false))
        }
    }

    @Test func aDownloadingSongShowsUnderNowAndLandsInRecent() {
        let rows = Self.titles("Blinding Lights")
        #expect(rows.contains { $0.running == "Downloading Blinding Lights" }, "a song that is downloading shows no row under Now")
        #expect(rows.contains { $0.done == "Downloaded Blinding Lights" }, "a finished download shows no row in Recent")
    }
}
