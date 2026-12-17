#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/meaning-pages-test
swiftc -o "$out" Backroom/Views/Shared/PageSwipeLanding.swift scripts/tests/meaning-pages/main.swift 2>&1 || exit 1
"$out"
