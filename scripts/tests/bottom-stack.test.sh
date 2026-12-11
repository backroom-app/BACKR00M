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
exit $failed
