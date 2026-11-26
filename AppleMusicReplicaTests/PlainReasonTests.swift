import XCTest
@testable import Backroom

final class PlainReasonTests: XCTestCase {
    func testNoConnectionSaysYoureOffline() {
        XCTAssertEqual(PlainReason.playFailure(URLError(.notConnectedToInternet), provider: "Tidal", online: nil),
                       "You're offline.")
    }

    func testAnyFailureWhileThePhoneIsOfflineSaysYoureOffline() {
        XCTAssertEqual(PlainReason.playFailure(URLError(.badServerResponse), provider: "Tidal", online: false),
                       "You're offline.")
    }

    func testAFailingSourceIsNamedWithAPlainReason() {
        XCTAssertEqual(PlainReason.playFailure(URLError(.timedOut), provider: "Tidal", online: true),
                       "Tidal isn't working right now. It took too long to answer.")
        XCTAssertEqual(PlainReason.playFailure(URLError(.badServerResponse), provider: "Tidal", online: true),
                       "Tidal isn't working right now. It sent back an error.")
    }

    func testAnUnknownErrorNeverShowsDeveloperText() {
        let error = NSError(domain: "JSContext", code: 7, userInfo: [NSLocalizedDescriptionKey: "TypeError: undefined is not an object"])
        XCTAssertEqual(PlainReason.playFailure(error, provider: "Tidal", online: true),
                       "Tidal isn't working right now. Something went wrong while loading the song.")
    }

    func testADeletedSongSaysSoWithoutASource() {
        XCTAssertEqual(PlainReason.playFailure(PlaybackCoordinator.PlaybackError(reason: "Audio file was deleted."),
                                               provider: nil, online: true),
                       "Audio file was deleted.")
    }
}
