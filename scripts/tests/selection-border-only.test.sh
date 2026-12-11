#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 selection-border-only.py tests/selection-border-only/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 selection-border-only.py tests/selection-border-only/bad 2>&1)
[[ $out == *Picker.swift* ]] || { print -r -- "a checkmark badge over a bordered pick got through"; fail=1 }
real=$(python3 selection-border-only.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
