#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
pane=$app/Views/Lyrics/LyricsPane.swift
np=$app/Views/NowPlaying
failed=0
renderer=$(awk '/^private struct LyricFillRenderer/ {on=1} on {print} on && /^}/ {exit}' $pane)
if print -r -- "$renderer" | grep -q 'var displayPadding: EdgeInsets'; then
  print "ok   the fill renderer asks for room around the text, so the sung line's glow is not cut at the line's edges"
else
  print "FAIL the sung line's glow is cut off: LyricFillRenderer draws its shadow outside the text's bounds without a displayPadding, so SwiftUI clips it to the line"
  failed=1
fi
if print -r -- "$renderer" | grep -q 'private var halo: CGFloat { glow \* 2 }'; then
  print "ok   the lit words are clipped a whole halo out from the text, not at the glow's own radius"
else
  print "FAIL the lit words' clip ends one glow radius past the text, which cuts the shadow's soft edge: clip at the halo (glow * 2)"
  failed=1
fi
if grep -q 'lyricsSlotHeight' $pane Backroom/Core/Shared/Design.swift; then
  print "FAIL the lyrics stop at a fixed 338 pt (lyricsSlotHeight), so the bottom fade sits above the room the overlay gives them; fill down to the scrubber"
  failed=1
else
  print "ok   the lyrics fill the room down to the scrubber, so the bottom fade ends just above it"
fi
layout=$(cat $np/NowPlayingView+Layout.swift)
panes=$(cat $np/NowPlayingView+Panes.swift)
if print -r -- "$panes" | grep -q 'var lyricsOpen: Bool { showQueue && queueTab == .lyrics }' \
  && print -r -- "$layout" | grep -q '\.opacity(commentsOpen || lyricsOpen ? 0 : 1)' \
  && print -r -- "$layout" | grep -q '\.allowsHitTesting(!(commentsOpen || lyricsOpen))' \
  && print -r -- "$layout" | grep -q 'animation(.easeOut(duration: 0.2), value: commentsOpen || lyricsOpen)'; then
  print "ok   the volume row fades out while lyrics are open, the way it does for comments"
else
  print "FAIL the volume row stays while lyrics are open: hide it with the comments' fade (opacity, hit testing, easeOut 0.2)"
  failed=1
fi
if print -r -- "$layout" | grep -q 'lyricsOpen ? lyricsDrop : 0' \
  && print -r -- "$layout" | grep -q 'value: lyricsOpen)'; then
  print "ok   the scrubber and transport move down into the volume row's room while lyrics are open, so more lyrics show"
else
  print "FAIL hiding the volume row gives the lyrics no room: move the scrubber and transport down by the volume row (lyricsDrop) with the comments' spring"
  failed=1
fi
exit $failed
