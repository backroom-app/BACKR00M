#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/favorite-symbol-test
swiftc -o "$out" AppleMusicReplica/Views/Shared/FavoriteSymbol.swift scripts/tests/favorite-symbol/main.swift 2>&1 || exit 1
"$out"
