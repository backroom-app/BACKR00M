#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
swiftc -o "$tmpdir/pausing-clock" Backroom/Views/Create/PausingClock.swift scripts/tests/pausing-clock/main.swift 2>&1 || exit 1
"$tmpdir/pausing-clock" || exit 1
marquee=$(sed -n '/struct ArtMarquee/,/^}/p' Backroom/Views/Create/CreateView.swift)
print -r -- "$marquee" | grep -q "clock.time(at:" || { print "ArtMarquee moves its tiles by the wall clock, not PausingClock"; exit 1 }
print -r -- "$marquee" | grep -q "scenePhase" || { print "ArtMarquee keeps moving while the app is in the background"; exit 1 }
print -r -- "$marquee" | grep -q "onDisappear" || { print "ArtMarquee keeps moving while Create is off screen"; exit 1 }
