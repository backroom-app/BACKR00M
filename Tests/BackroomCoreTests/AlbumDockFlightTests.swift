import Foundation
import Testing
@testable import BackroomCore

struct AlbumDockFlightTests {
    @Test func flight() {
        let dock = CGRect(x: 300, y: 40, width: 44, height: 44)
        #expect(AlbumDockPath.start(CGPoint(x: 100, y: 300), dock: dock) == CGPoint(x: 100, y: 300), "a wheel button below the top bar starts from where it is")
        #expect(AlbumDockPath.start(CGPoint(x: 100, y: -200), dock: dock) == CGPoint(x: 100, y: 62), "a wheel button scrolled above the top bar starts level with its dock, never above it")

        let from = CGPoint(x: 100, y: 300)
        let to = CGPoint(x: 322, y: 62)
        #expect(AlbumDockPath.point(from: from, to: to, progress: 0) == from, "at rest on the wheel the button sits on the wheel")
        #expect(AlbumDockPath.point(from: from, to: to, progress: 1) == to, "docked, the button sits on its top-bar spot")
        #expect(AlbumDockPath.point(from: from, to: to, progress: 0.5) == CGPoint(x: 211, y: 181), "halfway is halfway")

        let scrolled = CGPoint(x: 100, y: 340)
        for p in [0.0, 0.25, 0.5, 0.75] {
            let moved = AlbumDockPath.point(from: scrolled, to: to, progress: p).y - AlbumDockPath.point(from: from, to: to, progress: p).y
            #expect(abs(moved - 40 * (1 - p)) < 0.0001, "mid-flight the button follows the wheel as the page scrolls (p=\(p))")
        }
    }
}
