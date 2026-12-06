#!/bin/zsh
cd "${0:A:h}/.."
f=AppleMusicReplica/Views/Trackers/HomeExploreView.swift
[[ -f $f ]] || { print -r -- "home-grid-one-path: no file $f (moved? update this guard)"; exit 1 }
hits=$(grep -n -E '(GridItem|LazyVGrid)\(.*spacing:' "$f" | grep -v 'spacing: MediaGrid\.gap')
if [[ -n "$hits" ]]; then
  print -r -- "Home grids take their spacing only from MediaGrid.gap (shared with Library):"; print -r -- "$hits"; exit 1
fi
