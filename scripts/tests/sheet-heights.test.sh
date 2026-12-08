#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./sheet-heights.sh tests/sheet-heights/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./sheet-heights.sh tests/sheet-heights/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
real=$(./sheet-heights.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
