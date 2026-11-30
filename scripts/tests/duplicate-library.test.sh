#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/duplicate-library-test
lib=$tmpdir/DuplicateLibrary.swift
entry=$tmpdir/version-duplicates.swift
{ echo 'import Combine'; cat AppleMusicReplica/Backend/Duplicates/DuplicateLibrary.swift; } > "$lib"
{ echo 'import Foundation'; sed -n '/^enum VersionDuplicates/,/^}/p' AppleMusicReplica/Backend/Albums/AlbumVersions.swift; } > "$entry"
folderKeys=$tmpdir/folder-keys.swift
{ echo 'import Foundation'; echo 'extension DatabaseStore {'; sed -n '/static func canonicalOverrideKey/,/^    }/p' AppleMusicReplica/Backend/Library/DatabaseStore.swift; echo '}'; } > "$folderKeys"
swiftc -D DEBUG -o "$out" "$lib" "$entry" "$folderKeys" AppleMusicReplica/Backend/Duplicates/DuplicateFinder.swift scripts/tests/duplicate-library/stubs.swift scripts/tests/duplicate-library/main.swift 2>&1 || exit 1
"$out" "$tmpdir"
