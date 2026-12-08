#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/floating-circle-test
swiftc -D DEBUG -o "$out" Backroom/Views/Library/HomePage.swift Backroom/Views/Shared/FavoriteSymbol.swift Backroom/Views/Library/FloatingCircle.swift scripts/tests/floating-circle/main.swift 2>&1 || exit 1
"$out"
