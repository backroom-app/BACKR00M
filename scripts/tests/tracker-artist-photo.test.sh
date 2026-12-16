#!/bin/zsh
cd "${0:A:h}/../.."
. scripts/tests/lib/needs-swiftc.sh
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
if ! swiftc -swift-version 6 -o "$tmpdir/tracker-artist-photo" Packages/TrackerKit/Sources/TrackerKit/Artist.swift \
     Backroom/Core/Search/CatalogIdentity.swift Backroom/Core/Search/ArtistCredit.swift Backroom/Backend/Tracker/TrackerArtistMatch.swift \
     scripts/tests/tracker-artist-photo/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the tracker artist photo test does not build:"; grep -m5 'error' $tmpdir/build.log; exit 1
fi
"$tmpdir/tracker-artist-photo" || fail=1
grep -q 'await TrackerArtistPhotos.photo(name)' Backroom/Backend/Search/ArtistPhotos.swift || { print "artist pictures never try the tracker's photo (ArtistPhotos, after Commons, before album art)"; fail=1 }
exit $fail
