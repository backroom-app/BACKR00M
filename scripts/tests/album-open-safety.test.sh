#!/bin/zsh
cd "${0:A:h}/../.."
app=Backroom
grep -q "PagerPages.built(around: page, count: count)" $app/Views/Shared/SwipePager.swift || { print "SwipePager builds its pages from a page number it never checks against the page count"; exit 1 }
grep -q "Song.rows(" $app/Views/Album/AlbumDetailView.swift || { print "the album list keys its rows on track ids that can repeat, which stops the app"; exit 1 }
grep -q "uniqueKeysWithValues" $app/Backend/Albums/AlbumVersions.swift && { print "a song listed twice stops the duplicate check (Dictionary(uniqueKeysWithValues:))"; exit 1 }
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
dups=$tmpdir/version-duplicates.swift
sed -n '/^enum VersionDuplicates/,/^}/p' $app/Backend/Albums/AlbumVersions.swift > "$dups"
swiftc -o "$tmpdir/album-open-safety" $app/Views/Shared/PagerPages.swift "$dups" scripts/tests/album-open-safety/main.swift 2>&1 || exit 1
"$tmpdir/album-open-safety"
