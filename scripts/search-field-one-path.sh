#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'TextField\("(Find|Search)' AppleMusicReplica --include='*.swift' | grep -v 'Views/MCUI')
if [[ -n "$hits" ]]; then
  print -r -- "Search fields use the system .searchable(text:prompt:), not a hand-built TextField:"; print -r -- "$hits"; exit 1
fi
