#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/favorites-file-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/FavoritesFile.swift scripts/tests/favorites-file/main.swift 2>&1 || exit 1
"$out"
