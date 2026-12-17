#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/catalog-identity-test
edition=$tmpdir/album-edition-key.swift
cp Backroom/Core/Library/AlbumEditionKey.swift "$edition"
swiftc -o "$out" Backroom/Core/Search/CatalogIdentity.swift Backroom/Core/Search/ArtistCredit.swift Backroom/Core/Library/TagFold.swift "$edition" scripts/tests/catalog-identity/main.swift 2>&1 || exit 1
"$out"
