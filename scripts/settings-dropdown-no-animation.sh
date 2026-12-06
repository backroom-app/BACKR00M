#!/bin/zsh
cd "${0:A:h}/.."
f=AppleMusicReplica/Views/Settings/ArtworkManagerView.swift
[[ -f $f ]] || { print -r -- "$f is gone; point this guard at the album artwork dropdown's new file"; exit 1 }
hits=$(grep -n -E 'withAnimation|\.animation\(' "$f")
if [[ -n "$hits" ]]; then
  print -r -- "Album artwork expand appears in place: no animation modifier on the row or editor:"; print -r -- "$hits"; exit 1
fi
