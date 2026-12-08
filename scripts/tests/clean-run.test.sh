#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/clean-run-test
swiftc -o "$out" AppleMusicReplica/Backend/Clean/CleanRun.swift scripts/tests/clean-run/main.swift 2>&1 || exit 1
"$out"
