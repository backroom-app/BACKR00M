import Foundation
import Testing
@testable import BackroomCore

struct ListeningRowTests {
    let samples = ["sample A", "sample B"]

    @Test func signedInWithNoFriendPlayingShowsNoSamplesOutsideDebug() {
        #expect(ListeningRow.notes(live: [], signedIn: true, samplesForSignedIn: false, samples: samples).isEmpty, "a signed-in user with no friend playing sees an empty row, never made-up friends")
        #expect(ListeningRow.notes(live: nil, signedIn: true, samplesForSignedIn: false, samples: samples).isEmpty, "a signed-in user whose friends could not be read sees an empty row, never made-up friends")
    }

    @Test func friendsPlayingAreShown() {
        #expect(ListeningRow.notes(live: ["Maya"], signedIn: true, samplesForSignedIn: false, samples: samples) == ["Maya"], "real friends playing fill the row")
        #expect(ListeningRow.notes(live: ["Maya"], signedIn: true, samplesForSignedIn: true, samples: samples) == ["Maya"], "Debug shows real friends too when any are playing")
    }

    @Test func debugKeepsSamplesForSignedInUsers() {
        #expect(ListeningRow.notes(live: [], signedIn: true, samplesForSignedIn: true, samples: samples) == samples, "Debug keeps the sample row the owner asked for (Dec 12)")
    }

    @Test func signedOutSeesSamples() {
        #expect(ListeningRow.notes(live: ["Maya"], signedIn: false, samplesForSignedIn: false, samples: samples) == samples, "signed out, the row shows the samples")
    }
}
