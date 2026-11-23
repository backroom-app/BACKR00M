#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -n 'withAnimation' AppleMusicReplica/Views/Settings/ArtworkManagerView.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Album artwork dropdown animates only its own row (.animation on the row), never a list-wide withAnimation:"; print -r -- "$hits"; exit 1
fi
