#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
fail=0
f=$app/Views/NowPlaying/NowPlayingProgressBars.swift
if grep -n 'struct WaveformScrubBarView' $f; then print -r -- "FAIL: the waveform scrubber is the old scrubber (ProgressBarView) drawn as a waveform, not a second scrubber"; fail=1; fi
grep -q 'bars: usesWaveform ? shownBars : nil' $f || { print -r -- "FAIL: Now Playing hands its waveform to ProgressBarView"; fail=1 }
[[ $(grep -c 'DragGesture(minimumDistance: 0)' $f) -eq 1 ]] || { print -r -- "FAIL: one press-and-drag gesture for every scrubber"; fail=1 }
[[ $(grep -c 'ScrubTrack(bars: bars, bold: expanded ? 1 : 0)' $f) -eq 2 ]] || { print -r -- "FAIL: the track and its mask are one shape (a capsule, or the waveform) that swells on press"; fail=1 }
grep -q 'expandedHeight + Design.NowPlaying.scrubCatcherReach' $f || { print -r -- "FAIL: a taller scrubber keeps the old bar's grab reach around it"; fail=1 }
[[ $fail -eq 0 ]] && print "one-scrubber: ok"
exit $fail
