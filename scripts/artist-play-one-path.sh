#!/bin/zsh
cd "${0:A:h}"
root=${1:-../AppleMusicReplica}
hits=$(find "$root" \( -name 'OnlineArtistView.swift' -o -name 'ArtistCatalogView.swift' -o -name 'LibraryListsView.swift' \) -exec grep -Hn 'play\.fill\|play\.circle' {} + | grep -v 'Label("Play"')
if [[ -n "$hits" ]]; then
  print -r -- "Every artist page uses ArtistPlayButton for its play button, so they all look and size the same:"
  print -r -- "$hits"; exit 1
fi
