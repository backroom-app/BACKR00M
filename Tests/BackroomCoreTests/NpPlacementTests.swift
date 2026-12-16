import Foundation
import Testing
@testable import BackroomCore

struct NpPlacementTests {
    @Test func paneBottom() {
        let commentsBarRowTop: CGFloat = 500.01
        let commentsScrubberTop = commentsBarRowTop + Design.NowPlaying.progressBarTop
        #expect(NowPlayingPlacement.paneBottom(barRowTop: commentsBarRowTop) <= commentsScrubberTop - Design.Space.m,
                "with comments on (taller waveform, lifted title) the lyrics and queue panes end 8 pt above the waveform's top")
        let plainBarRowTop: CGFloat = 522.01
        #expect(NowPlayingPlacement.paneBottom(barRowTop: plainBarRowTop) >= 530,
                "without comments the panes keep their traced 530 pt cutoff above the bar")
        #expect(NowPlayingPlacement.paneBottom(barRowTop: commentsBarRowTop + Design.NowPlaying.commentsOpenDrop)
                > NowPlayingPlacement.paneBottom(barRowTop: commentsBarRowTop),
                "open comments get the room the dropped waveform leaves")
    }

    @Test func queueArtShift() {
        let headerRowCenterY = Design.NowPlaying.queueHeaderTop + Design.NowPlaying.queueHeaderArt / 2
        let headerArtCenterX = Design.NowPlaying.queueHeaderSide + Design.NowPlaying.queueHeaderArt / 2
        let side = Design.NowPlaying.artSlotSide
        for (phone, width) in [("390", CGFloat(390)), ("402", CGFloat(402)), ("440", CGFloat(440))] {
            for (layout, artTop) in [("with comments", CGFloat(117.33)), ("without comments", CGFloat(126.33))] {
                let rest = CGRect(x: (width - side) / 2, y: artTop, width: side, height: side)
                let shift = NowPlayingPlacement.queueArtShift(artRest: rest)
                let landed = CGPoint(x: rest.midX + shift.width, y: rest.midY + shift.height)
                #expect(abs(landed.y - headerRowCenterY) < 0.01,
                        "\(phone) pt phone \(layout): the small art's center lands on the header row's center (\(headerRowCenterY)), where the title, artist and buttons are centered (lands at \(landed.y))")
                #expect(abs(landed.x - headerArtCenterX) < 0.01,
                        "\(phone) pt phone \(layout): the small art lands in the header's art slot (center x \(headerArtCenterX), lands at \(landed.x))")
            }
        }
        #expect(NowPlayingPlacement.queueArtShift(artRest: CGRect.zero) == CGSize.zero, "before the art is measured it stays put")
    }

    @Test func queueArtLandsOnTheMeasuredHeaderSlot() {
        let side = Design.NowPlaying.artSlotSide
        let art = Design.NowPlaying.queueHeaderArt
        for (origin, inset) in [("screen top", CGFloat(0)), ("62 pt below a status bar", CGFloat(62)), ("a sheet 40 pt down", CGFloat(-40))] {
            let rest = CGRect(x: (402 - side) / 2, y: 126.33 + inset, width: side, height: side)
            let slot = CGRect(x: Design.NowPlaying.queueHeaderSide, y: Design.NowPlaying.queueHeaderTop + inset, width: art, height: art)
            let shift = NowPlayingPlacement.queueArtShift(artRest: rest, headerSlot: slot)
            #expect(abs(rest.midY + shift.height - slot.midY) < 0.01,
                    "measured from \(origin), the small art lands on the header slot's center y \(slot.midY), not \(rest.midY + shift.height)")
            #expect(abs(rest.midX + shift.width - slot.midX) < 0.01,
                    "measured from \(origin), the small art lands on the header slot's center x")
        }
        let lowered = CGRect(x: 32, y: 140, width: art, height: art)
        let rest = CGRect(x: 76.33, y: 126.33, width: side, height: side)
        #expect(abs(rest.midY + NowPlayingPlacement.queueArtShift(artRest: rest, headerSlot: lowered).height - lowered.midY) < 0.01,
                "wherever the header row really is, the art follows it")
        let folded = CGRect(x: 32, y: 79, width: art, height: 0)
        #expect(NowPlayingPlacement.queueArtShift(artRest: rest, headerSlot: folded) == NowPlayingPlacement.queueArtShift(artRest: rest),
                "a folded (zero height) header slot is not a target: the traced slot is used")
    }
}
