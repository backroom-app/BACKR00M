#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
rules=$tmpdir/artist-albums-rules.swift
{
  print -r -- 'import Foundation'
  sed -n '/^enum AlbumEditionKey/,/^}/p' $app/Backend/Library/LibraryAlbumIndex.swift
} > $rules
out=$tmpdir/artist-albums-test
if ! swiftc -swift-version 6 -O -o "$out" $app/Backend/Models/MusicModels.swift $app/Backend/Search/CatalogIdentity.swift \
     $app/Backend/Library/TagFold.swift $app/Backend/Search/ArtistPage.swift $app/Backend/Search/ArtistAlbumIndex.swift \
     $rules scripts/tests/artist-albums/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the artist albums test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
"$out"
