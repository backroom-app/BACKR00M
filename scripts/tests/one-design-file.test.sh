#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/one-design-file
fail=0
out=$(ONE_DESIGN_BASELINE=$dir/empty.baseline scripts/one-design-file.sh $dir/good 2>&1) || { print -r -- "good fixtures were flagged:"; print -r -- "$out"; fail=1 }
out=$(ONE_DESIGN_BASELINE=$dir/empty.baseline scripts/one-design-file.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "bad fixtures passed the guard"; fail=1; fi
for f in RawPadding RawFont RawCorner RawFrame RawSpacing RawConstant; do
  print -r -- "$out" | grep -q "$f.swift" || { print -r -- "guard missed $f.swift"; fail=1 }
done
[[ $(print -r -- "$out" | grep -c 'RawFrame.swift') -eq 1 ]] || { print -r -- "guard should flag only the raw width in RawFrame.swift"; fail=1 }
out=$(ONE_DESIGN_BASELINE=$dir/listed.baseline scripts/one-design-file.sh $dir/listed 2>&1) || { print -r -- "a baselined site was flagged:"; print -r -- "$out"; fail=1 }
exit $fail
