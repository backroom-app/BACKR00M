#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
fail=0
settings=$app/Views/Settings/BackendSettingsView.swift
grep -qF 'floatingUniversalButton("Import Audio", and: "Import Library"' $settings || { print -r -- "FAIL Settings' Import Audio is not two buttons with Import Library on the right"; fail=1 }
grep -qF 'ImportLibraryView()' $app/Views/Library/LibraryView.swift || { print -r -- "FAIL the empty Library does not offer Import Library"; fail=1 }
grep -qF 'ImportLibraryView()' $settings || { print -r -- "FAIL Settings' Import Library does not open the import page"; fail=1 }
file=$app/Backend/Import/LibraryImportFile.swift
[[ -f $file ]] || { print -r -- "FAIL there is no Foundation-only import reader at Backend/Import/LibraryImportFile.swift"; exit 1 }
grep -vE '^import Foundation$|^$' $file | grep -q '^import ' && { print -r -- "FAIL LibraryImportFile.swift imports more than Foundation"; fail=1 }
out=$tmpdir/library-import-test
if ! swiftc -swift-version 6 -o "$out" $app/Backend/Search/CatalogIdentity.swift $file scripts/tests/library-import/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the library import test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
