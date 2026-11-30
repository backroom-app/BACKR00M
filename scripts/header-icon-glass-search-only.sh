#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'HeaderTrailing(Icon|Glyph)\(.*glass: \.' AppleMusicReplica --include='*.swift' | grep -v 'Views/Search/SearchView.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Glass header buttons are for Search only; Library and Now Playing header buttons have no glass:"; print -r -- "$hits"; exit 1
fi
