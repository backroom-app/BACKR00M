#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
np=$app/Views/NowPlaying
failed=0
zsh scripts/tests/np-placement.test.sh || failed=1
view=$(cat $np/NowPlayingView*.swift)
if print -r -- "$view" | grep -qE 'offset\(x: showQueue \? -?[0-9]'; then
  print "FAIL the art flies into the lyrics/queue header by a fixed offset, so it misses the header when the comments layout lifts it or the phone is wider: use NowPlayingPlacement.queueArtShift(artRest:)"
  failed=1
elif print -r -- "$view" | grep -q 'NowPlayingPlacement.queueArtShift(artRest: artRest, headerSlot: queueArtSlot)' \
  && print -r -- "$view" | grep -q 'frame(in: .global) } action: { artRest = $0 }' \
  && print -r -- "$view" | grep -q 'onArtSlot: { slot in if !slot.isEmpty { queueArtSlot = slot } }' \
  && grep -q 'onArtSlot(visible ? slot : slot.offsetBy(dx: 0, dy: -Design.NowPlaying.queueHeaderHiddenDrop))' $np/QueueListView.swift; then
  print "ok   the art flies onto the header slot from its measured resting place, both measured in one space"
else
  print "FAIL measure the art's resting frame and the header's art slot in one space (global) and fly it by NowPlayingPlacement.queueArtShift(artRest: artRest, headerSlot: queueArtSlot)"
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
if print -r -- "$header" | grep -q 'TileLabel(text: artists.*tapMenu: menuNavRows'; then
  print "ok   tapping the artist in the lyrics/queue header opens the artist menu"
else
  print "FAIL tapping the artist name with lyrics or the queue open opens nothing: the header's artist TileLabel takes the artist menu (tapMenu: menuNavRows), like the main screen's"
  failed=1
fi
if grep -qE 'preferredFont\(|size\(withAttributes:' $np/QueueListView.swift; then
  print "FAIL the artist tap area is measured with its own font, which grows past the header's capped text size (review K8): the label sizes it from its own measured text"
  failed=1
fi
label=$(awk '/^struct TileLabel/ {on=1} on {print} on && /^}/ {exit}' $app/Views/Shared/StatsLook.swift)
if [[ $label != *'TapMenuButton(children: tapMenu)'*'.frame(width: min(natural, room))'* ]]; then
  print "FAIL a TileLabel's tap menu covers the text as shown: its own measured width, never past the label (min(natural, room))"
  failed=1
fi
[[ $failed -eq 0 ]] && print "np-queue-header: ok"
exit $failed
