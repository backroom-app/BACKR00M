#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/duplicate-finder-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/DuplicateFinder.swift scripts/tests/duplicate-finder/main.swift 2>&1 || exit 1
"$out"
