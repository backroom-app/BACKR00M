#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
rules=$tmpdir/library-search-rules.swift
{
  print -r -- 'import Foundation'
  sed -n '/^struct LocalAlbum/,/^}/p' $app/Backend/Library/MediaLibrary.swift
  sed -n '/^struct LibrarySearch/,/^}/p' $app/Backend/Library/LocalSearchIndex.swift
} > $rules
out=$tmpdir/library-search-test
if ! swiftc -swift-version 6 -O -o "$out" $app/Core/Models/MusicModels.swift $app/Core/Library/TagFold.swift $app/Core/Library/LibraryHit.swift \
     $rules scripts/tests/library-search/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the library search test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
"$out"
