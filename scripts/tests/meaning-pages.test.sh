#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/meaning-pages-test
swiftc -o "$out" AppleMusicReplica/Views/Shared/PageSwipeLanding.swift scripts/tests/meaning-pages/main.swift 2>&1 || exit 1
"$out"
