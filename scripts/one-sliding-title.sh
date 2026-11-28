#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-AppleMusicReplica}
hits=$(grep -rnE 'neighborTitle|size: 34, weight: \.bold' "$root" --include='*.swift' | grep -v '/SwipePager.swift:')
if [[ -n "$hits" ]]; then
  print -r -- "Big page titles (sliding with a page swipe) go through SlidingPageTitle (SwipePager.swift)."
  print -r -- "$hits"; exit 1
fi
