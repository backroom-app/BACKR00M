import Foundation
import Testing
@testable import BackroomCore

struct ClipReleaseTests {
    private typealias Link = ClipRelease<String>.Link

    private let row: [Link] = [
        Link(id: "host", clips: false, isCell: false),
        Link(id: "content", clips: true, isCell: false),
        Link(id: "cell", clips: true, isCell: true),
        Link(id: "list", clips: true, isCell: false),
    ]

    @Test func onlyViewsThatClipUpToTheCell() {
        var release = ClipRelease<String>()
        #expect(release.release(up: row) == ["content", "cell"], "the swell shows past the views that clip it, never past the list itself")
        #expect(release.release(up: [Link(id: "screen", clips: true, isCell: false)]) == [], "outside a list cell nothing is touched")
    }

    @Test func aRowThatLeavesPutsTheClippingBack() {
        var release = ClipRelease<String>()
        _ = release.release(up: row)
        #expect(release.restore() == ["content", "cell"], "a cell reused for a boxed row gets its clipping back, or its rounded corners turn square (review P4)")
        #expect(release.restore() == [], "put back once")
    }

    @Test func clippingTurnedBackOnIsReleasedAgainAndPutBackOnce() {
        var release = ClipRelease<String>()
        _ = release.release(up: row)
        let again = [Link(id: "content", clips: false, isCell: false), Link(id: "cell", clips: true, isCell: true)]
        #expect(release.release(up: again) == ["cell"], "the list clipped the cell again: let the swell show again")
        #expect(release.restore() == ["content", "cell"], "each view is put back once")
    }
}
