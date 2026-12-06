#!/bin/zsh
root=${${1:-${0:A:h}/../AppleMusicReplica}:A}
[[ -d $root ]] || { print -r -- "artist-header-one-path: no folder $root"; exit 1 }
bad=""
for name in ArtistCatalogView.swift LocalArtistCatalogView.swift; do
  files=(${(f)"$(find "$root" -name "$name")"})
  (( $#files )) || bad+="$root: no $name found (moved? update this guard)"$'\n'
  for f in $files; do
    grep -q 'ArtistSectionHeader(' "$f" || bad+="$f: does not use ArtistSectionHeader"$'\n'
    hit=$(grep -n 'size: 22, weight: .bold' "$f")
    [[ -z "$hit" ]] || bad+="$f: hand-built era title: $hit"$'\n'
  done
done
if [[ -n "$bad" ]]; then
  print -r -- "Artist pages build era/album headers with ArtistSectionHeader so title, button and spacing match:"
  print -rn -- "$bad"; exit 1
fi
