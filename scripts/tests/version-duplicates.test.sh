#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/version-duplicates-test
src=$tmpdir/version-duplicates.swift
cp Backroom/Core/Albums/VersionDuplicates.swift "$src"
swiftc -o "$out" "$src" scripts/tests/version-duplicates/main.swift 2>&1 || exit 1
"$out"
