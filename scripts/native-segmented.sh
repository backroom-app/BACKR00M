#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}"
hits=$(grep -rnE 'GlassSegmentedControl|struct [A-Za-z]*Segmented[A-Za-z]*: *View' AppleMusicReplica --include='*.swift' | grep -v 'Views/MCUI')
if [[ -n "$hits" ]]; then
  print -r -- "Switchers use the system Picker with .pickerStyle(.segmented), not a hand-drawn control:"; print -r -- "$hits"; exit 1
fi
wrapped=$(grep -rn -A4 'pickerStyle(.segmented)' AppleMusicReplica --include='*.swift' | grep -E 'glassCardSurface|glassEffect' | grep -v 'Views/MCUI')
if [[ -n "$wrapped" ]]; then
  print -r -- "Segmented switchers keep the system look (iOS 27 brings its own glass); don't wrap them in glass:"; print -r -- "$wrapped"; exit 1
fi
