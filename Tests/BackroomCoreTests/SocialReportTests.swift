import Foundation
import Testing
@testable import BackroomCore

struct SocialReportTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func doubleTapIsOneReport() {
        let first = SocialReport(person: "maya", subject: "note:Saturn", reason: .spam, at: now)
        let again = SocialReport(person: "maya", subject: "note:Saturn", reason: .harassment, at: now.addingTimeInterval(1))
        let list = SocialReports.adding(again, to: SocialReports.adding(first, to: []))
        #expect(list.count == 1, "reporting the same thing twice files one report (the id is the key)")
        #expect(list.first?.reason == .spam, "the first report is kept")
        let other = SocialReport(person: "maya", subject: "chat", reason: .other, at: now)
        #expect(SocialReports.adding(other, to: list).count == 2, "another thing of the same person is its own report")
    }

    @Test func reportedPeopleAreHidden() {
        let list = [SocialReport(person: "maya", subject: "chat", reason: .spam, at: now)]
        #expect(SocialReports.hides(person: "maya", in: list))
        #expect(!SocialReports.hides(person: "sam", in: list))
    }

    @Test func queueUntilSent() {
        let a = SocialReport(person: "maya", subject: "chat", reason: .spam, at: now)
        let b = SocialReport(person: "sam", subject: "chat", reason: .other, at: now)
        let marked = SocialReports.marking(sent: [a.id], in: [a, b])
        #expect(SocialReports.unsent(marked).map(\.id) == [b.id])
        #expect(SocialReport.Reason.allCases.count < 5, "few enough reasons for one menu")
    }

    let account = "6F9619FF-8B86-D011-B42D-00CF4FC964FF"

    @Test func onlyAccountsAreSent() {
        let sample = SocialReport(person: "maya", subject: "profile", reason: .spam, at: now)
        #expect(SocialReports.call(for: sample) == nil, "sample people have no account, so nothing is sent for them")
        let real = SocialReport(person: account, subject: "profile", reason: .harassment, at: now)
        let call = SocialReports.call(for: real)
        #expect(call?.person == account)
        #expect(call?.reason == "harassment", "the server takes the reason's own name")
        #expect(call?.title == nil && call?.artist == nil, "a profile report names no song")
    }

    @Test func noteReportKeepsItsSong() {
        let note = SocialReport(person: account, subject: "note:Saturn - SZA", reason: .spam, at: now,
                                title: "Saturn", artist: "SZA")
        let call = SocialReports.call(for: note)
        #expect(call?.title == "Saturn")
        #expect(call?.artist == "SZA")
        let half = SocialReport(person: account, subject: "note:x", reason: .spam, at: now, title: "Saturn", artist: " ")
        #expect(SocialReports.call(for: half)?.title == nil, "a song without its artist is sent as a report about the person")
        #expect(SocialReports.call(for: half)?.artist == nil)
        let long = SocialReport(person: account, subject: "note:long", reason: .spam, at: now,
                                title: String(repeating: "é", count: 400), artist: "SZA")
        #expect(SocialReports.call(for: long)?.title?.count == SocialReports.songTextLimit, "titles fit the server's 300 letters")
        let accents = SocialReport(person: account, subject: "note:accents", reason: .spam, at: now,
                                   title: String(repeating: "e\u{301}", count: 400), artist: "SZA")
        #expect(SocialReports.call(for: accents)?.title?.unicodeScalars.count == SocialReports.songTextLimit,
                "the server counts code points, so a title with combining accents is cut by them")
    }

    @Test func keyIsStableAndShort() {
        let a = SocialReport(person: account, subject: "note:" + String(repeating: "a", count: 500), reason: .spam, at: now)
        let again = SocialReport(person: account, subject: "note:" + String(repeating: "a", count: 500), reason: .other, at: now)
        let b = SocialReport(person: account, subject: "profile", reason: .spam, at: now)
        let key = SocialReports.call(for: a)?.key ?? ""
        #expect(key.count == 64, "the key fits the server's 200 letters, however long the song")
        #expect(key == SocialReports.call(for: again)?.key, "a retry of the same report sends the same key, so the server keeps it once")
        #expect(key != SocialReports.call(for: b)?.key)
    }

    @Test func reportsSavedBeforeSongsStillRead() throws {
        let old = #"[{"id":"maya|profile","person":"maya","subject":"profile","reason":"spam","at":0,"sent":false}]"#
        let list = try JSONDecoder().decode([SocialReport].self, from: Data(old.utf8))
        #expect(list.first?.title == nil)
        #expect(list.first?.reason == .spam)
    }

    @Test func sendKeysOnce() {
        var keys = SentKeys()
        let first = keys.first("draft-1")
        let again = keys.first("draft-1")
        let other = keys.first("draft-2")
        #expect(first)
        #expect(!again, "a second send with the same key is dropped")
        #expect(other)
    }
}
