#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 one-destructive-button.py tests/one-destructive-button/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 one-destructive-button.py tests/one-destructive-button/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
for f in Styled.swift Tinted.swift RedLabel.swift 'warning icon' 'not solid red' 'bold white'; do
  [[ $out == *$f* ]] || { print -r -- "bad fixture missed $f:"; print -r -- "$out"; fail=1 }
done
out=$(python3 one-destructive-button.py tests/one-destructive-button/old 2>&1)
[[ $out == *'not solid red'* && $out == *'bold white'* ]] || { print -r -- "round 1's red text on clear glass got through: dangerous buttons are red glass with bold white text"; print -r -- "$out"; fail=1 }
out=$(python3 one-destructive-button.py tests/one-destructive-button/clear 2>&1)
[[ $out == *'not solid red'* ]] || { print -r -- "the see-through red glass got through: dangerous buttons are solid red (owner, Dec 11)"; print -r -- "$out"; fail=1 }
out=$(python3 one-destructive-button.py tests/one-destructive-button/tinted 2>&1)
[[ $out == *'not solid red'* ]] || { print -r -- "red-tinted glass got through: it lightens the red toward Apple Music's; dangerous buttons are a solid red fill (owner, Dec 11)"; print -r -- "$out"; fail=1 }
real=$(python3 one-destructive-button.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
