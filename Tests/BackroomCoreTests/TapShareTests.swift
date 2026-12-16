import Foundation
import Testing
@testable import BackroomCore

struct TapShareTests {
    let me = "0B9C2A6E-5D3F-4A1B-8C7D-1E2F3A4B5C6D"
    let them = "1A2B3C4D-5E6F-4A1B-8C7D-1E2F3A4B5C6D"

    private func asking() -> TapShare.Session {
        var session = TapShare.Session()
        session.distance(0.08)
        session.distance(0.06)
        return session
    }

    @Test func closenessNeedsTwoCloseReadings() {
        var session = TapShare.Session()
        session.distance(0.08)
        #expect(session.phase == .looking, "one reading is not enough; a phone passing by never asks")
        session.distance(0.5)
        session.distance(0.09)
        #expect(session.phase == .looking, "a far reading starts the count again")
        session.distance(0.1)
        #expect(session.phase == .asking, "within 10 cm twice in a row asks")
        var lost = TapShare.Session()
        lost.distance(nil)
        lost.distance(nil)
        #expect(lost.phase == .looking, "no distance is never close")
    }

    @Test func bluetoothFallbackUsesSignal() {
        var session = TapShare.Session()
        session.signal(-60)
        session.signal(-37)
        #expect(session.phase == .looking)
        session.signal(-35)
        #expect(session.phase == .asking, "phones without UWB count as close from -38 dBm, twice in a row")
        var odd = TapShare.Session()
        odd.signal(127)
        odd.signal(127)
        #expect(odd.phase == .looking, "CoreBluetooth's 127 means no reading, never close")
    }

    @Test func nothingIsSharedUntilBothAccept() {
        var session = asking()
        #expect(session.received(.accept, me: me).isEmpty, "their yes alone sends nothing")
        #expect(session.received(.profile(id: them), me: me).isEmpty)
        #expect(session.phase == .asking, "a profile pushed before my yes is ignored")
        #expect(session.accept(me: me) == [.accept, .profile(id: me.lowercased())], "both yeses: my profile goes once")
        #expect(session.accept(me: me).isEmpty, "a second tap sends nothing again")
        _ = session.received(.profile(id: them), me: me)
        #expect(session.phase == .shared(them.lowercased()))
    }

    @Test func myYesFirstWaitsForTheirs() {
        var session = asking()
        #expect(session.accept(me: me) == [.accept], "my yes alone sends only the yes")
        #expect(session.phase == .waiting)
        #expect(session.received(.accept, me: me) == [.profile(id: me.lowercased())])
        #expect(session.received(.accept, me: me).isEmpty, "the profile goes once")
    }

    @Test func noAskingBeforeClose() {
        var session = TapShare.Session()
        #expect(session.accept(me: me).isEmpty, "nothing can be accepted before the phones are close")
        #expect(session.received(.accept, me: me).isEmpty)
        #expect(!session.theirs, "a yes that arrives before closeness does not count")
    }

    @Test func eitherSideCanSayNo() {
        var session = asking()
        #expect(session.decline() == [.decline])
        #expect(session.decline().isEmpty, "a second Not Now sends nothing again")
        #expect(session.accept(me: me).isEmpty, "after no, nothing goes")
        var theirs = asking()
        _ = theirs.accept(me: me)
        _ = theirs.received(.decline, me: me)
        #expect(theirs.phase == .declined)
        #expect(theirs.received(.accept, me: me).isEmpty, "their no ends it for both")
    }

    @Test func badIDsNeverGoOrLand() {
        var session = asking()
        _ = session.received(.accept, me: "not an id")
        #expect(session.accept(me: "not an id") == [.accept], "a signed-out phone sends no profile")
        var other = asking()
        _ = other.accept(me: me)
        _ = other.received(.accept, me: me)
        _ = other.received(.profile(id: "<script>"), me: me)
        #expect(other.phase == .waiting, "only an account id lands")
    }

    @Test func messagesRoundTrip() throws {
        let all: [TapShare.Message] = [.hello(uwb: Data([1, 2])), .hello(uwb: nil), .accept, .decline, .profile(id: me)]
        for message in all {
            let back = try JSONDecoder().decode(TapShare.Message.self, from: JSONEncoder().encode(message))
            #expect(back == message)
        }
    }
}
