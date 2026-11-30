#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/downloaded-videos-test
swiftc -o "$out" AppleMusicReplica/Backend/Downloads/AlbumDownloadSummary.swift scripts/tests/downloaded-videos/main.swift 2>&1 || exit 1
"$out"
