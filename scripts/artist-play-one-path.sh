#!/bin/zsh
root=${${1:-${0:A:h}/../AppleMusicReplica}:A}
[[ -d $root ]] || { print -r -- "artist-play-one-path: no folder $root"; exit 1 }
files=(${(f)"$(find "$root" \( -name OnlineArtistView.swift -o -name ArtistCatalogView.swift -o -name LocalArtistCatalogView.swift \))"})
(( $#files )) || { print -r -- "artist-play-one-path: no artist page files under $root"; exit 1 }
if (( $# == 0 )); then
  for n in OnlineArtistView.swift ArtistCatalogView.swift LocalArtistCatalogView.swift; do
    [[ -n ${(M)files:#*/$n} ]] || { print -r -- "artist-play-one-path: $n not found (moved? update this guard)"; exit 1 }
  done
fi
hits=$(grep -Hn 'play\.fill\|play\.circle' $files | grep -v 'Label("Play"')
if [[ -n "$hits" ]]; then
  print -r -- "Every artist page uses ArtistPlayButton for its play button, so they all look and size the same:"
  print -r -- "$hits"; exit 1
fi
