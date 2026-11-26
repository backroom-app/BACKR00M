#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
root=${1:-AppleMusicReplica}
hits=$(grep -rnE '!\(\w+ is UIScrollView\)' "$root" --include='*.swift' | grep -v 'var enclosingScrollView' | grep -v '/PullDownToOpen.swift:.*while let view = candidate, !(view is UIScrollView) { candidate = view.superview }$')
if [[ -n "$hits" ]]; then
  print -r -- "Walking up to the nearest scroll view goes through UIView.enclosingScrollView (PullDownToOpen.swift)."
  print -r -- "$hits"; exit 1
fi
