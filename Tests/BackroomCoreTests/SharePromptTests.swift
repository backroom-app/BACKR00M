import Foundation
import Testing
@testable import BackroomCore

struct SharePromptTests {
    @Test func asksOnTheSecondSocialOpenOnly() {
        #expect(!SharePrompt.asks(socialOpens: 1, sharing: false, asked: false, turnedOff: false), "the first open never asks")
        #expect(SharePrompt.asks(socialOpens: 2, sharing: false, asked: false, turnedOff: false), "the second open asks (owner, Dec 16)")
        #expect(!SharePrompt.asks(socialOpens: 3, sharing: false, asked: false, turnedOff: false), "later opens never ask")
    }

    @Test func neverAsksWhenItWouldNotHelp() {
        #expect(!SharePrompt.asks(socialOpens: 2, sharing: true, asked: false, turnedOff: false), "sharing already on")
        #expect(!SharePrompt.asks(socialOpens: 2, sharing: false, asked: true, turnedOff: false), "once only: Not Now is never asked again")
        #expect(!SharePrompt.asks(socialOpens: 2, sharing: false, asked: false, turnedOff: true),
                "someone who turned sharing off in Settings is never asked")
    }

    @Test func turnedOffMeansOnThenOff() {
        #expect(SharePrompt.turnedOff(was: true, now: false))
        #expect(!SharePrompt.turnedOff(was: false, now: true))
        #expect(!SharePrompt.turnedOff(was: false, now: false), "a switch that was never on was not turned off")
    }
}
