import Foundation
import Testing
@testable import BackroomCore

struct AlbumDockMorphTests {
    private func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.0001 }

    @Test func morph() {
        let pill = CGSize(width: 160, height: 48)
        let circle = CGSize(width: 44, height: 44)
        #expect(AlbumDockPath.glass(from: pill, to: circle, progress: 0) == pill, "on the wheel the Edit glass is the pill")
        #expect(AlbumDockPath.glass(from: pill, to: circle, progress: 1) == circle, "docked, the glass is the top-bar circle")
        let half = AlbumDockPath.glass(from: pill, to: circle, progress: 0.5)
        #expect(near(half.width, 102) && near(half.height, 46), "halfway the glass is halfway between pill and circle")
        var last = pill.width
        var shrinks = true
        for step in 1...20 {
            let width = AlbumDockPath.glass(from: pill, to: circle, progress: CGFloat(step) / 20).width
            if width > last { shrinks = false }
            last = width
        }
        #expect(shrinks, "the glass shrinks smoothly the whole way, never jumping")
        let overshoot = AlbumDockPath.glass(from: pill, to: circle, progress: 1.3)
        #expect(overshoot.width >= circle.width && overshoot.height >= circle.height, "a spring overshoot never shrinks the glass below the circle")
        let back = AlbumDockPath.glass(from: pill, to: circle, progress: -0.2)
        #expect(back.width <= pill.width, "a spring overshoot on the way back never grows the pill past its size")

        #expect(near(AlbumDockPath.labelShare(0), 1), "on the wheel the pill's text is fully there")
        #expect(near(AlbumDockPath.labelShare(1), 0), "docked, only the glyph is left")
        #expect(AlbumDockPath.labelShare(0.3) < 1 && AlbumDockPath.labelShare(0.3) > 0, "the text fades while the glass shrinks")
        #expect(near(AlbumDockPath.labelShare(-0.2), 1) && near(AlbumDockPath.labelShare(1.2), 0), "overshoot keeps the text share between none and all")
    }
}
