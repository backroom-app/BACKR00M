#!/bin/zsh
cd "${0:A:h}"
root=${1:-../AppleMusicReplica}
hits=$(grep -rn 'shuffled ? Int.random' "$root" --include='*.swift' | grep -v 'StartPlayback.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Play and Shuffle start through StartPlayback.album so every album, artist and folder starts the same way:"
  print -r -- "$hits"; exit 1
fi
