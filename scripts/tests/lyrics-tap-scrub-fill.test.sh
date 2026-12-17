#!/bin/zsh
cd "${0:A:h}/../.."
pane=Backroom/Views/Lyrics/LyricsPane.swift
look=Backroom/Core/Lyrics/LyricLook.swift
fail=0
has() { grep -qF -- "$2" $1 || { print -r -- "FAIL $3"; fail=1 } }
lacks() { grep -qF -- "$2" $1 && { print -r -- "FAIL $3"; fail=1 } }

lacks $pane 'anchoredTip(index == firstMeaning ? LyricMeaningTip() : nil)' "every lyric line carries a popover tip anchor, whose UIKit source view takes the line's taps (phone log: taps hit PopoverSourceView, no lyrics tap)"
has $pane '.overlay(alignment: .bottom) { meaningTipAnchor(index == firstMeaning) }' "only the first line with a meaning holds the meaning tip's anchor"
has $pane '.frame(height: Design.Lyrics.lyricsTipAnchorHeight)' "the meaning tip's anchor is a thin strip under the line, not the whole line"
has $pane '.anchoredTip(LyricMeaningTip()).allowsHitTesting(false)' "the meaning tip's anchor never takes a touch"

has $look 'static func jumped(from old: TimeInterval, to new: TimeInterval, after elapsed: TimeInterval, playing: Bool) -> Bool' "Core tells a jump of the clock (scrub, seek) from playback running on"
has $pane 'let jump = LyricLook.jumped(from: lyricNow, to: now, after: clock.stampedAt.timeIntervalSince(lyricStamp), playing: playing)' "the lyrics follow the clock knowing when it jumped"
has $pane 'still.disablesAnimations = true' "after a jump the lines take their new look at once, with no spring or cascade"
has $pane 'guard !jumped else { proxy.scrollTo(index, anchor: .center); return }' "after a jump the lyrics move to the new line at once, no scroll animation"
has $pane 'private func breakDots(_ progress: Double?) -> some View' "the break dots keep their place while not shown, so the lines never move when the time crosses a break"
lacks $pane 'if let gap = breaks.first(where: { $0.before == index }),' "the break dots row is put in and taken out as the time moves, shifting every line"

has $look 'static func restingFill(_ fill: Double, edges: [Double]) -> Double' "Core moves a paused fill to the nearest gap between letters"
has $pane 'LyricLook.restingFill(fill, edges:' "the fill renderer rests a paused fill between letters"
has $pane '.onReceive(MusicBackend.shared.player.$isPlaying) { playing = $0 }' "the lyrics know when the song is paused"
has $pane 'at: timeline.date, playing: playing))' "a paused song's fill stays at the paused time, not a tick ahead"

exit $fail
