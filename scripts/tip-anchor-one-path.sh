#!/bin/zsh
cd "${0:A:h}/.."
root=${1:-Backroom}
baseline=${TIP_ANCHOR_BASELINE:-scripts/tip-anchor-one-path.baseline}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
grep -rn --include='*.swift' -E '\.popoverTip\(' $root | grep -v '/Views/Onboarding/Tips.swift:' \
  | sed -E 's/^([^:]+):[0-9]+:[[:space:]]*/\1	/' | sort > $tmp/found
if [[ -f $baseline ]]; then sort $baseline > $tmp/allowed; else : > $tmp/allowed; fi
new=$(comm -23 $tmp/found $tmp/allowed)
if [[ -n $new ]]; then
  print "Tips point at things only through .anchoredTip (Views/Onboarding/Tips.swift): it shows a tip only while its target is fully on screen and its action works there."
  print -r -- "$new"
  exit 1
fi
exit 0
