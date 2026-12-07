#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/artist-photo-test
swiftc -swift-version 6 -o "$out" AppleMusicReplica/Backend/Search/ArtistPhotoRules.swift scripts/tests/artist-photo/main.swift 2>&1 || exit 1
"$out"
