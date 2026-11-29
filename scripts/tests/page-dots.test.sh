#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/page-dots-test
swiftc -o "$out" AppleMusicReplica/Views/PageDotsPlacement.swift scripts/tests/page-dots/main.swift 2>&1 || exit 1
"$out"
