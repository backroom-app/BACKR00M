#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'GlassSegmentedControl|struct [A-Za-z]*Segmented[A-Za-z]*: *View' AppleMusicReplica --include='*.swift' | grep -v 'Views/MCUI')
if [[ -n "$hits" ]]; then
  print -r -- "Switchers use the system Picker with .pickerStyle(.segmented), not a hand-drawn control:"; print -r -- "$hits"; exit 1
fi
