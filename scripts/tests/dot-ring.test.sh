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
print -r -- "$bar" | grep -qE 'DotRingLoader|loading' && { print -r -- "FAIL: the music bar's buttons change while a song loads (the ring sat where fast-forward is and the buttons vanished after it): play/pause and forward stay plain buttons, the ring goes on the art"; fail=1 }
grep -q 'MiniBarLoading.install(on: bar)' $app/App/ContentView.swift || { print -r -- "FAIL: the music bar's art does not get the loading ring (MiniBarLoading.install in the bar customizer)"; fail=1 }
mini=$(awk '/^enum MiniBarLoading/ { inside = 1 } inside { print } inside && /^}$/ { exit }' Backroom/Views/NowPlaying/PopupBar.swift)
print -r -- "$mini" | grep -qF 'bar.imageView' || { print -r -- "FAIL: the music bar's loading ring does not sit on the bar's art (bar.imageView)"; fail=1 }
print -r -- "$mini" | grep -qF '.songLoadingOfTappedSong()' || { print -r -- "FAIL: the music bar's loading ring does not come from the shared songLoading piece"; fail=1 }
if grep -n 'ProgressView' Backroom/Views/NowPlaying/PopupBar.swift; then print -r -- "FAIL: no other spinner in the music bar: DotRingLoader only"; fail=1; fi
mark=$(awk '/^private struct SongLoadingMark/ { inside = 1 } inside { print } inside && /^}$/ { exit }' $app/Views/Shared/DotRing.swift)
print -r -- "$mark" | grep -qE 'Circle\(\)\.fill|\.background\(' && { print -r -- "FAIL: the loading ring has a shaded circle behind it: the dots show on their own"; fail=1 }
pc=$app/Backend/Playback/PlaybackCoordinator.swift
grep -q 'var loadingTrackID: String? { SongLoading.shared.song?.id }' $pc || { print -r -- "FAIL: PlaybackCoordinator.loadingTrackID is not read from the shared SongLoading state"; fail=1 }
grep -q 'publisher(for: \\.timeControlStatus)' $pc || { print -r -- "FAIL: loading ends when the new song is really playing (timeControlStatus becomes .playing)"; fail=1 }
[[ $fail -eq 0 ]] && print "dot-ring wiring: ok"
exit $fail
