#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./one-start-playback.sh tests/one-start/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./one-start-playback.sh tests/one-start/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
real=$(./one-start-playback.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
