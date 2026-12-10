#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/toolbar-button-plain
fail=0
out=$(TOOLBAR_PLAIN_BASELINE=$dir/empty.baseline scripts/toolbar-button-plain.sh $dir/good 2>&1) || { print -r -- "a plain top-bar button was flagged:"; print -r -- "$out"; fail=1 }
out=$(TOOLBAR_PLAIN_BASELINE=$dir/empty.baseline scripts/toolbar-button-plain.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "styled top-bar buttons passed the guard"; fail=1; fi
for f in BoldSave PaddedCancel; do
  print -r -- "$out" | grep -q "$f.swift" || { print -r -- "guard missed $f.swift"; fail=1 }
done
out=$(TOOLBAR_PLAIN_BASELINE=$dir/listed.baseline scripts/toolbar-button-plain.sh $dir/bad 2>&1) || { print -r -- "a listed site was flagged:"; print -r -- "$out"; fail=1 }
exit $fail
