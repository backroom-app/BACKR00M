#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'TextField\("(Find|Search)' AppleMusicReplica --include='*.swift' | grep -v -e 'Views/MCUI' -e 'Views/SearchCard.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Search fields use the system .searchable(text:prompt:) or the Search tab's SearchQueryCard, not another hand-built TextField:"; print -r -- "$hits"; exit 1
fi
