#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
out=$tmpdir/artist-index-test
index=$tmpdir/artist-song-index.swift
{ echo 'import Foundation'; sed -n '/^struct ArtistSongIndex/,/^}/p' "$app/Views/Artist/LocalArtistSections.swift"; } > "$index"
swiftc -swift-version 6 -o "$out" "$index" "$app/Backend/Library/ArtistCredits.swift" "$app/Backend/Library/TagFold.swift" \
    scripts/tests/artist-index/main.swift 2>&1 || exit 1
"$out"
