#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./one-explicit-badge.sh tests/one-explicit-badge/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./one-explicit-badge.sh tests/one-explicit-badge/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
[[ $out == *A.swift* && $out == *B.swift* && $out == *C.swift* ]] || { print -r -- "bad fixture missed a case:"; print -r -- "$out"; fail=1 }
real=$(./one-explicit-badge.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
