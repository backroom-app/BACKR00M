#!/bin/zsh
cd "${0:A:h}/.."
[[ -f AppleMusicReplica/Views/Search/SearchView.swift ]] || { print -r -- "SearchView.swift is gone; update search-glass-one-path.sh"; exit 1 }
hits=$(grep -rnE 'panelExpanded|panelHeight|showsPanel|GlassShape|var loadingCircle' AppleMusicReplica/Views/Search --include='*.swift' | grep -v '/SearchGlassModel.swift:')
if [[ -n "$hits" ]]; then
  print -r -- "Search glass state and sizes come only from SearchGlassModel.phase(for:); no extra state in SearchView:"; print -r -- "$hits"; exit 1
fi
