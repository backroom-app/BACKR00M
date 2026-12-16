import Foundation
import Testing
@testable import BackroomCore

struct GlassRimSizeTests {

    @Test func rowThumbnailGetsAHairlineAtMost() {
        for base in [Design.Shared.pictureGlassRim, Design.Shared.pictureGlassRimWide] {
            let rim = Picture.rim(Design.Card.rowArt, base: base)
            #expect(rim > 0 && rim <= Design.Shared.pictureGlassRimHairline, "a \(Design.Card.rowArt) pt row thumbnail's rim is \(rim) pt from a \(base) pt rim; owner, Dec 16: far too thick for its size")
        }
    }

    @Test func tinyArtHasNoRim() {
        #expect(Picture.rim(Design.Card.chipArt, base: Design.Shared.pictureGlassRim) == 0, "a \(Design.Card.chipArt) pt chip picture gets no glass rim")
        #expect(Picture.rim(Design.Shared.pictureGlassRimFrom, base: Design.Shared.pictureGlassRim) > 0, "from \(Design.Shared.pictureGlassRimFrom) pt up a picture has a rim")
    }

    @Test func rimGrowsWithTheArtUpToItsWidth() {
        let base = Design.Shared.pictureGlassRim
        #expect(near(Picture.rim(88, base: base), Picture.rim(44, base: base) * 2, within: 0.001), "the rim is a share of the picture's side")
        #expect(near(Picture.rim(Design.Shared.albumHeaderArtSide, base: base), base, within: 0.001), "big art keeps the full rim")
        #expect(Picture.rim(1000, base: base) <= base, "the rim never grows past its width")
    }
}
