#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./no-done-button.sh tests/no-done-button/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./no-done-button.sh tests/no-done-button/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
[[ $out == *A.swift* && $out == *B.swift* ]] || { print -r -- "bad fixture missed a case:"; print -r -- "$out"; fail=1 }
real=$(./no-done-button.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
