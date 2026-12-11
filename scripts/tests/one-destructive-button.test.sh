#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 one-destructive-button.py tests/one-destructive-button/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 one-destructive-button.py tests/one-destructive-button/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
for f in Styled.swift Tinted.swift RedLabel.swift 'warning icon' 'not red glass' 'bold white'; do
  [[ $out == *$f* ]] || { print -r -- "bad fixture missed $f:"; print -r -- "$out"; fail=1 }
done
out=$(python3 one-destructive-button.py tests/one-destructive-button/old 2>&1)
[[ $out == *'not red glass'* && $out == *'bold white'* ]] || { print -r -- "round 1's red text on clear glass got through: dangerous buttons are red glass with bold white text"; print -r -- "$out"; fail=1 }
out=$(python3 one-destructive-button.py tests/one-destructive-button/solid 2>&1)
[[ $out == *'not red glass'* ]] || { print -r -- "round 2's solid red fill (.glassProminent) got through: dangerous buttons are see-through red liquid glass"; print -r -- "$out"; fail=1 }
real=$(python3 one-destructive-button.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
