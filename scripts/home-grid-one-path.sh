#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -n -E '(GridItem|LazyVGrid)\(.*spacing:' AppleMusicReplica/Views/Trackers/HomeExploreView.swift | grep -v 'spacing: MediaGrid\.gap')
if [[ -n "$hits" ]]; then
  print -r -- "Home grids take their spacing only from MediaGrid.gap (shared with Library):"; print -r -- "$hits"; exit 1
fi
