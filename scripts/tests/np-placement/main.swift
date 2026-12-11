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

exit(failed ? 1 : 0)
