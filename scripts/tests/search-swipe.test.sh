#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/search-swipe-test
swiftc -o "$out" AppleMusicReplica/Views/SearchSwipeModel.swift scripts/tests/search-swipe/main.swift 2>&1 || exit 1
"$out"
