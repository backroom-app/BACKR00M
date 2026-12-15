import Foundation
import Testing
@testable import BackroomCore

struct PlainTransportIconTests {
    @Test func transportIconsAreNeverHandDrawn() {
        for name in ["play.fill", "pause.fill", "forward.fill", "backward.fill", "play.circle", "forward.end.fill", "backward.end.fill"] {
            #expect(!HandIconSize.drawsHand(name, at: 11), "\(name) is the plain SF Symbol at any size (owner: play, back and forward are not scribbled)")
        }
    }

    @Test func otherIconsFollowTheSizeRule() {
        #expect(HandIconSize.drawsHand("star", at: 17), "a body-size icon stays hand-drawn")
        #expect(HandIconSize.drawsHand("playlist", at: 17), "a name that only starts like play stays hand-drawn")
        #expect(!HandIconSize.drawsHand("star", at: Design.NowPlaying.transportSkipFont), "a big icon is still plain")
    }
}
