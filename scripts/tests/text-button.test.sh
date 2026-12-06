#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 text-button-universal.py tests/text-button/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 text-button-universal.py tests/text-button/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
for want in Sample.swift:6: ClosureForms.swift:6: ClosureForms.swift:7: LinkToolbar.swift:10:; do
  print -r -- "$out" | grep -qF "$want" || { print -r -- "guard missed $want"; fail=1 }
done
real=$(python3 text-button-universal.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
