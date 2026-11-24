#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/lyric-match-test
swiftc -o "$out" AppleMusicReplica/Backend/Lyrics/LyricMatch.swift scripts/tests/lyric-match/main.swift 2>&1 || exit 1
"$out"
