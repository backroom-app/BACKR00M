#!/bin/zsh
cd "${0:A:h}/../.."
scripts/top-bar-one-button.sh || { print -r -- "top bar buttons: the app breaks the rule"; exit 1 }
if scripts/top-bar-one-button.sh scripts/tests/top-bar-one-button/bad >/dev/null 2>&1; then
  print -r -- "top bar buttons: a hand-sized glass button got through"; exit 1
fi
scripts/top-bar-one-button.sh scripts/tests/top-bar-one-button/spaced 2>&1 | grep -q 'hand-spaced stack' \
  || { print -r -- "top bar buttons: a hand-spaced row of top-bar buttons got through"; exit 1 }
print -r -- "top bar buttons: ok"
