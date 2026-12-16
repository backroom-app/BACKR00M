#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/search-glass-test
swiftc -o "$out" Backroom/Views/Search/SearchGlassModel.swift scripts/tests/search-glass/main.swift 2>&1 || exit 1
"$out"
