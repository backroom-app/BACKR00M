#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/catalog-identity-test
edition=$tmpdir/album-edition-key.swift
sed -n '/^enum AlbumEditionKey/,/^}/p' Backroom/Backend/Library/LibraryAlbumIndex.swift > "$edition"
swiftc -o "$out" Backroom/Backend/Search/CatalogIdentity.swift Backroom/Backend/Library/TagFold.swift "$edition" scripts/tests/catalog-identity/main.swift 2>&1 || exit 1
"$out"
