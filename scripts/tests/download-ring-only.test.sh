#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./download-ring-only.sh tests/download-ring-only/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./download-ring-only.sh tests/download-ring-only/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
[[ $out == *A.swift* && $out == *B.swift* ]] || { print -r -- "bad fixture missed a case:"; print -r -- "$out"; fail=1 }
real=$(./download-ring-only.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
