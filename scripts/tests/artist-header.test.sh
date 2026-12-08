#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./artist-header-one-path.sh tests/artist-header/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./artist-header-one-path.sh tests/artist-header/bad 2>&1)
[[ $? -ne 0 ]] || { print -r -- "bad fixture passed"; fail=1 }
./artist-header-one-path.sh tests/artist-header/missing >/dev/null 2>&1 && { print -r -- "missing folder passed"; fail=1 }
real=$(./artist-header-one-path.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
