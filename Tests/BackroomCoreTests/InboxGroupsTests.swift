import Foundation
import Testing
@testable import BackroomCore

struct InboxGroupsTests {
    let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func event(_ n: Int, _ kind: InboxEvent.Kind, _ subject: String, _ person: String) -> InboxEvent {
        InboxEvent(id: "e\(n)", kind: kind, subject: subject, person: person, at: start.addingTimeInterval(Double(n)))
    }

    @Test func oneRowPerThing() {
        var events = (0..<200).map { event($0, .reaction, "comment-1", "p\($0)") }
        events.append(event(300, .reply, "comment-1", "maya"))
        events.append(event(250, .reaction, "song-2", "sam"))
        let groups = InboxGroups.grouped(events)
        #expect(groups.count == 3, "200 reactions on one comment are one row, not 200")
        #expect(groups.map(\.kind) == [.reply, .reaction, .reaction], "newest group first")
        let big = groups.first { $0.subject == "comment-1" && $0.kind == .reaction }
        #expect(big?.people.first == "p199", "the newest person leads")
        #expect(big?.others == 199)
        #expect(big?.events.count == 200)
    }

    @Test func samePersonCountsOnce() {
        let events = [event(1, .reaction, "s", "maya"), event(2, .reaction, "s", "maya"), event(3, .reaction, "s", "sam")]
        let group = InboxGroups.grouped(events).first
        #expect(group?.people == ["sam", "maya"])
        #expect(group?.others == 1)
    }

    @Test func namesLine() {
        #expect(InboxGroups.names("Maya", others: 0) == "Maya")
        #expect(InboxGroups.names("Maya", others: 1) == "Maya and 1 other")
        #expect(InboxGroups.names("Maya", others: 12) == "Maya and 12 others")
    }

    @Test func fewAlertsForManyReactions() {
        let alerts = (0..<200).filter { InboxGroups.alerts(before: $0, after: $0 + 1) }.count
        #expect(alerts == 3, "the first, the 10th and the 100th of 200 reactions alert; the rest only update the row")
        #expect(InboxGroups.alerts(before: 0, after: 1))
        #expect(!InboxGroups.alerts(before: 1, after: 2))
        #expect(InboxGroups.alerts(before: 5, after: 20), "a batch that crosses 10 alerts once")
    }
}
