import Foundation

var failed = false

func check(_ ok: Bool, _ what: String) {
    print((ok ? "ok   " : "FAIL ") + what)
    if !ok { failed = true }
}

let commentsBarRowTop: CGFloat = 500.01
let commentsScrubberTop = commentsBarRowTop + Design.NowPlaying.progressBarTop
check(NowPlayingPlacement.paneBottom(barRowTop: commentsBarRowTop) <= commentsScrubberTop - Design.Space.m,
      "with comments on (taller waveform, lifted title) the lyrics and queue panes end 8 pt above the waveform's top")
let plainBarRowTop: CGFloat = 522.01
check(NowPlayingPlacement.paneBottom(barRowTop: plainBarRowTop) >= 530,
      "without comments the panes keep their traced 530 pt cutoff above the bar")
check(NowPlayingPlacement.paneBottom(barRowTop: commentsBarRowTop + Design.NowPlaying.commentsOpenDrop)
      > NowPlayingPlacement.paneBottom(barRowTop: commentsBarRowTop),
      "open comments get the room the dropped waveform leaves")

let headerRowCenterY = Design.NowPlaying.queueHeaderTop + Design.NowPlaying.queueHeaderArt / 2
let headerArtCenterX = Design.NowPlaying.queueHeaderSide + Design.NowPlaying.queueHeaderArt / 2
let side = Design.NowPlaying.artSlotSide
for (phone, width) in [("390", CGFloat(390)), ("402", CGFloat(402)), ("440", CGFloat(440))] {
    for (layout, artTop) in [("with comments", CGFloat(117.33)), ("without comments", CGFloat(126.33))] {
        let rest = CGRect(x: (width - side) / 2, y: artTop, width: side, height: side)
        let shift = NowPlayingPlacement.queueArtShift(artRest: rest)
        let landed = CGPoint(x: rest.midX + shift.width, y: rest.midY + shift.height)
        check(abs(landed.y - headerRowCenterY) < 0.01,
              "\(phone) pt phone \(layout): the small art's center lands on the header row's center (\(headerRowCenterY)), where the title, artist and buttons are centered (lands at \(landed.y))")
        check(abs(landed.x - headerArtCenterX) < 0.01,
              "\(phone) pt phone \(layout): the small art lands in the header's art slot (center x \(headerArtCenterX), lands at \(landed.x))")
    }
}
check(NowPlayingPlacement.queueArtShift(artRest: CGRect.zero) == CGSize.zero, "before the art is measured it stays put")

exit(failed ? 1 : 0)
