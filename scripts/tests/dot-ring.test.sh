#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
if swiftc -o "$tmpdir/dot-ring-test" Backroom/Views/Shared/DotRing.swift scripts/tests/dot-ring/main.swift 2>&1; then
  "$tmpdir/dot-ring-test" || fail=1
else
  print -r -- "FAIL: the shared loading ring (Backroom/Views/Shared/DotRing.swift) does not build on its own"; fail=1
fi
bar=$(awk '/^private struct PopupBarButtons/ { inside = 1 } inside { print } inside && /^}$/ { exit }' Backroom/Views/NowPlaying/PopupBar.swift)
print -r -- "$bar" | grep -q 'if player.loadingTrackID != nil' || { print -r -- "FAIL: the music bar's play button shows the loading ring while the tapped song loads (player.loadingTrackID)"; fail=1 }
print -r -- "$bar" | grep -q 'DotRingLoader()' || { print -r -- "FAIL: the music bar's loading look is the shared DotRingLoader"; fail=1 }
if grep -n 'ProgressView' Backroom/Views/NowPlaying/PopupBar.swift; then print -r -- "FAIL: no other spinner in the music bar: DotRingLoader only"; fail=1; fi
pc=$app/Backend/Playback/PlaybackCoordinator.swift
grep -q '@Published private(set) var loadingTrackID: String?' $pc || { print -r -- "FAIL: PlaybackCoordinator publishes loadingTrackID"; fail=1 }
grep -q 'publisher(for: \\.timeControlStatus)' $pc || { print -r -- "FAIL: loading ends when the new song is really playing (timeControlStatus becomes .playing)"; fail=1 }
[[ $fail -eq 0 ]] && print "dot-ring wiring: ok"
exit $fail
