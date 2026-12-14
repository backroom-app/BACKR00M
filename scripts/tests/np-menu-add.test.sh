#!/bin/zsh
cd "${0:A:h}/../.."
fail=0
menu=$(awk '/func children\(\) -> \[UIMenuElement\]/,/return rows/' Backroom/Views/NowPlaying/PlaybackMenuContent.swift)
add=$(print -r -- "$menu" | grep -A2 'UIAction(title: "Add", image')
if [[ -z $add ]] || print -r -- "$add" | grep -q 'disabled' || ! print -r -- "$add" | grep -q 'self.onAddToPlaylist()'; then
  print -r -- "FAIL Now Playing's ••• Add button adds the song to a playlist and is never grayed out (owner, Dec 14)"
  fail=1
fi
if print -r -- "$menu" | grep -q 'UIAction(title: "Add to Playlist"'; then
  print -r -- "FAIL Now Playing's ••• menu has one Add to Playlist (the Add button), no second row"
  fail=1
fi
exit $fail
