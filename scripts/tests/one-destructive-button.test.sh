#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 one-destructive-button.py tests/one-destructive-button/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 one-destructive-button.py tests/one-destructive-button/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
for f in Styled.swift Tinted.swift RedLabel.swift 'warning icon' 'not liquid glass'; do
  [[ $out == *$f* ]] || { print -r -- "bad fixture missed $f:"; print -r -- "$out"; fail=1 }
done
real=$(python3 one-destructive-button.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
