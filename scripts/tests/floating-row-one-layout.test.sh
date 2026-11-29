#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./floating-row-one-layout.sh tests/floating-row-one-layout/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./floating-row-one-layout.sh tests/floating-row-one-layout/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
[[ $out == *A.swift* && $out == *B.swift* && $out == *C.swift* ]] || { print -r -- "bad fixture missed a case:"; print -r -- "$out"; fail=1 }
real=$(./floating-row-one-layout.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
