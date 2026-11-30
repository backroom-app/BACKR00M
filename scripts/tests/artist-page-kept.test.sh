#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/artist-page-kept-test
swiftc -o "$out" AppleMusicReplica/Backend/Search/ArtistPage.swift scripts/tests/artist-page-kept/main.swift 2>&1 || exit 1
"$out"
