#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/download-reuse-test
swiftc -o "$out" AppleMusicReplica/Backend/Local/DownloadReuse.swift scripts/tests/download-reuse/main.swift 2>&1 || exit 1
"$out"
