#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 text-button-universal.py tests/text-button/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 text-button-universal.py tests/text-button/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
real=$(python3 text-button-universal.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
