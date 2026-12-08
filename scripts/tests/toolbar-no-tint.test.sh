#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/toolbar-no-tint
export TOOLBAR_NO_TINT_BASELINE=$dir/empty.baseline
fail=0
out=$(scripts/toolbar-no-tint.sh $dir/good 2>&1) || { print -r -- "good fixtures were flagged:"; print -r -- "$out"; fail=1 }
out=$(scripts/toolbar-no-tint.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "bad fixtures passed the guard"; fail=1; fi
for f in OffsetButton.swift AttachSheet.swift OffsetPopoverView.swift AccentText.swift TintedStack.swift; do
  print -r -- "$out" | grep -q "$f" || { print -r -- "guard missed $f"; fail=1 }
done
exit $fail
