#!/bin/zsh
cd "${0:A:h}/../.."
failed=0
if grep -A2 -E 'NowPlayingHost\.current == \.lnPopup' Backroom/App/ContentView.swift | grep -qE 'MiniBarFrame\.shared\.bar = bar'; then
  print "ok   the row measures the music bar on screen: LNPopup's bar is handed over whenever LNPopup is the Now Playing host, Debug builds too"
else
  print "FAIL the row never sees LNPopup's music bar in builds that compile the Apple port: hand it to MiniBarFrame by the running Now Playing host, not by a compile flag"
  failed=1
fi
if grep -q 'bar.musicBarCapsule.map(Self.onScreen)' Backroom/Views/Onboarding/Tips.swift && grep -q 'BottomStack.barGlass' Backroom/Views/Onboarding/Tips.swift \
  && grep -q 'ln_amrCapsuleGlassView' Backroom/Views/NowPlaying/SharedGlassController.swift; then
  print "ok   the music bar is measured by its visible glass capsule, not by LNPopup's full-width bar view"
else
  print "FAIL MiniBarFrame measures LNPopup's whole bar view, which spans the screen: measure its capsule (musicBarCapsule, which reads ln_amrCapsuleGlassView, on screen through BottomStack.barGlass)"
  failed=1
fi
if ! grep -qF 'return BottomStack.barGlass(view: Self.onScreen(bar), capsule: bar.musicBarCapsule.map(Self.onScreen))' Backroom/Views/Onboarding/Tips.swift; then
  print "FAIL MiniBarFrame places the row from the bar's capsule glass where it is on screen (BottomStack.barGlass(view: Self.onScreen(bar), capsule: bar.musicBarCapsule.map(Self.onScreen))) (review c, tests-3)"
  failed=1
fi
if awk '/struct (FloatingRowPlacement|BarAccessory)[<:]/ { inside = 1 } inside && /^}/ { inside = 0 } inside && /^[[:space:]]*(if|switch)[[:space:](]/ && !/switch room/ { found = 1 } END { exit !found }' Backroom/Views/Shared/UniversalButton.swift Backroom/Views/Shared/BarAccessory.swift; then
  print "FAIL the floating row swaps its views when the music bar is measured or lost, which rebuilds the row mid-animation: keep one view and change only its padding"
  failed=1
else
  print "ok   the floating row keeps one view whether or not the music bar is measured"
fi
exit $failed
