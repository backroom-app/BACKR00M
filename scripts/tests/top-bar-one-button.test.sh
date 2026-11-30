#!/bin/zsh
cd "${0:A:h}/../.."
scripts/top-bar-one-button.sh || { print -r -- "top bar buttons: the app breaks the rule"; exit 1 }
if scripts/top-bar-one-button.sh scripts/tests/top-bar-one-button/bad >/dev/null 2>&1; then
  print -r -- "top bar buttons: a hand-sized glass button got through"; exit 1
fi
scripts/top-bar-one-button.sh scripts/tests/top-bar-one-button/spaced 2>&1 | grep -q 'hand-spaced stack' \
  || { print -r -- "top bar buttons: a hand-spaced row of top-bar buttons got through"; exit 1 }
scripts/top-bar-one-button.sh scripts/tests/top-bar-one-button/bare 2>&1 | grep -q 'system glass circle' \
  || { print -r -- "top bar buttons: a bare top-bar icon got through"; exit 1 }
scripts/top-bar-one-button.sh scripts/tests/top-bar-one-button/handmade 2>&1 | grep -q 'no hand-made or missing glass' \
  || { print -r -- "top bar buttons: hand-made glass in a toolbar got through"; exit 1 }
scripts/top-bar-one-button.sh scripts/tests/top-bar-one-button/barbg 2>&1 | grep -q 'never shows a background' \
  || { print -r -- "top bar buttons: a way to show the top-bar background got through"; exit 1 }
scripts/top-bar-one-button.sh scripts/tests/top-bar-one-button/sized 2>&1 | grep -q 'TopBarSize.glass' \
  || { print -r -- "top bar buttons: a hand-sized top-bar picture got through"; exit 1 }
print -r -- "top bar buttons: ok"
