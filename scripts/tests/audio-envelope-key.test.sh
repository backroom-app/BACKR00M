#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
file=$app/Backend/Playback/AudioEnvelope.swift
fail=0
if grep -qE 'Shelf<URL, *AudioEnvelope>' $file; then
  print -r -- "FAIL the waveform and loudness cache is keyed by the file's address alone, so a song re-downloaded or rewritten at the same path keeps the old audio's waveform until the app restarts"
  fail=1
fi
load=$(awk '/static func load\(url: URL\)/{on=1} on{print} on&&/^    }$/{exit}' $file)
if ! print -r -- "$load" | grep -q 'contentModificationDateKey' || ! print -r -- "$load" | grep -q 'fileSizeKey'; then
  print -r -- "FAIL AudioEnvelope.load does not key its cache on the file's modification date and size"
  fail=1
fi
(( fail )) || print -r -- "ok: a rewritten file gets a new waveform"
exit $fail
