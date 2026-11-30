#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -nE 'panelExpanded|panelHeight|showsPanel|GlassShape|var loadingCircle' AppleMusicReplica/Views/Search/SearchView.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Search glass state and sizes come only from SearchGlassModel.phase(for:); no extra state in SearchView:"; print -r -- "$hits"; exit 1
fi
