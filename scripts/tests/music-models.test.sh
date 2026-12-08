#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/music-models-test
swiftc -D DEBUG -o "$out" AppleMusicReplica/Backend/Models/MusicModels.swift scripts/tests/music-models/main.swift 2>&1 || exit 1
"$out"
