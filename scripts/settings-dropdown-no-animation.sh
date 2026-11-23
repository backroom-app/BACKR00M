#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -n -E 'withAnimation|\.animation\(' AppleMusicReplica/Views/Settings/ArtworkManagerView.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Album artwork expand appears in place: no animation modifier on the row or editor:"; print -r -- "$hits"; exit 1
fi
