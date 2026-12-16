import Foundation
import Testing
@testable import BackroomCore

struct DissolveTests {
    @Test func theArtAppearsFromThinAirLikeSearch() {
        #expect(Dissolve.look(hidden: true, reduceMotion: false) == .init(opacity: 0, scale: 1.25, blur: 24),
                "hidden: clear, a quarter bigger and blurred, the look Search opens from")
        #expect(Dissolve.look(hidden: false, reduceMotion: false) == .init(opacity: 1, scale: 1, blur: 0))
    }

    @Test func reduceMotionOnlyCrossFades() {
        #expect(Dissolve.look(hidden: true, reduceMotion: true) == .init(opacity: 0, scale: 1, blur: 0),
                "with Reduce Motion on nothing grows or blurs: the old art fades out and the new one in")
        #expect(Dissolve.look(hidden: false, reduceMotion: true) == .init(opacity: 1, scale: 1, blur: 0))
    }
}
