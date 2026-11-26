#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -n -E 'systemName: "chevron\.down"|rotationEffect' AppleMusicReplica/Views/Settings/ArtworkManagerView.swift)
if [[ -n "$hits" ]]; then
  print -r -- "Album artwork dropdown uses the system up/down chevron with no rotation:"; print -r -- "$hits"; exit 1
fi
