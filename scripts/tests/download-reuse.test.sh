#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/download-reuse-test
swiftc -o "$out" AppleMusicReplica/Backend/Downloads/DownloadReuse.swift scripts/tests/download-reuse/main.swift 2>&1 || exit 1
"$out"
