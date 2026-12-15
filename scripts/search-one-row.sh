#!/bin/sh
# Search results draw every song/album row with featureRow, so Library and online look the same.
cd "$(dirname "$0")/.." || exit 1
f=Backroom/Views/Search/SearchView+Library.swift
if grep -n "func resultRow\|resultRow(" Backroom/Views/Search/SearchView*.swift; then
  echo "search-one-row: use featureRow for Search result rows, not resultRow"; exit 1
fi
for fn in libraryAlbumRow librarySongRow; do
  awk -v fn="$fn" '$0 ~ "func " fn "\\(" {on=1} on && /featureRow\(/ {found=1} on && /^    }$/ {exit} END {exit !found}' "$f" \
    || { echo "search-one-row: $fn must use featureRow"; exit 1; }
done
echo "search-one-row: ok"
