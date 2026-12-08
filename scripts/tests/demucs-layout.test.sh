#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/demucs-layout-test
swiftc -o "$out" AppleMusicReplica/Backend/Clean/DemucsLayout.swift scripts/tests/demucs-layout/main.swift 2>&1 || exit 1
"$out"
