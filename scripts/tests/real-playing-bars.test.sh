#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
app=Backroom
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
if swiftc -o "$tmpdir/real-playing-bars" Backroom/Backend/Playback/SongLoudness.swift scripts/tests/real-playing-bars/main.swift 2>&1; then
  "$tmpdir/real-playing-bars" || fail=1
else
  print -r -- "FAIL: the playing bars' loudness (Backroom/Backend/Playback/SongLoudness.swift) does not build on its own"; fail=1
fi
bars=$(awk '/^struct EqualizerBars/ { inside = 1 } inside { print } inside && /^}$/ { exit }' Backroom/Views/Album/AlbumSongRow.swift)
[[ -n $bars ]] || { print -r -- "FAIL: EqualizerBars lives in Views/Album/AlbumSongRow.swift"; fail=1 }
print -r -- "$bars" | grep -q 'loudness.bars(at:' || { print -r -- "FAIL: EqualizerBars draws the song's real loudness (SongLoudness.bars(at:))"; fail=1 }
if print -r -- "$bars" | grep -nE '(^|[^A-Za-z])(sin|cos)\(|random'; then print -r -- "FAIL: EqualizerBars has no made-up motion (no sine or random bars)"; fail=1; fi
grep -q 'EqualizerBars(playing:' Backroom/Views/NowPlaying/SongCommentsViews.swift || { print -r -- "FAIL: the playing version's chip uses the same real bars"; fail=1 }
pc=$tmpdir/PlaybackCoordinator-all.swift
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
for call in 'SongLoudness.shared.follow(' 'SongLoudness.shared.saved(' 'SongLoudness.shared.clear()'; do
  grep -qF -- "$call" $pc || { print -r -- "FAIL: the playback coordinator tells SongLoudness about the playing song ($call)"; fail=1 }
done
grep -qF 'loudness: norm(hops.full)' Backroom/Backend/Playback/AudioEnvelope.swift || { print -r -- "FAIL: AudioEnvelope keeps the song's loudness over time"; fail=1 }
grep -qF 'loudness.waveform(for: songKey)' Backroom/Views/NowPlaying/NowPlayingProgressBars.swift || { print -r -- "FAIL: the Now Playing waveform reads the same shared loudness"; fail=1 }
[[ $fail -eq 0 ]] && print "real-playing-bars wiring: ok"
exit $fail
