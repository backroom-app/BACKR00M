#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/meaning-pages-test
swiftc -o "$out" AppleMusicReplica/Views/PageSwipeLanding.swift scripts/tests/meaning-pages/main.swift 2>&1 || exit 1
"$out"
