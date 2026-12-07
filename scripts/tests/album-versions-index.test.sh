#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/album-versions-index-test
edition=$tmpdir/album-edition-key.swift
sed -n '/^enum AlbumEditionKey/,/^}/p' AppleMusicReplica/Backend/Library/LibraryAlbumIndex.swift > "$edition"
swiftc -swift-version 6 -o "$out" AppleMusicReplica/Backend/Search/CatalogIdentity.swift AppleMusicReplica/Backend/Library/TagFold.swift "$edition" scripts/tests/album-versions-index/main.swift 2>&1 || exit 1
"$out"
