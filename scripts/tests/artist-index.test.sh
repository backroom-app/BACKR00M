#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
out=$tmpdir/artist-index-test
index=$tmpdir/artist-song-index.swift
{ echo 'import Foundation'; sed -n '/^struct ArtistSongIndex/,/^}/p' "$app/Backend/State/LibraryArtistIndex.swift"; } > "$index"
swiftc -swift-version 6 -o "$out" "$index" "$app/Core/Library/ArtistCredits.swift" "$app/Core/Library/TagFold.swift" \
    scripts/tests/artist-index/main.swift 2>&1 || exit 1
"$out"
