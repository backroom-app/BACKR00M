import Foundation
import Testing
@testable import BackroomCore

struct PlainReasonTests {
    struct Said: PlainSaid, LocalizedError {
        let errorDescription: String?
    }

    struct Other: LocalizedError {
        var errorDescription: String? { "socket 54 reset by peer" }
    }

    @Test func aCancelledRequestGivesNoNotice() {
        #expect(PlainReason.playFailure(CancellationError(), provider: "YouTube Music", online: true) == nil,
                "a skipped song's stopped request shows nothing (review c, rootcause-7)")
        #expect(PlainReason.playFailure(URLError(.cancelled), provider: nil, online: false) == nil, "not even while offline")
    }

    @Test func offlineSaysSo() {
        #expect(PlainReason.playFailure(URLError(.timedOut), provider: "YouTube Music", online: false) == "You're offline.")
        #expect(PlainReason.playFailure(URLError(.notConnectedToInternet), provider: "YouTube Music", online: nil) == "You're offline.",
                "an offline error says so when the network state is unknown")
        #expect(PlainReason.isOffline(URLError(.dataNotAllowed)) && !PlainReason.isOffline(URLError(.timedOut)))
    }

    @Test func aSourceFailureNamesTheSourceAndWhy() {
        #expect(PlainReason.playFailure(URLError(.timedOut), provider: "YouTube Music", online: true)
                == "YouTube Music isn't working right now. It took too long to answer.")
        #expect(PlainReason.playFailure(URLError(.cannotFindHost), provider: nil, online: true) == "It can't be reached.", "a song with no source says only why")
        #expect(PlainReason.playFailure(URLError(.badURL), provider: nil, online: true) == "The connection failed.")
    }

    @Test func onlyWordsMeantForTheListenerAreShown() {
        #expect(PlainReason.playFailure(Said(errorDescription: "Audio file was deleted."), provider: nil, online: true) == "Audio file was deleted.")
        #expect(PlainReason.playFailure(Said(errorDescription: " "), provider: nil, online: true) == "Something went wrong while loading the song.",
                "a marked error with no words falls back")
        #expect(PlainReason.playFailure(Other(), provider: nil, online: true) == "Something went wrong while loading the song.",
                "another error's own words never reach the listener")
    }

    @Test func anUnknownNetworkStateIsNotTakenForOffline() {
        #expect(PlainReason.playFailure(URLError(.timedOut), provider: "YouTube Music", online: nil)
                == "YouTube Music isn't working right now. It took too long to answer.",
                "before the network state is known, a failure that is not an offline error says why it failed, never You're offline (review M6, p1)")
        #expect(PlainReason.playFailure(Said(errorDescription: "Audio file was deleted."), provider: nil, online: nil) == "Audio file was deleted.")
    }

    @Test func eachOfflineErrorSaysOffline() {
        for code in [URLError.Code.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .internationalRoamingOff] {
            #expect(PlainReason.playFailure(URLError(code), provider: "YouTube Music", online: true) == "You're offline.",
                    "\(code.rawValue) means the phone is offline, even while the network looked up (review M6)")
        }
    }

    @Test func eachErrorCodeGetsItsOwnWords() {
        let groups: [(codes: [URLError.Code], words: Notice)] = [
            ([.timedOut], "It took too long to answer."),
            ([.cannotFindHost, .cannotConnectToHost, .dnsLookupFailed], "It can't be reached."),
            ([.badServerResponse, .resourceUnavailable, .fileDoesNotExist], "It sent back an error."),
            ([.userAuthenticationRequired], "It needs you to sign in again."),
            ([.badURL, .unsupportedURL, .cannotDecodeRawData], "The connection failed."),
        ]
        for group in groups {
            for code in group.codes {
                #expect(PlainReason.playFailure(URLError(code), provider: nil, online: true) == group.words,
                        "error \(code.rawValue) reads as its own group's words (review M6, p6 and p9)")
            }
        }
    }
}
