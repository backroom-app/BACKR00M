#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/search-glass-test
swiftc -o "$out" AppleMusicReplica/Views/SearchGlassModel.swift scripts/tests/search-glass/main.swift 2>&1 || exit 1
"$out"
