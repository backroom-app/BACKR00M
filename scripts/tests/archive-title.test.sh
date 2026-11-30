#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/archive-title-test
swiftc -o "$out" AppleMusicReplica/Backend/Library/ArchiveTitle.swift scripts/tests/archive-title/main.swift 2>&1 || exit 1
"$out"
