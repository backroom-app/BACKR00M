#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
bars=$app/Views/NowPlaying/NowPlayingProgressBars.swift
grep -qF 'ScrubSnap(start:' $bars || { print -r -- "FAIL the scrubber does not snap back to where the drag started (ScrubSnap)"; fail=1 }
grep -qF '.sensoryFeedback(.selection, trigger: snaps)' $bars || { print -r -- "FAIL snapping back to the start point gives no buzz"; fail=1 }
grep -qF 'asyncAfter' $bars && { print -r -- "FAIL the scrubber holds its released position for a fixed time (lingering) instead of following the player"; fail=1 }
grep -qF 'onLiveScrub: { player.scrubLive(to: $0) }' $app/Views/NowPlaying/NativeNowPlaying.swift || { print -r -- "FAIL songs (not only music videos) do not play at the finger while scrubbing"; fail=1 }
live=$(awk '/func scrubLive\(to time: TimeInterval\)/ { inside = 1 } inside { print } inside && /^    }$/ { exit }' $app/Backend/Playback/PlaybackCoordinator.swift)
print -r -- "$live" | grep -qE 'pause\(\)|isMusicVideo' && { print -r -- "FAIL scrubbing pauses the audio, or only music videos follow the finger"; fail=1 }
out=$tmpdir/scrub-snap-test
if ! swiftc -swift-version 6 -o "$out" $app/Views/NowPlaying/ScrubSnap.swift scripts/tests/scrub-snap/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the scrub snap test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
