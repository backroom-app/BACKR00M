#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
np=$app/Views/NowPlaying
fail=0
gate=$(awk '/^final class SkipAnchorView/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $np/LNPopupSkipInstaller.swift)
if print -r -- "$gate" | grep -q 'gate.passesThrough(windowPoint)'; then
  print "ok   the swipe-to-skip layer lets taps through every measured button rect"
else
  print "FAIL the swipe-to-skip layer over the art and title must let taps through the measured button rects (gate.passesThrough(windowPoint) in SkipAnchorView.hitTest)"
  fail=1
fi
if grep -qE 'var (artistTapRect|badgeTapRect)' $np/LNPopupSkipInstaller.swift; then
  print "FAIL one list of tap rects on LNPopupSkipGate (tapRects), not one property per button"
  fail=1
fi
row=$(awk '/private func titleRow\(/ { inside = 1 } inside { print } inside && /^    }$/ { exit }' $np/NowPlayingView.swift)
if print -r -- "$row" | grep -A3 -F 'titleActions' | grep -q 'skipGate.tapRects\[.titleActions\]'; then
  print "ok   Now Playing's comment button, star and ••• are measured into the skip layer's tap rects"
else
  print "FAIL the comment button, star and ••• sit inside the swipe-to-skip band (its fixed column cut off their top): measure titleActions into skipGate.tapRects[.titleActions]"
  fail=1
fi
exit $fail
