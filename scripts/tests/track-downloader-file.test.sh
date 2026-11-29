#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/track-downloader-file-test
kit=Packages/TrackerKit/Sources/TrackerKit
swiftc -o "$out" $kit/TrackDownloader.swift $kit/Models.swift scripts/tests/track-downloader-file/main.swift 2>&1 || exit 1
"$out"
