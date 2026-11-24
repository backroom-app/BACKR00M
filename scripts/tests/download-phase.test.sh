#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/download-phase-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/AlbumDownloadSummary.swift scripts/tests/download-phase/main.swift 2>&1 || exit 1
"$out"
