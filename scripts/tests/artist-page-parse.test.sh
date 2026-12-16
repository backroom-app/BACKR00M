#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
providers=$app/Backend/Search/CatalogProviders.swift
rules=$tmpdir/artist-page-rules.swift
{
  print -r -- 'import Foundation'
  print -r -- 'enum AppleArtistPageFetch {'
  for name in motion motionVideoURL motionPoster jsonText; do
    awk -v name="$name" '
      $0 ~ "^    static func " name "\\(" { copying = 1 }
      copying { print }
      copying && /^    }$/ { copying = 0 }
    ' $providers
  done
  awk '/^    typealias Heading|^    static func headings\(in/ { on = 1 } on && /^}$/ { exit } on' $providers
  print -r -- '}'
} > $rules
out=$tmpdir/artist-page-parse-test
if ! swiftc -swift-version 6 -O -o "$out" $app/Core/Search/HTMLText.swift $app/Core/Search/ArtistPage.swift \
     $app/Core/Support/AddressCheck.swift $rules scripts/tests/artist-page-parse/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the artist page parse test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
"$out" BackroomTests/Fixtures/apple-artist-page.html
