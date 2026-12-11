#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
if ! swiftc -swift-version 6 -o "$tmpdir/artist-release-list" Backroom/Backend/Search/CatalogIdentity.swift \
     Backroom/Views/Artist/ArtistReleaseList.swift scripts/tests/artist-release-list/main.swift >$tmpdir/build.log 2>&1; then
  print -r -- "FAIL the artist release list test does not build:"; grep -m5 'error' $tmpdir/build.log; exit 1
fi
"$tmpdir/artist-release-list" || fail=1
view=$(sed -n '/^struct LocalArtistCatalogView/,/^}/p' Backroom/Views/Library/LocalArtistCatalogView.swift)
print -r -- "$view" | grep -q 'ArtistReleaseList.merged' || { print "the artist See All lists only library albums (owner, Dec 11: library and Apple)"; fail=1 }
grep -q 'LocalArtistCatalogView(artistName: artist.name, start: seeAll, apple:' Backroom/Views/Artist/OnlineArtistView.swift || { print "the artist page's See All doesn't hand over Apple's albums"; fail=1 }
exit $fail
