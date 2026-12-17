import Foundation
import Testing
@testable import BackroomCore

struct PlayShareTests {
    let played = Date(timeIntervalSince1970: 1_765_000_000)

    func calendar(_ zone: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: zone)!
        return calendar
    }

    func row(sharing: Bool = true, ghost: Bool = false, signedIn: Bool = true,
             title: String = "Hold On", artist: String = "Drake",
             seconds: TimeInterval? = 200, counted: Bool? = true, zone: String = "UTC") -> PlayShare.Row? {
        PlayShare.row(sharing: sharing, ghost: ghost, signedIn: signedIn, title: title, artist: artist,
                      secondsListened: seconds, counted: counted, playedAt: played, calendar: calendar(zone))
    }

    @Test func sharingOffSendsNothing() {
        #expect(row(sharing: false) == nil, "with Share What I'm Playing off, no play leaves the phone")
    }

    @Test func ghostOrSignedOutSendsNothing() {
        #expect(row(ghost: true) == nil, "ghost mode sends no plays")
        #expect(row(signedIn: false) == nil, "signed out, no play is sent")
    }

    @Test func onlyCountedPlaysAreSent() {
        #expect(row(counted: false) == nil, "a play under 10 seconds is not sent")
        #expect(row(counted: nil) == nil, "a play whose count is unknown is not sent")
        #expect(row(seconds: nil) == nil, "a play with no listened time is not sent")
        #expect(row(seconds: 0.4) == nil, "the server takes at least one second")
    }

    @Test func rowCarriesTheLocalHour() {
        #expect(row(zone: "UTC")?.localHour == 5, "the hour is the phone's own hour at the play")
        #expect(row(zone: "America/New_York")?.localHour == 0, "a play at midnight in New York counts as hour 0 for Night Owl")
    }

    @Test func rowFitsTheServerLimits() {
        let long = String(repeating: "a", count: 400)
        let shared = row(title: "  \(long)  ", artist: long, seconds: 200_000)
        #expect(shared?.title.count == 300, "titles are cut to the server's 300 letters")
        #expect(shared?.artist.count == 300, "artists are cut to the server's 300 letters")
        #expect(shared?.seconds == 86_400, "a play never counts more than a day")
        #expect(row(title: "   ") == nil, "a blank title is not sent")
        #expect(row(seconds: 199.6)?.seconds == 200, "seconds are rounded")
    }
}
