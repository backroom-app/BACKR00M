#!/bin/zsh
cd "${0:A:h}/.."
f=AppleMusicReplica/Views/Settings/ArtworkManagerView.swift
[[ -f $f ]] || { print -r -- "$f is gone; point this guard at the album artwork dropdown's new file"; exit 1 }
hits=$(grep -n -E '(systemName|icon|barIcon): "chevron\.down"|rotationEffect' "$f")
if [[ -n "$hits" ]]; then
  print -r -- "Album artwork dropdown uses the system up/down chevron with no rotation:"; print -r -- "$hits"; exit 1
fi
