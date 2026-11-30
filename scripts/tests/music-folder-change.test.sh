#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/music-folder-change-test
swiftc -o "$out" AppleMusicReplica/Backend/Library/MusicFolderChange.swift scripts/tests/music-folder-change/main.swift 2>&1 || exit 1
"$out"
