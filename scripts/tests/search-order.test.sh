#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/Backroom
service=$app/Backend/Search/SearchService.swift
ranking=$app/Backend/Search/AppleSearchRanking.swift
rules=$tmpdir/search-order-rules.swift
{
  print -r -- 'import Foundation'
  print -r -- 'enum SearchService {'
  sed -n '/^    enum SearchRow/,/^    }$/p' $service
  awk '/static func appleFirst\(/ { on = 1 } /private func record\(success/ { on = 0 } on' $service
  print -r -- '}'
  print -r -- 'enum AppleSearchRanking {'
  sed -n '/^    struct Order/,/^    }$/p' $ranking
  sed -n '/^    struct CatalogItem/,/^    }$/p' $ranking
  print -r -- '}'
  sed -n '/^enum SearchRelevance/,/^}/p' $app/Backend/Search/SearchProvider.swift
} > $rules
out=$tmpdir/search-order-test
if ! swiftc -swift-version 6 -O -o "$out" $app/Core/Models/MusicModels.swift $app/Core/Search/CatalogIdentity.swift $app/Core/Search/ArtistCredit.swift \
     $app/Core/Library/TagFold.swift $rules scripts/tests/search-order/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the search order test does not build:"; grep -m5 'error:' $tmpdir/build.log; exit 1
fi
"$out"
