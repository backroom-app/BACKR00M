#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
start=$app/Backend/Playback/StartPlayback.swift
fail=0
body=$(awk '/static func song\(_ item: MediaItem, in list: \[MediaItem\]/ { inside = 1 } inside { print } inside && /^    }$/ { exit }' $start)
has() { print -r -- "$body" | grep -qF -- "$1" || { print -r -- "FAIL $2"; fail=1 } }
has 'PlaybackRules.rowTap(' "a row tap does not ask PlaybackRules.rowTap whether it resumes the paused song (owner: tapping the paused song resumes it, not from 0:00)"
has 'case .resume:' "a tap on the paused current song does not resume it"
has 'player.setPlaying(true)' "resuming the paused song does not go through setPlaying(true), so it does not pick up where it paused"
has 'startAt: time' "a tap on the paused song from another queue does not start the list where the song paused"
[[ $(print -r -- "$body" | grep -cF 'PlaybackRules.rowTap(') -le 1 ]] || { print -r -- "FAIL rowTap is asked more than once per tap"; fail=1 }
exit $fail
