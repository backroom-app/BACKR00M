#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rn 'AlbumArtistNames\|func split(_ credit' AppleMusicReplica --include='*.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Split artist credits only through ArtistCredits.names (ArtistCredits.swift), never a second splitter:"; print -r -- "$hits"; exit 1
fi
