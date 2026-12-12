import Foundation
import Testing
@testable import BackroomCore

struct ToastTextTests {
    @Test func cancelledIsNoNotice() {
        #expect(!ToastText.shows("cancelled"), "a request stopped on purpose is not an error (owner, Dec 12)")
        #expect(!ToastText.shows("Cancelled"), "any letter case")
        #expect(!ToastText.shows(" canceled. "), "American spelling, spaces and a full stop")
        #expect(!ToastText.shows(URLError(.cancelled).localizedDescription), "the text URLSession gives a cancelled request")
        #expect(!ToastText.shows(CancellationError().localizedDescription), "the text a cancelled task gives")
        #expect(!ToastText.shows("  "), "an empty notice")
    }

    @Test func realNoticesShow() {
        #expect(ToastText.shows("No streaming source for 3 songs. Tap to open Modules."))
        #expect(ToastText.shows("The download was cancelled because the phone is full."), "a sentence that only mentions cancelling still shows")
    }
}
