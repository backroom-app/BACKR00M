#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
np=$app/Views/NowPlaying
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
failed=0
if [[ -f $np/NowPlayingPlacement.swift ]] && swiftc -o "$tmpdir/np-placement" Backroom/Views/Shared/Design.swift $np/NowPlayingPlacement.swift scripts/tests/np-placement/main.swift 2>&1; then
  "$tmpdir/np-placement" || failed=1
else
  print "FAIL Now Playing's placement math (NowPlayingPlacement.swift) is missing or does not build"
  failed=1
fi
body=$(cat $np/NowPlayingView.swift)
if print -r -- "$body" | grep -q 'paneBottom = NowPlayingPlacement.paneBottom(barRowTop:' \
  && print -r -- "$body" | grep -q 'frame(maxHeight: paneBottom, alignment: .top)'; then
  print "ok   the queue, lyrics and comments overlay ends where the measured scrubber leaves room"
else
  print "FAIL the queue overlay's bottom is a fixed number while the waveform moves with the comments layout: measure the scrubber row (paneBottom = NowPlayingPlacement.paneBottom(barRowTop:)) and end the overlay there (frame(maxHeight: paneBottom, alignment: .top))"
  failed=1
fi
if grep -q 'queueCut' $np/NowPlayingView.swift Backroom/Views/Shared/Design.swift; then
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
exit $failed
