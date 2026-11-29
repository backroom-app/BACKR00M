#!/bin/zsh
cd "${0:A:h}/../.."
out=${TMPDIR:-/tmp}/version-duplicates-test
src=${TMPDIR:-/tmp}/version-duplicates.swift
sed -n '/^enum VersionDuplicates/,/^}/p' AppleMusicReplica/Backend/Local/AlbumVersions.swift > "$src"
swiftc -o "$out" "$src" scripts/tests/version-duplicates/main.swift 2>&1 || exit 1
"$out"
