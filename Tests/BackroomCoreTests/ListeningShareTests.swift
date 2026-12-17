import Foundation
import Testing
@testable import BackroomCore

struct ListeningShareTests {
    @Test func privateUntilTurnedOn() {
        #expect(!ListeningShare.onByDefault, "listening is never published unless you turn sharing on")
        #expect(!ListeningShare.sends(sharing: false, ghost: false, signedIn: true, title: "Saturn", artist: "SZA"))
        #expect(ListeningShare.sends(sharing: true, ghost: false, signedIn: true, title: "Saturn", artist: "SZA"))
    }

    @Test func ghostAndMissingFactsSendNothing() {
        #expect(!ListeningShare.sends(sharing: true, ghost: true, signedIn: true, title: "Saturn", artist: "SZA"), "ghost mode hides it")
        #expect(!ListeningShare.sends(sharing: true, ghost: false, signedIn: false, title: "Saturn", artist: "SZA"))
        #expect(!ListeningShare.sends(sharing: true, ghost: false, signedIn: true, title: "", artist: "SZA"))
        #expect(!ListeningShare.sends(sharing: true, ghost: false, signedIn: true, title: "Saturn", artist: ""))
    }
}
