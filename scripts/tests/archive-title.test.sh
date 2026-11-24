#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/archive-title-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/ArchiveTitle.swift scripts/tests/archive-title/main.swift 2>&1 || exit 1
"$out"
