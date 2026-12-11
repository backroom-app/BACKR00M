#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
if ! swiftc -swift-version 6 -o "$tmpdir/tracker-artist-photo" Packages/TrackerKit/Sources/TrackerKit/Artist.swift \
     Backroom/Backend/Search/CatalogIdentity.swift Backroom/Backend/Tracker/TrackerArtistMatch.swift \
     scripts/tests/tracker-artist-photo/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the tracker artist photo test does not build:"; grep -m5 'error' $tmpdir/build.log; exit 1
fi
"$tmpdir/tracker-artist-photo" || fail=1
grep -q 'TrackerArtistPhotos.photo' Backroom/Views/Artist/ArtistPhotoView.swift || { print "artist pictures never try the tracker's photo"; fail=1 }
exit $fail
