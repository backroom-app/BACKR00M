#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/versioned-memo-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/VersionedMemo.swift scripts/tests/versioned-memo/main.swift 2>&1 || exit 1
"$out"
