#!/bin/zsh
cd "${0:A:h}/.."
fail=0
out=$(./see-through-one-path.sh tests/see-through-one-path/good 2>&1) || { print -r -- "good fixture flagged:"; print -r -- "$out"; fail=1 }
out=$(./see-through-one-path.sh tests/see-through-one-path/bad 2>&1)
[[ $? -ne 0 && $out == *AlbumDetailView.swift* ]] || { print -r -- "bad fixture passed: a hand-made see-through color got through"; fail=1 }
out=$(./see-through-one-path.sh tests/see-through-one-path/bad2 2>&1)
[[ $? -ne 0 && $out == *AlbumDetailView.swift* ]] || { print -r -- "bad2 fixture passed: a see-through glyph inside a Menu label got through"; fail=1 }
real=$(./see-through-one-path.sh 2>&1) || { print -r -- "$real"; fail=1 }
exit $fail
