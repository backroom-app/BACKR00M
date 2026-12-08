#!/bin/zsh
cd "${0:A:h}/.."
hits=$(grep -rnE 'AMR_NP_HOST|AMR_NATIVE_NP|AMRNowPlayingHost' Backroom --include='*.swift' | grep -v '^Backroom/Views/NowPlaying/NowPlayingHost.swift:')
if [[ -n "$hits" ]]; then
  print -r -- "Read the Now Playing host switch only through NowPlayingHost.current:"; print -r -- "$hits"; exit 1
fi
