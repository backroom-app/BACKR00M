#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/catalog-identity-test
swiftc -o "$out" AppleMusicReplica/Backend/Search/CatalogIdentity.swift scripts/tests/catalog-identity/main.swift 2>&1 || exit 1
"$out"
