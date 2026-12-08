#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(python3 lone-button-section.py tests/lone-button-section/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(python3 lone-button-section.py tests/lone-button-section/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
python3 lone-button-section.py tests/lone-button-section/url >/dev/null && { print -r -- "lone button with a URL passed"; fail=1 }
real=$(python3 lone-button-section.py 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
