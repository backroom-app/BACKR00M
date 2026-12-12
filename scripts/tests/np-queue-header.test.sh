#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
np=$app/Views/NowPlaying
failed=0
zsh scripts/tests/np-placement.test.sh || failed=1
view=$(cat $np/NowPlayingView.swift)
if print -r -- "$view" | grep -qE 'offset\(x: showQueue \? -?[0-9]'; then
  print "FAIL the art flies into the lyrics/queue header by a fixed offset, so it misses the header when the comments layout lifts it or the phone is wider: use NowPlayingPlacement.queueArtShift(artRest:)"
  failed=1
elif print -r -- "$view" | grep -q 'NowPlayingPlacement.queueArtShift(artRest: artRest)' \
  && print -r -- "$view" | grep -q 'frame(in: .named(Self.space)) } action: { artRest = $0 }'; then
  print "ok   the art flies onto the header slot from its measured resting place"
else
  print "FAIL measure the art's resting frame (artRest, in Now Playing's space) and fly it by NowPlayingPlacement.queueArtShift(artRest: artRest)"
  failed=1
fi
header=$(awk '/--- header: art/ { inside = 1 } inside { print } inside && /Spacer\(minLength: 0\)/ { exit }' $np/QueueListView.swift)
if print -r -- "$header" | grep -q 'truncationMode(.tail)'; then
  print "FAIL the lyrics/queue header cuts long titles with \"...\": names fade out at the edge (TileLabel)"
  failed=1
fi
if [[ $(print -r -- "$header" | grep -c 'TileLabel(') -lt 2 ]]; then
  print "FAIL the lyrics/queue header's title and artist are TileLabels (long names fade out at the edge)"
  failed=1
fi
if print -r -- "$header" | grep -qE '\.offset\(y: [0-9]'; then
  print "FAIL the header's title and artist sit lower than the art: they are centered on it, no extra offset"
  failed=1
fi
if print -r -- "$header" | grep -A4 'TileLabel(text: artists' | grep -q 'TapMenuButton(children:'; then
  print "ok   tapping the artist in the lyrics/queue header opens the artist menu"
else
  print "FAIL tapping the artist name with lyrics or the queue open opens nothing: lay the artist menu (TapMenuButton(children: menuNavRows)) over the header's artist, like the main screen's"
  failed=1
fi
[[ $failed -eq 0 ]] && print "np-queue-header: ok"
exit $failed
