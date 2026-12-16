#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
coordinator=$tmpdir/PlaybackCoordinator-all.swift
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
toggle=$(awk '/func togglePlayPause\(\)/ { inside = 1 } inside { print } inside && /^    }$/ { exit }' $coordinator)
print -r -- "$toggle" | grep -q 'timeControlStatus' && { print -r -- "FAIL togglePlayPause decides from the engine (timeControlStatus) instead of what the button shows, so Play can pause"; fail=1 }
print -r -- "$toggle" | grep -qF 'setPlaying(!isPlaying)' || { print -r -- "FAIL togglePlayPause does not do the opposite of what the button shows (setPlaying(!isPlaying))"; fail=1 }
grep -qF 'PlaybackRules.showsPlaying(' $coordinator || { print -r -- "FAIL the shown play state does not come from PlaybackRules.showsPlaying"; fail=1 }
out=$tmpdir/play-tap-test
if ! swiftc -swift-version 6 -o "$out" $app/Core/Models/MusicModels.swift $app/Core/Playback/PlaybackRules.swift $app/Backend/Playback/PlaybackRules+RepeatMode.swift scripts/tests/play-tap/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the play tap test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
