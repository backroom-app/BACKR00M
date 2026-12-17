#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
rules=$tmpdir/artist-albums-rules.swift
{
  print -r -- 'import Foundation'
  cat $app/Core/Library/AlbumEditionKey.swift
} > $rules
out=$tmpdir/artist-albums-test
if ! swiftc -swift-version 6 -O -o "$out" $app/Core/Models/MusicModels.swift $app/Core/Search/CatalogIdentity.swift $app/Core/Search/ArtistCredit.swift \
     $app/Core/Library/TagFold.swift $app/Core/Search/ArtistPage.swift $app/Backend/Search/ArtistAlbumIndex.swift \
     $rules scripts/tests/artist-albums/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the artist albums test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
"$out"
