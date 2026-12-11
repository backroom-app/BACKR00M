#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/bottom-stack-test" Backroom/Views/Shared/BottomStack.swift Backroom/Views/Shared/Design.swift Backroom/Views/Library/PageDotsPlacement.swift scripts/tests/bottom-stack/main.swift 2>&1 || exit 1
failed=0
"$tmpdir/bottom-stack-test" || failed=1
if grep -A2 -E 'NowPlayingHost\.current == \.lnPopup' Backroom/App/ContentView.swift | grep -qE 'MiniBarFrame\.shared\.bar = bar'; then
  print "ok   the row measures the music bar on screen: LNPopup's bar is handed over whenever LNPopup is the Now Playing host, Debug builds too"
else
  print "FAIL the row never sees LNPopup's music bar in builds that compile the Apple port: hand it to MiniBarFrame by the running Now Playing host, not by a compile flag"
  failed=1
fi
if grep -q 'musicBarCapsuleInWindow' Backroom/Views/Onboarding/Tips.swift && grep -q 'BottomStack.barGlass' Backroom/Views/Onboarding/Tips.swift \
  && grep -q 'ln_amrCapsuleGlassFrameInWindow' Backroom/Views/NowPlaying/SharedGlassController.swift; then
  print "ok   the music bar is measured by its visible glass capsule, not by LNPopup's full-width bar view"
else
  print "FAIL MiniBarFrame measures LNPopup's whole bar view, which spans the screen: measure its capsule (musicBarCapsuleInWindow, which reads ln_amrCapsuleGlassFrameInWindow, through BottomStack.barGlass)"
  failed=1
fi
if awk '/struct FloatingRowPlacement/ { inside = 1 } inside && /^}/ { inside = 0 } inside && /^[[:space:]]*(if|switch)[[:space:](]/ { found = 1 } END { exit !found }' Backroom/Views/Shared/UniversalButton.swift; then
  print "FAIL the floating row swaps its views when the music bar is measured or lost, which rebuilds the star, bell and Import Audio mid-animation: keep one view and change only its padding"
  failed=1
else
  print "ok   the floating row keeps one view whether or not the music bar is measured"
fi
if grep -q 'holdsListSidesWhileSliding()' Backroom/Views/Settings/BackendSettingsView.swift \
  && grep -q 'preservesSuperviewLayoutMargins = false' Backroom/Views/Shared/SwipePager.swift \
  && grep -q 'BottomStack.slidingListMargins' Backroom/Views/Shared/SwipePager.swift; then
  print "ok   Settings in the home pager holds its list's side margins while it slides in"
else
  print "FAIL Settings in the home pager takes its list's side margins from where the page sits mid-swipe, so its width changes after the swipe lands: hold them with holdsListSidesWhileSliding (BottomStack.slidingListMargins)"
  failed=1
fi
exit $failed
