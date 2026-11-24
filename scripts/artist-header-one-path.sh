#!/bin/zsh
cd "${0:A:h}"
root=${1:-../AppleMusicReplica}
bad=""
for name in ArtistCatalogView.swift LibraryListsView.swift; do
  for f in $(find "$root" -name "$name"); do
    grep -q 'ArtistSectionHeader(' "$f" || bad+="$f: does not use ArtistSectionHeader"$'\n'
    hit=$(grep -n 'size: 22, weight: .bold' "$f")
    [[ -z "$hit" ]] || bad+="$f: hand-built era title: $hit"$'\n'
  done
done
if [[ -n "$bad" ]]; then
  print -r -- "Artist pages build era/album headers with ArtistSectionHeader so title, button and spacing match:"
  print -rn -- "$bad"; exit 1
fi
