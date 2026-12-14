import Foundation
import Testing
@testable import BackroomCore

struct PastRecapsSyncTests {
    private func recap(_ id: String, _ day: Double, album: String = "A") -> PastRecap {
        PastRecap(id: id, readyAt: Date(timeIntervalSince1970: day * 86_400), album: album, artist: "B", plays: 1, time: "1m")
    }

    @Test func mergesByIDNewestFirst() {
        let merged = PastRecaps.merged([recap("w2", 14), recap("w1", 7)], [recap("w3", 21), recap("w1", 7, album: "cloud")])
        #expect(merged.map(\.id) == ["w3", "w2", "w1"], "one row per id, newest first")
        #expect(merged.last?.album == "A", "the phone's copy wins when both have the id")
    }

    @Test func signedOutKeepsThePhoneList() {
        #expect(PastRecaps.merged([recap("w1", 7)], []).map(\.id) == ["w1"], "nothing from the cloud leaves the phone list as it is")
        #expect(PastRecaps.merged([], [recap("w1", 7)]).map(\.id) == ["w1"], "a fresh phone gets the cloud's recaps")
    }

    @Test func sameDayOrderIsStable() {
        #expect(PastRecaps.merged([recap("a", 7)], [recap("b", 7)]).map(\.id) == ["b", "a"], "two recaps ready at once keep one order")
    }

    @Test func unsentIsWhatTheCloudLacks() {
        let unsent = PastRecaps.unsent([recap("w2", 14), recap("w1", 7)], remote: [recap("w1", 7)])
        #expect(unsent.map(\.id) == ["w2"], "only recaps the cloud does not have go up")
        #expect(PastRecaps.unsent([recap("w1", 7)], remote: [recap("w1", 7)]).isEmpty, "nothing goes up twice")
    }
}
