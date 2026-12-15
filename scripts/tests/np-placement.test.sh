#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
np=$app/Views/NowPlaying
failed=0
body=$(cat $np/NowPlayingView*.swift)
if print -r -- "$body" | grep -q 'paneBottom = NowPlayingPlacement.paneBottom(barRowTop:' \
  && print -r -- "$body" | grep -q 'frame(maxHeight: paneBottom, alignment: .top)'; then
  print "ok   the queue, lyrics and comments overlay ends where the measured scrubber leaves room"
else
  print "FAIL the queue overlay's bottom is a fixed number while the waveform moves with the comments layout: measure the scrubber row (paneBottom = NowPlayingPlacement.paneBottom(barRowTop:)) and end the overlay there (frame(maxHeight: paneBottom, alignment: .top))"
  failed=1
fi
if grep -q 'queueCut' $np/NowPlayingView*.swift Backroom/Core/Shared/Design.swift; then
  print "FAIL the fixed queue cut (queueCut) is gone: the overlay ends at the measured scrubber"
  failed=1
fi
fixed=$(grep -nE '\.frame\(height: (collapsed \? 413 : 264|Design\.Lyrics\.lyricsSlotHeight)' $np/QueueListView.swift Backroom/Views/Lyrics/LyricsPane.swift)
if [[ -n $fixed ]]; then
  print "FAIL the queue, history and lyrics lists keep a fixed height, so they run into the waveform when it moves up; cap them with maxHeight so they end above it:"
  print -r -- "$fixed"
  failed=1
else
  print "ok   the queue, history and lyrics lists shrink to the room above the scrubber"
fi
pane=$(awk '/^struct SongCommentsPane/ {on=1} on {print} on && /^}/ {exit}' $np/SongCommentsViews.swift)
if print -r -- "$pane" | grep -qE '\.frame\(height: (Self\.height|Design\.NowPlaying\.commentsPaneHeight)'; then
  print "FAIL the comments pane is a fixed height, so on a shorter room its bottom and the add-comment bar are cut off above the waveform; let it fill only the room above the scrubber (maxHeight)"
  failed=1
else
  print "ok   the comments pane and its add-comment bar end above the scrubber"
fi
exit $failed
