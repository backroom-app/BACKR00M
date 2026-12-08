#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE '(systemName|icon|barIcon):.*"circle"' AppleMusicReplica --include='*.swift' | grep -v '^AppleMusicReplica/Views/Trackers/ArtistCatalogView.swift:[0-9]*:        Image(icon: isOn ? "checkmark.circle.fill" : "circle")$')
if [[ -n "$hits" ]]; then
  print -r -- "Pick rows with List(selection:) plus .environment(\\.editMode, ...) so the whole row toggles; outside a List use SelectionMark inside the row's own button:"; print -r -- "$hits"; exit 1
fi
