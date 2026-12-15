import Foundation
import Testing
@testable import BackroomCore

struct InboxNoticesTests {
    let maya = "6F9619FF-8B86-D011-B42D-00CF4FC964FF"
    let sam = "7A9619FF-8B86-D011-B42D-00CF4FC964FF"
    let now = Date(timeIntervalSince1970: 1_797_328_800)
    var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    func rows(_ json: String) throws -> [InboxNoticeRow] {
        try JSONDecoder().decode([InboxNoticeRow].self, from: Data(json.utf8))
    }

    @Test func serverRowsBecomeNotices() throws {
        let json = """
        [{"id":3,"kind":"reaction","created_at":"2026-12-15T09:00:00.123456+00:00","seen_at":null,
          "message":{"sender":"\(maya)","reaction":"🔥","song_title":"Saturn","song_artist":"SZA"}},
         {"id":2,"kind":"friend_request","created_at":"2026-12-15T08:00:00+00:00","seen_at":"2026-12-15T08:30:00+00:00",
          "actor_id":"\(sam)","message":null},
         {"id":1,"kind":"recap","created_at":"2026-12-14T08:00:00+00:00","seen_at":null,"message":null}]
        """
        let notices = InboxNotices.notices(from: try rows(json))
        #expect(notices.map(\.id) == [3, 2], "the recap row has its own card, so only reactions and friend rows are listed")
        #expect(notices.first?.kind == .reaction)
        #expect(notices.first?.person == maya, "a reaction names who sent it")
        #expect(notices.first?.stamp == "🔥")
        #expect(notices.first?.songTitle == "Saturn" && notices.first?.songArtist == "SZA")
        #expect(notices.first?.seen == false)
        #expect(notices.last?.kind == .friendRequest)
        #expect(notices.last?.person == sam, "a friend row names the person in actor_id")
        #expect(notices.last?.seen == true)
        #expect(InboxNotices.unseen(notices) == [3])
        #expect(InboxNotices.people(notices) == [maya, sam], "each person's profile is read once")
    }

    @Test func brokenRowsAreSkipped() throws {
        let json = """
        [{"id":5,"kind":"reaction","created_at":"2026-12-15T09:00:00Z","seen_at":null,"message":null},
         {"id":6,"kind":"reaction","created_at":"2026-12-15T09:00:00Z","seen_at":null,
          "message":{"sender":"\(maya)","reaction":null,"song_title":"Saturn","song_artist":"SZA"}},
         {"id":7,"kind":"friend_accept","created_at":"2026-12-15T09:00:00Z","seen_at":null,"message":null},
         {"id":8,"kind":"something_new","created_at":"2026-12-15T09:00:00Z","seen_at":null,"actor_id":"\(sam)"},
         {"id":9,"kind":"friend_accept","created_at":"not a date","seen_at":null,"actor_id":"\(sam)"},
         {"id":10,"kind":"friend_accept","created_at":"2026-12-15T09:00:00Z","seen_at":null,"actor_id":"\(sam)"}]
        """
        let notices = InboxNotices.notices(from: try rows(json))
        #expect(notices.map(\.id) == [10], "a reaction whose message is gone (blocked), a row with no person, a kind this build does not know and a bad date are skipped, never a crash")
        #expect(notices.first?.kind == .friendAccept)
    }

    @Test func daysAndAges() {
        let at = { (ago: TimeInterval) in self.now.addingTimeInterval(-ago) }
        let notices = [
            InboxNotice(id: 1, kind: .reaction, person: maya, at: at(30), seen: false, stamp: "🔥", songTitle: "A", songArtist: "B"),
            InboxNotice(id: 2, kind: .friendRequest, person: sam, at: at(3 * 3600), seen: false),
            InboxNotice(id: 3, kind: .friendAccept, person: sam, at: at(3 * 86400), seen: true),
            InboxNotice(id: 4, kind: .friendAccept, person: maya, at: at(30 * 86400), seen: true),
        ]
        let days = InboxNotices.days(notices, now: now, calendar: utc)
        #expect(days.map(\.title) == ["Today", "This week", "Earlier"])
        #expect(days.map { $0.notices.map(\.id) } == [[1, 2], [3], [4]])
        #expect(InboxNotices.age(at(30), now: now, calendar: utc) == "now")
        #expect(InboxNotices.age(at(5 * 60), now: now, calendar: utc) == "5m")
        #expect(InboxNotices.age(at(3 * 3600), now: now, calendar: utc) == "3h")
        #expect(InboxNotices.age(at(3 * 86400), now: now, calendar: utc) == "Sat")
        #expect(InboxNotices.age(at(30 * 86400), now: now, calendar: utc) == "Nov 15")
        #expect(InboxNotices.age(at(-600), now: now, calendar: utc) == "now", "a server clock a little ahead still says now")
    }

    @Test func friendLines() {
        #expect(InboxNotices.verb(.friendRequest) == "sent you a friend request")
        #expect(InboxNotices.verb(.friendAccept) == "accepted your friend request")
        #expect(InboxNotices.verb(.reaction) == "reacted to your listen")
    }
}
