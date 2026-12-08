#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./download-status-one-path.sh tests/download-status-one-path/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./download-status-one-path.sh tests/download-status-one-path/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
[[ $out == *A.swift* && $out == *B.swift* ]] || { print -r -- "bad fixture missed a case:"; print -r -- "$out"; fail=1 }
real=$(./download-status-one-path.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
