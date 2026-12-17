#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=Backroom
fail=0
cat $app/Backend/Playback/PlaybackCoordinator*.swift > $tmpdir/PlaybackCoordinator-all.swift
resume=$(awk '/    private func resumePlaying\(\) \{/,/^    }$/' $tmpdir/PlaybackCoordinator-all.swift)
first_session=$(print -r -- "$resume" | grep -n 'try configureAudioSession()' | head -1 | cut -d: -f1)
first_play=$(print -r -- "$resume" | grep -n 'playImmediately' | head -1 | cut -d: -f1)
if [[ -z $first_session || -z $first_play || $first_session -gt $first_play ]]; then
  print -r -- "FAIL Play (the lock screen, headphones, the app) makes the audio session active again before the player starts: after an interruption that ends without 'should resume' (a call, Siri, another app's audio), iOS leaves it inactive and Play did nothing (owner, Dec 14: play/pause sometimes doesn't work from the lock screen)"
  fail=1
fi
exit $fail
