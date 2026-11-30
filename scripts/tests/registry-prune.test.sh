#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/registry-prune-test
swiftc -o "$out" AppleMusicReplica/Backend/Artwork/RegistryPrune.swift scripts/tests/registry-prune/main.swift 2>&1 || exit 1
"$out"
