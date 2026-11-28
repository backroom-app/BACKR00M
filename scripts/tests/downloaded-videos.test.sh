#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/downloaded-videos-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/AlbumDownloadSummary.swift scripts/tests/downloaded-videos/main.swift 2>&1 || exit 1
"$out"
