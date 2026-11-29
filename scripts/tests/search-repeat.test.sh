#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/search-repeat-test
swiftc -o "$out" AppleMusicReplica/Backend/Search/SearchRepeat.swift scripts/tests/search-repeat/main.swift 2>&1 || exit 1
"$out"
