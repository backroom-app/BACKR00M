#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/search-swipe-test
swiftc -o "$out" AppleMusicReplica/Views/Search/SearchSwipeModel.swift scripts/tests/search-swipe/main.swift 2>&1 || exit 1
"$out"
