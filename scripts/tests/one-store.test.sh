#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/one-store
fail=0
out=$(ONE_STORE_BASELINE=$dir/empty.baseline scripts/one-store.sh $dir/good 2>&1) || { print -r -- "good fixtures were flagged:"; print -r -- "$out"; fail=1 }
out=$(ONE_STORE_BASELINE=$dir/empty.baseline scripts/one-store.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "bad fixtures passed the guard"; fail=1; fi
for f in NSCacheUse.swift LRUUse.swift DiskJSON.swift; do
  print -r -- "$out" | grep -q "$f" || { print -r -- "guard missed $f"; fail=1 }
done
out=$(ONE_STORE_BASELINE=$dir/listed.baseline scripts/one-store.sh $dir/listed 2>&1) || { print -r -- "a baselined site was flagged:"; print -r -- "$out"; fail=1 }
exit $fail
