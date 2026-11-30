#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/library-pins-test
swiftc -o "$out" AppleMusicReplica/Backend/Library/LibraryPinList.swift scripts/tests/library-pins/main.swift 2>&1 || exit 1
"$out"
