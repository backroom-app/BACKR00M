#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./list-action-row.sh tests/list-action-row/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./list-action-row.sh tests/list-action-row/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
real=$(./list-action-row.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
