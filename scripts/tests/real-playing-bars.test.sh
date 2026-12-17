#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
if command -v swiftc >/dev/null 2>&1; then
  # The app-only SongLoudness class sits in #if canImport(AVFoundation), which Linux drops; drop it on macOS too,
  # so both build the same pure band math on its own.
  awk '/^#if canImport\(AVFoundation\)$/ { skip = 1 } !skip { print } skip && /^#endif$/ { skip = 0 }' Backroom/Backend/Playback/SongLoudness.swift > "$tmpdir/SongLoudness.swift"
  if swiftc -o "$tmpdir/real-playing-bars" "$tmpdir/SongLoudness.swift" scripts/tests/real-playing-bars/main.swift 2>&1; then
    "$tmpdir/real-playing-bars" || fail=1
  else
    print -r -- "FAIL: the playing bars' loudness (Backroom/Backend/Playback/SongLoudness.swift) does not build on its own"; fail=1
  fi
else
  sh scripts/skip-step.sh "SKIP (no compiler): the band checks of ${ZSH_ARGZERO:-$0} need swiftc" || fail=1
fi
loud=$(awk '/func bars\(at time: Double\)/ {on=1} on {print} on && /^    }/ {exit}' Backroom/Backend/Playback/SongLoudness.swift)
[[ $loud == *'LoudnessBars.bands('* && $loud == *'envelope.low'* && $loud == *'envelope.mid'* && $loud == *'envelope.high'* ]] || { print -r -- "FAIL: the playing bars follow the song's real low, mid and high bands (LoudnessBars.bands from the envelope's low, mid and high), not one loudness shown at five moments"; fail=1 }
grep -q 'static func heights(' Backroom/Backend/Playback/SongLoudness.swift && { print -r -- "FAIL: the old loudness-history bars (LoudnessBars.heights) are gone"; fail=1 }
bars=$(awk '/^struct EqualizerBars/ { inside = 1 } inside { print } inside && /^}$/ { exit }' Backroom/Views/Album/AlbumSongRow.swift)
[[ -n $bars ]] || { print -r -- "FAIL: EqualizerBars lives in Views/Album/AlbumSongRow.swift"; fail=1 }
print -r -- "$bars" | grep -q 'loudness.bars(at:' || { print -r -- "FAIL: EqualizerBars draws the song's real loudness (SongLoudness.bars(at:))"; fail=1 }
if print -r -- "$bars" | grep -nE '(^|[^A-Za-z])(sin|cos)\(|random'; then print -r -- "FAIL: EqualizerBars has no made-up motion (no sine or random bars)"; fail=1; fi
print -r -- "$bars" | grep -q 'scenePhase' && print -r -- "$bars" | grep -qE 'paused: .*scenePhase' || { print -r -- "FAIL: the bars stop drawing while the app is not on screen (TimelineView paused on scenePhase)"; fail=1 }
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
