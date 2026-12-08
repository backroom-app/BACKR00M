#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/clean-print-test
swiftc -o "$out" AppleMusicReplica/Backend/Clean/CleanPrint.swift scripts/tests/clean-print/main.swift 2>&1 || exit 1
"$out"
