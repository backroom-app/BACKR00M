#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
out=$tmpdir/duplicate-library-test
lib=$tmpdir/DuplicateLibrary.swift
entry=$tmpdir/version-duplicates.swift
{ echo 'import Combine'; cat Backroom/Backend/Duplicates/DuplicateLibrary.swift; } > "$lib"
cp Backroom/Core/Albums/VersionDuplicates.swift "$entry"
folderKeys=$tmpdir/folder-keys.swift
{ echo 'import Foundation'; echo 'extension DatabaseStore {'; sed -n '/static func canonicalOverrideKey/,/^    }/p' Backroom/Backend/Library/DatabaseStore.swift; echo '}'; } > "$folderKeys"
swiftc -D DEBUG -o "$out" "$lib" "$entry" "$folderKeys" Backroom/Core/Library/SongKey.swift Backroom/Core/Library/LibraryArchive.swift Backroom/Core/Duplicates/DuplicateFinder.swift scripts/tests/duplicate-library/stubs.swift scripts/tests/duplicate-library/main.swift 2>&1 || exit 1
"$out" "$tmpdir"
