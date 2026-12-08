#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/lyric-match-test
swiftc -o "$out" Backroom/Backend/Models/MusicModels.swift Backroom/Backend/Lyrics/LyricMatch.swift scripts/tests/lyric-match/main.swift 2>&1 || exit 1
"$out"
