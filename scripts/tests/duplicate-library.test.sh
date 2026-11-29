#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/duplicate-library-test
lib=$tmpdir/DuplicateLibrary.swift
entry=$tmpdir/version-duplicates.swift
{ echo 'import Combine'; cat AppleMusicReplica/Backend/Local/DuplicateLibrary.swift; } > "$lib"
{ echo 'import Foundation'; sed -n '/^enum VersionDuplicates/,/^}/p' AppleMusicReplica/Backend/Local/AlbumVersions.swift; } > "$entry"
swiftc -D DEBUG -o "$out" "$lib" "$entry" AppleMusicReplica/Backend/Local/DuplicateFinder.swift scripts/tests/duplicate-library/stubs.swift scripts/tests/duplicate-library/main.swift 2>&1 || exit 1
"$out" "$tmpdir"
