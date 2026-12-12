#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
f=$app/Views/NowPlaying/NowPlayingProgressBars.swift
if grep -n 'struct WaveformScrubBarView' $f; then print -r -- "FAIL: the waveform scrubber is the old scrubber (ProgressBarView) drawn as a waveform, not a second scrubber"; fail=1; fi
grep -q 'bars: shownBars,' $f || { print -r -- "FAIL: Now Playing hands its waveform to ProgressBarView"; fail=1 }
[[ $(grep -c 'DragGesture(minimumDistance: 0)' $f) -eq 1 ]] || { print -r -- "FAIL: one press-and-drag gesture for every scrubber"; fail=1 }
[[ $(grep -c 'ScrubTrack(bars: bars, restWidth: width)' $f) -eq 2 ]] || { print -r -- "FAIL: the track and its mask are one shape (a capsule, or the waveform) that swells on press"; fail=1 }
wave=$(awk '/^private struct WaveformShape/ {on=1} on {print} on && /^}/ {exit}' $f)
if [[ $wave != *'WaveformBars.frames(bars, in: rect, restWidth: restWidth)'* || $wave == *'max('* || $wave == *'step'* ]]; then
  print -r -- "FAIL: the waveform draws the bars WaveformBars.frames lays out (Core, WaveformBarsTests: pressing makes them only taller), with no sizes of its own"; fail=1
fi
grep -q 'expandedHeight + Design.NowPlaying.scrubCatcherReach' $f || { print -r -- "FAIL: a taller scrubber keeps the old bar's grab reach around it"; fail=1 }
[[ $fail -eq 0 ]] && print "one-scrubber: ok"
exit $fail
