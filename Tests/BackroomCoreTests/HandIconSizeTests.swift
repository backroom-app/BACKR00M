import Foundation
import Testing
@testable import BackroomCore

struct HandIconSizeTests {
    @Test func bigIconsArePlain() {
        #expect(HandIconSize.plainFrom == Design.NowPlaying.transportSkipFont, "the threshold is the smallest Now Playing transport icon")
        #expect(!HandIconSize.drawsHand(at: Design.NowPlaying.transportSkipFont), "at the threshold the icon is the plain SF Symbol")
        #expect(!HandIconSize.drawsHand(at: Design.NowPlaying.transportPauseFont), "above it too")
        #expect(HandIconSize.drawsHand(at: Design.NowPlaying.transportSkipFont - 0.1), "just below it the icon stays hand-drawn")
        #expect(HandIconSize.drawsHand(at: 17), "body-size icons stay hand-drawn")
    }
}
