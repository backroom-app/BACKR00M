#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/registry-prune-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/RegistryPrune.swift scripts/tests/registry-prune/main.swift 2>&1 || exit 1
"$out"
