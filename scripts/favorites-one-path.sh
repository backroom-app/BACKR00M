#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rn 'toggle(songID:' AppleMusicReplica --include='*.swift')
if [[ -n "$hits" ]]; then
  print -r -- "Favorite a song only through FavoritesStore.toggle(_ item:) with the full MediaItem:"; print -r -- "$hits"; exit 1
fi
