#!/bin/zsh
cd "${0:A:h}/../.."
dir=scripts/tests/one-start-path
fail=0
out=$(ONE_START_PATH_BASELINE=$dir/empty.baseline scripts/one-start-path.sh $dir/good 2>&1) || { print -r -- "starts through StartPlayback were flagged:"; print -r -- "$out"; fail=1 }
out=$(ONE_START_PATH_BASELINE=$dir/empty.baseline scripts/one-start-path.sh $dir/bad 2>&1)
if [[ $? -eq 0 ]]; then print -r -- "songs started outside StartPlayback passed the guard"; fail=1; fi
for f in LoneSong ListTap StatsLone; do
  print -r -- "$out" | grep -q "$f.swift" || { print -r -- "guard missed $f.swift"; fail=1 }
done
print -r -- "$out" | grep -q "StartPlayback.swift" && { print -r -- "StartPlayback itself was flagged"; fail=1 }
out=$(ONE_START_PATH_BASELINE=$dir/listed.baseline scripts/one-start-path.sh $dir/bad 2>&1) || { print -r -- "a listed site was flagged:"; print -r -- "$out"; fail=1 }
out=$(scripts/one-start-path.sh 2>&1) || { print -r -- "the app starts songs outside StartPlayback:"; print -r -- "$out"; fail=1 }
[[ $fail -eq 0 ]] && print "one start path: ok"
exit $fail
