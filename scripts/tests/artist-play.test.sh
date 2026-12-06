#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./artist-play-one-path.sh tests/artist-play/good 2>&1) || { print -r -- "good fixture was flagged:"; print -r -- "$out"; fail=1 }
out=$(./artist-play-one-path.sh tests/artist-play/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed the guard"; fail=1 }
print -r -- "$out" | grep -q "OnlineArtistView.swift" || { print -r -- "guard missed OnlineArtistView.swift"; fail=1 }
./artist-play-one-path.sh tests/artist-play/missing >/dev/null 2>&1 && { print -r -- "missing folder passed"; fail=1 }
real=$(./artist-play-one-path.sh 2>&1)
[[ $? -eq 0 ]] || { print -r -- "real artist pages are inconsistent:"; print -r -- "$real"; fail=1 }
exit $fail
