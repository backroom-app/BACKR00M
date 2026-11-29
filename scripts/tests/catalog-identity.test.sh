#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/catalog-identity-test
edition=${TMPDIR:-/tmp}/album-edition-key.swift
sed -n '/^enum AlbumEditionKey/,/^}/p' AppleMusicReplica/Backend/Local/LibraryAlbumIndex.swift > "$edition"
swiftc -o "$out" AppleMusicReplica/Backend/Search/CatalogIdentity.swift AppleMusicReplica/Backend/Local/TagFold.swift "$edition" scripts/tests/catalog-identity/main.swift 2>&1 || exit 1
"$out"
