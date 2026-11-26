#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/music-models-test
swiftc -D DEBUG -o "$out" AppleMusicReplica/Backend/Models/MusicModels.swift scripts/tests/music-models/main.swift 2>&1 || exit 1
"$out"
