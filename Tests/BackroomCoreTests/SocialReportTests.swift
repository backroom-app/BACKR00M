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
