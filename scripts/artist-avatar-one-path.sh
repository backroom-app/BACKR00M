#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rn 'libraryArtist ==' AppleMusicReplica --include='*.swift' | grep 'artworkURL')
count=$(print -r -- "$hits" | grep -c .)
if [[ "$count" -ne 1 ]]; then
  print -r -- "Look up an artist avatar only through ArtistAvatar(name:) (LibraryListsView.swift), never a second libraryArtist artwork lookup:"; print -r -- "$hits"; exit 1
fi
