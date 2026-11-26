#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/favorite-symbol-test
swiftc -o "$out" AppleMusicReplica/Views/FavoriteSymbol.swift scripts/tests/favorite-symbol/main.swift 2>&1 || exit 1
"$out"
